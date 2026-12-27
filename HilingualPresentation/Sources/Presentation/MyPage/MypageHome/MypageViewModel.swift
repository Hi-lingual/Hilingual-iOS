//
//  MypageViewModel.swift
//  HilingualPresentation
//
//  Created by 성현주 on 8/20/25.
//

import Combine
import Foundation
import HilingualCore
import HilingualDomain

public final class MypageViewModel: BaseViewModel {

    // MARK: - Input

    public struct Input {
        let logoutTapped: AnyPublisher<Void, Never>
    }

    // MARK: - Output

    public struct Output {
        let logoutCompleted: AnyPublisher<Void, Never>
        let logoutError: AnyPublisher<Error, Never>
        let userProfile: AnyPublisher<UserProfileEntity?, Never>
        let loadError: AnyPublisher<Error, Never>
        let membershipStatus: AnyPublisher<MembershipStatus, Never>
    }

    // MARK: - Properties

    private let mypageUseCase: MypageUseCase
    private let fetchUserProfileUseCase: FetchUserProfileUseCase

    private let logoutCompletedSubject = PassthroughSubject<Void, Never>()
    private let logoutErrorSubject = PassthroughSubject<Error, Never>()
    private let userProfileSubject = PassthroughSubject<UserProfileEntity?, Never>()
    private let loadErrorSubject = PassthroughSubject<Error, Never>()
    private let membershipStatusSubject = CurrentValueSubject<MembershipStatus, Never>(.free)

    // MARK: - Init

    public init(mypageUseCase: MypageUseCase, fetchUserProfileUseCase: FetchUserProfileUseCase) {
        self.mypageUseCase = mypageUseCase
        self.fetchUserProfileUseCase = fetchUserProfileUseCase
    }

    // MARK: - Transform

    public func transform(input: Input) -> Output {
        fetchUserProfile()

        input.logoutTapped
            .flatMap { [weak self] _ -> AnyPublisher<Void, Never> in
                guard let self = self else { return Empty().eraseToAnyPublisher() }

                return self.mypageUseCase.logout()
                    .handleEvents(receiveCompletion: { completion in
                        switch completion {
                        case .finished:
                            HomeRecoveryStorage.clearSessionCache()
                            self.logoutCompletedSubject.send(())
                        case .failure(let error):
                            self.logoutErrorSubject.send(error)
                        }
                    })
                    .catch { _ in Empty() }
                    .eraseToAnyPublisher()
            }
            .sink { _ in }
            .store(in: &cancellables)

        return Output(
            logoutCompleted: logoutCompletedSubject.eraseToAnyPublisher(),
            logoutError: logoutErrorSubject.eraseToAnyPublisher(),
            userProfile: userProfileSubject.eraseToAnyPublisher(),
            loadError: loadErrorSubject.eraseToAnyPublisher(),
            membershipStatus: membershipStatusSubject.removeDuplicates().eraseToAnyPublisher()
        )
    }

    func fetchUserProfile() {
        fetchUserProfileUseCase.fetchMyProfile()
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.loadErrorSubject.send(error)
                    }
                },
                receiveValue: { [weak self] profile in
                    self?.userProfileSubject.send(profile)
                    if let userId = profile.userId {
                        Task { @MainActor in
                            AmplitudeManager.shared.updateUserId(userId)
                        }
                    }
                }
            )
            .store(in: &cancellables)
    }

}
