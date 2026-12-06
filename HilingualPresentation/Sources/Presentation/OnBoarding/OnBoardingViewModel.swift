//
//  OnBoardingViewModel.swift
//  HilingualPresentation
//
//  Created by 성현주 on 7/8/25.
//

import Foundation
import Combine
import HilingualCore
import HilingualDomain

public final class OnBoardingViewModel: BaseViewModel {

    // MARK: - Input / Output

    public struct Input {
        let nicknameChanged: AnyPublisher<String, Never>
        let startTapped: AnyPublisher<Bool, Never>
    }

    public struct Output {
        let nicknameState: AnyPublisher<nickNameTextField.State, Never>
        let startButtonEnabled: AnyPublisher<Bool, Never>
        let signUpResult: AnyPublisher<Void, Never>
        let signUpError: AnyPublisher<Error, Never>
    }

    // MARK: - Private

    private let useCase: OnBoardingUseCase
    private let deviceUseCase: DeviceUseCase
    private let uploadImageUseCase: UploadImageUseCase
    private let tokenStoreUseCase: TokenStoreUseCase
    private let navigateToHomeSubject = PassthroughSubject<Void, Never>()
    private let signUpErrorSubject = PassthroughSubject<Error, Never>()
    private var latestValidNickname: String = ""
    public var selectedImageData: Data?
    private var latestFileKey: String = ""

    // MARK: - Init

    public init(
        useCase: OnBoardingUseCase,
        deviceUseCase: DeviceUseCase,
        uploadImageUseCase: UploadImageUseCase,
        tokenStoreUseCase: TokenStoreUseCase
    ) {
        self.useCase = useCase
        self.deviceUseCase = deviceUseCase
        self.uploadImageUseCase = uploadImageUseCase
        self.tokenStoreUseCase = tokenStoreUseCase
    }

    // MARK: - Transform

    public func transform(input: Input) -> Output {
        let nicknameChanged = input.nicknameChanged
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .removeDuplicates()
            .handleEvents(receiveOutput: { [weak self] nickname in
                self?.latestValidNickname = nickname
            })
            .share()

        let nicknameValidatoinState = nicknameChanged
            .map { [weak self] nickname -> nickNameTextField.State in
                guard let self else { return .normal }

                switch useCase.validate(nickname) {
                case .empty:
                    return .normal
                case .tooShort:
                    return .error("최소 2글자 이상 입력해주세요.")
                case .containsInvalidCharacters:
                    return .error("특수문자, 이모지는 사용이 불가능해요.")
                case .valid:
                    return .wait
                }
            }

        let nicknameDupicateState = nicknameChanged
            .filter { [weak self] in self?.useCase.validate($0) == .valid }
            .debounce(for: .milliseconds(1000), scheduler: RunLoop.main)
            .map { nickname in
                self.useCase.checkDuplicate(nickname)
                    .map { (isAvailable, message) in
                        if isAvailable {
                            return (nickname, nickNameTextField.State.success(message ?? "사용 가능한 닉네임이에요"))
                        } else {
                            return (nickname, nickNameTextField.State.error(message ?? "이미 사용 중인 닉네임이에요."))
                        }
                    }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .combineLatest(nicknameChanged)
            .compactMap { response, currentNickname in
                let (responseNickname, state) = response
                return responseNickname == currentNickname ? state : nil
            }


        let nicknameState = Publishers.Merge(nicknameValidatoinState, nicknameDupicateState)
            .share()

        let isStartButtonEnabled = nicknameState
            .map {
                if case .success = $0 {
                    return true
                } else {
                    return false
                }
            }

        input.startTapped
            .flatMap { [weak self] adAgree -> AnyPublisher<Void, Never> in
                guard let self else { return Empty().eraseToAnyPublisher() }
                return self.performSignUp(adAgree: adAgree)
            }
            .sink { _ in }
            .store(in: &cancellables)

        return Output(
            nicknameState: nicknameState.eraseToAnyPublisher(),
            startButtonEnabled: isStartButtonEnabled.eraseToAnyPublisher(),
            signUpResult: navigateToHomeSubject.eraseToAnyPublisher(),
            signUpError: signUpErrorSubject.eraseToAnyPublisher()
        )
    }

    //MARK: - Private Methods
    private func performSignUp(adAgree: Bool) -> AnyPublisher<Void, Never> {
        if let data = selectedImageData {
            return signUpWithImage(data: data, adAgree: adAgree)
        }

        return signUpWithoutImage(adAgree: adAgree)
    }

    private func signUpWithImage(data: Data, adAgree: Bool) -> AnyPublisher<Void, Never> {
        uploadImageUseCase
            .execute(data: data, contentType: "image/jpeg", purpose: "PROFILE_UPLOAD")
            .flatMap { [weak self] fileKey -> AnyPublisher<Int64, Error> in
                guard let self else {
                    return Fail(error: NSError(domain: "OnBoardingViewModel", code: -1)).eraseToAnyPublisher()
                }

                return self.useCase.registerProfile(
                    nickname: self.latestValidNickname,
                    adAlarmAgree: adAgree,
                    fileKey: fileKey
                )
            }
            .flatMap { [weak self] userId -> AnyPublisher<Int64, Error> in
                guard let self else {
                    return Fail(error: NSError(domain: "OnBoardingViewModel", code: -1)).eraseToAnyPublisher()
                }

                return self.syncDeviceAfterSignUp().map { userId }.eraseToAnyPublisher()
            }
            .handleEvents(receiveOutput: { [weak self] userId in
                self?.handleSignUpSuccess(userId: userId)
            })
            .map { _ in () }
            .catch { [weak self] error -> Empty<Void, Never> in
                self?.signUpErrorSubject.send(error)
                return Empty<Void, Never>()
            }
            .eraseToAnyPublisher()
    }

    private func signUpWithoutImage(adAgree: Bool) -> AnyPublisher<Void, Never> {
        useCase.registerProfile(
            nickname: latestValidNickname,
            adAlarmAgree: adAgree,
            fileKey: nil
        )
        .flatMap { [weak self] userId -> AnyPublisher<Int64, Error> in
            guard let self else {
                return Fail(error: NSError(domain: "OnBoardingViewModel", code: -1)).eraseToAnyPublisher()
            }

            return self.syncDeviceAfterSignUp().map { userId }.eraseToAnyPublisher()
        }
        .handleEvents(receiveOutput: { [weak self] userId in
            self?.handleSignUpSuccess(userId: userId)
        })
        .map { _ in () }
        .catch { [weak self] error -> Empty<Void, Never> in
            self?.signUpErrorSubject.send(error)
            return Empty<Void, Never>()
        }
        .eraseToAnyPublisher()
    }

    private func handleSignUpSuccess(userId: Int64) {
        UserDefaults.standard.set(true, forKey: "isProfileCompleted")
        tokenStoreUseCase.saveUserId(userId)
        UserIdentity.set(userId)
        navigateToHomeSubject.send()
    }

    private func syncDeviceAfterSignUp() -> AnyPublisher<Void, Error> {
        deviceUseCase.updateCurrentDevice()
            .handleEvents(receiveOutput: {
                print("[OnBoardingVM] ✅ device API 성공")
            })
            .eraseToAnyPublisher()
    }
}
