//
//  AppDIContainer.swift
//  Hilingual
//
//  Created by 성현주 on 7/2/25.
//

import Foundation

import HilingualDomain
import HilingualData
import HilingualNetwork
import HilingualPresentation

// MARK: - DIContainer Entry Point

@MainActor
final class AppDIContainer: ViewControllerFactory {

    static let shared = AppDIContainer()

    private init() {
        injectBaseURL()
    }

    private func injectBaseURL() {
        NetworkEnvironment.configure(AppBaseURLProvider())
    }

    func configureFCMTokenSync() {
        FCMTokenSyncService.shared.configure(deviceUseCase: makeDeviceUseCase())
    }

    func configureWidgetSync() {
        WidgetSyncService.shared.configure(useCase: makeWidgetUseCase())
    }

    public func makeTabBarViewController() -> HilingualPresentation.TabBarViewController {
        return TabBarViewController(diContainer: self)
    }

    public func makeSplashViewController() -> SplashViewController {
        return SplashViewController(viewModel: makeSplashViewModel(), diContainer: self)
    }

    public func makeHomeViewController() -> HomeViewController {
        return HomeViewController(viewModel: makeHomeViewModel(), diContainer: self)
    }

    public func makeLoginViewController() -> LoginViewController {
        return LoginViewController(viewModel: makeLoginViewModel(), diContainer: self)
    }

    public func makeLoginOnBoardingViewController() -> LoginOnBoardingViewController {
        return LoginOnBoardingViewController(viewModel: makeLoginOnBoardingViewModel(), diContainer: self)
    }
    
    public func makeDiaryDetailViewController(diaryId: Int) -> DiaryDetailViewController {
        return DiaryDetailViewController(
            viewModel: makeDiaryDetailViewModel(diaryId: diaryId),
            diContainer: self,
            diaryId: diaryId
        )
    }
    
    public func makeFeedbackViewController(diaryId: Int) -> FeedbackViewController {
        let viewModel = FeedbackViewModel(
            diaryId: diaryId,
            diaryDetailUseCase: makeDiaryDetailUseCase(),
            feedbackUseCase: makeFeedbackUseCase(),
            homeUseCase: makeHomeUseCase()
        )
        return FeedbackViewController(
            viewModel: viewModel,
            diContainer: self,
            diaryId: diaryId
        )
    }
    
    public func makeDiaryExportViewController(
        diaryId: Int,
        data: DiaryViewData,
        topic: String
    ) -> DiaryExportViewController {
        return DiaryExportViewController(
            viewModel: DiaryExportViewModel(),
            diContainer: self,
            diaryId: diaryId,
            data: data,
            topic: topic
        )
    }

    public func makeRecommendedExpressionViewController(diaryId: Int) -> RecommendedExpressionViewController {
//        return VocaViewController(viewModel: makeVocaViewModel(diaryId: diaryId), diContainer: self)
        let viewModel = RecommendedExpressionViewModel(
            diaryId: diaryId,
            recommendedExpressionUseCase: makeRecommendedExpressionUseCase(),
            toggleBookmarkUseCase: makeToggleBookmarkUseCase()
        )
        return RecommendedExpressionViewController(viewModel: viewModel, diContainer: self)
    }

    func makeOnboardingViewController() -> HilingualPresentation.OnBoardingViewController {
        return OnBoardingViewController(viewModel: makeOnBoardingViewModel(), diContainer: self)
    }
    
    func makeDiaryWritingViewController(
        topicData: (String, String)?,
        selectedDate: Date,
        shouldLoadDraft: Bool,
        isRecoveryWriting: Bool
    ) -> DiaryWritingViewController {
        
        let viewModel = makeDiaryWritingViewModel()
        return DiaryWritingViewController(
            viewModel: viewModel,
            diContainer: self,
            topicData: topicData,
            selectedDate: selectedDate,
            shouldLoadDraft: shouldLoadDraft,
            isRecoveryWriting: isRecoveryWriting
        )
    }

    func makeLoadingViewController() -> HilingualPresentation.LoadingViewController {
        return LoadingViewController(viewModel: makeLoadingViewModel(), diContainer: self)
    }

    public func makeWordBookViewController() -> WordBookViewController {
        return WordBookViewController(viewModel: makeWordBookViewmodel(), diContainer: self)
    }

    public func makeWordBookStudyViewController(words: [PhraseData]) -> WordBookStudyViewController {
        return WordBookStudyViewController(
            viewModel: makeWordBookStudyViewModel(),
            diContainer: self,
            words: words
        )
    }

    public func makeVerificationCodeViewController() -> VerificationCodeViewController {
        return VerificationCodeViewController(viewModel: makeVerificationCodeViewModel(), diContainer: self)
    }

    public func makeNotificationViewController() -> NotificationViewController {
        return NotificationViewController(viewModel: makeNotificationViewModel(), diContainer: self)
    }

    public func makeNotificationDetailViewController(notiId: Int) -> NotificationDetailViewController {
        return NotificationDetailViewController(viewModel: makeNotificationDetailviewmodel(notiId: notiId), diContainer: self)
    }

    public func makeFeedViewController() -> FeedViewController {
        return FeedViewController(
            viewModel: makeFeedViewModel(),
            diContainer: self
        )
    }

    public func makeFeedListViewController(type: FeedListType) -> FeedListViewController {
        return FeedListViewController(
            viewModel: makeFeedViewModel(type: type),
            diContainer: self
        )
    }
    
    public func makeMyFeedProfileViewController() -> MyFeedProfileViewController {
        let likedVC = makeFeedProfileListViewController(type: .liked, userId: 0)
        let sharedVC = makeFeedProfileListViewController(type: .shared, userId: 0)
        
        return MyFeedProfileViewController(
            viewModel: makeFeedProfileViewModel(type: .liked, targetUserId: 0),
            diContainer: self,
            likedVC: likedVC,
            sharedVC: sharedVC
        )
    }

    public func makeUserFeedProfileViewController(userId: Int64) -> UserFeedProfileViewController {
        return UserFeedProfileViewController(
            viewModel: makeFeedProfileViewModel(type: .shared, targetUserId: userId),
            diContainer: self,
            targetUserId: userId
        )
    }

    public func makeFeedProfileListViewController(
        type: FeedProfileListType,
        userId: Int64
    ) -> FeedProfileViewController {
        // Presentation → Domain 변환
        let domainType: FeedProfileType = {
            switch type {
            case .liked: return .liked
            case .shared: return .shared
            }
        }()
        
        return FeedProfileViewController(
            viewModel: makeFeedProfileViewModel(type: domainType, targetUserId: userId),
            diContainer: self,
            type: type
        )
    }
    
    public func makeMypageViewController() -> MypageViewController {
        return MypageViewController(viewModel: makeMypageViewModel(), diContainer: self)
    }

    public func makeEditProfileViewController() -> EditProfileViewController {
        return EditProfileViewController(viewModel: makeEditProfileViewModel(), diContainer: self)
    }

    public func makeNicknameEditViewController(currentNickname: String) -> NicknameEditViewController {
        return NicknameEditViewController(
            viewModel: makeNicknameEditViewModel(currentNickname: currentNickname),
            diContainer: self,
            currentNickname: currentNickname
        )
    }

    public func makeBlockUserViewController() -> BlockUserViewController {
        return BlockUserViewController(viewModel: makeBlockUserViewModel(), diContainer: self)
    }

    public func makeNotificationSettingViewController() -> NotificationSettingViewController {
        return NotificationSettingViewController(viewModel: makeNotificationSettingViewModel(), diContainer: self)
    }

    public func makeFeedSearchViewController() -> FeedSearchViewController {
        return FeedSearchViewController(viewModel: makeFeedSearchViewModel(), diContainer: self)
    }
}

// MARK: - SplashDIContainer

extension AppDIContainer {

    func makeSplashViewModel() -> SplashViewModel {
        return SplashViewModel(
            tokenStore: makeTokenStoreUseCase(),
            socialLoginUseCase: makeSocialLoginUseCase(),
            deviceUseCase: makeDeviceUseCase()
        )
    }
}

// MARK: - LoginDIContainer

extension AppDIContainer {

    private func makeSocialCredentialRepository() -> SocialCredentialRepository {
        DefaultSocialCredentialRepository(
            appleLoginService: DefaultAppleLoginService(),
            googleLoginService: DefaultGoogleLoginService()
        )
    }

    private func makeTokenStoreUseCase() -> TokenStoreUseCase {
        DefaultTokenStore()
    }

    private func makeAuthRepository() -> AuthRepository {
        DefaultAuthRepository(
            authService: makeAuthService(),
            tokenStore: makeTokenStoreUseCase()
        )
    }

    private func makeAuthService() -> AuthService {
         DefaultAuthService()
     }

    private func makeDeviceService() -> DeviceService {
        DefaultDeviceService()
    }

    private func makeDeviceRepository() -> DeviceRepository {
        DefaultDeviceRepository(service: makeDeviceService())
    }

    private func makeDeviceUseCase() -> DeviceUseCase {
        DefaultDeviceUseCase(repository: makeDeviceRepository())
    }


    private func makeSocialLoginUseCase() -> SocialLoginUseCase {
        DefaultSocialLoginUseCase(
            credentialRepository: makeSocialCredentialRepository(),
            authRepository: makeAuthRepository()
        )
    }

    private func makeLoginViewModel() -> LoginViewModel {
        return LoginViewModel(
            socialLoginUseCase: makeSocialLoginUseCase(),
            deviceUseCase: makeDeviceUseCase(),
            tokenStore: makeTokenStoreUseCase()
        )
    }

    private func makeLoginOnBoardingViewModel() -> LoginOnBoardingViewModel {
        return LoginOnBoardingViewModel()
    }
}

// MARK: - VerificationCodeDIContainer

extension AppDIContainer {
    private func makeVerificationCodeService() -> VerificationCodeService {
        return DefaultVerificationCodeService()
    }

    private func makeVerificationCodeRespository() -> VerificationCodeRepository {
        return DefaultVerificationCodeRepository(service: makeVerificationCodeService())
    }

    private func makeVerifyCodeUseCase() -> VerificationCodeUseCase {
        return DefaultVerificationCodeUseCase(repository: makeVerificationCodeRespository())
    }

    private func makeVerificationCodeViewModel() -> VerificationCodeViewModel {
        return VerificationCodeViewModel(verifyCodeUseCase: makeVerifyCodeUseCase())
    }
}

// MARK: - OnBoardingDiContainer

extension AppDIContainer {
    
    private func makeOnBoardingService() -> OnBoardingService {
        DefaultOnBoardingService()
    }

    private func makeOnBoardingRepository() -> OnBoardingRepository {
        DefaultOnBoardingRepository(service: makeOnBoardingService())
    }

    private func makeOnBoardingUseCase() -> OnBoardingUseCase {
        DefaultOnBoardingUseCase(onBoardingRepository: makeOnBoardingRepository())
    }

    private func makeOnBoardingViewModel() -> OnBoardingViewModel {
        OnBoardingViewModel(
            useCase: makeOnBoardingUseCase(),
            deviceUseCase: makeDeviceUseCase(),
            uploadImageUseCase: makeUploadImageUseCase()
        )
    }
}

// MARK: - DiaryDIContainer

extension AppDIContainer {
    
    private func makeDiaryWritingService() -> DiaryWritingService {
        return DefaultDiaryWritingService()
    }

    private func makeDiaryWritingRepository() -> DiaryWritingRepository {
        return DefaultDiaryWritingRepository(service: makeDiaryWritingService())
    }

    private func makeDiaryWritingUseCase() -> DiaryWritingUseCase {
        return DefaultDiaryWritingUseCase(repository: makeDiaryWritingRepository())
    }
}

// MARK: - TemporaryDiaryDIContainer
extension AppDIContainer {

    private func makeDiaryDraftLocalDataSource() -> DiaryDraftLocalDataSource {
        return DefaultDiaryDraftLocalDataSource(
            viewContext: CoreDataStorage.shared.viewContext,
            backgroundContext: CoreDataStorage.shared.backgroundContext
        )
    }

    private func makeTemporaryDiaryRepository() -> TemporaryDiaryRepository {
        return DefaultTemporaryDiaryRepository(localDataSource: makeDiaryDraftLocalDataSource())
    }

    private func makeSaveTemporaryDiaryUseCase() -> SaveTemporaryDiaryUseCase {
        return DefaultSaveTemporaryDiaryUseCase(
            temporaryDiaryRepository: makeTemporaryDiaryRepository()
        )
    }
    
    private func makeFetchTemporaryDiaryUseCase() -> FetchTemporaryDiaryUseCase {
        return DefaultFetchTemporaryDiaryUseCase(
            temporaryDiaryRepository: makeTemporaryDiaryRepository()
            )
    }

    private func makeDiaryWritingViewModel() -> DiaryWritingViewModel {
        return DiaryWritingViewModel(
            diaryWritingUseCase: makeDiaryWritingUseCase(),
            uploadImageUseCase: makeUploadImageUseCase(),
            saveTemporaryDiaryUseCase: makeSaveTemporaryDiaryUseCase(),
            fetchTemporaryDiaryUseCase: makeFetchTemporaryDiaryUseCase()
        )
    }
}


// MARK: - DiaryDetailDIContainer

extension AppDIContainer {
    private func makeDeleteDiaryUseCase() -> DeleteDiaryUseCase {
        return DefaultDeleteDiaryUseCase(repository: makeDeleteDiaryRepository())
    }
    
    private func makeDeleteDiaryRepository() -> DeleteDiaryRepository {
        return DefaultDeleteDiaryRepository(service: makeDiaryControlService())
    }
    
    private func makeDiaryControlService() -> DiaryControlService {
        return DefaultDiaryControlService()
    }
}

extension AppDIContainer {
    private func makeDiaryAdWatchService() -> DiaryAdWatchService {
        return DefaultDiaryAdWatchService()
    }

    private func makeDiaryAdWatchRepository() -> DiaryAdWatchRepository {
        return DefaultDiaryAdWatchRepository(service: makeDiaryAdWatchService())
    }

    func makeDiaryAdWatchUseCase() -> DiaryAdWatchUseCase {
        return DefaultDiaryAdWatchUseCase(repository: makeDiaryAdWatchRepository())
    }
}

extension AppDIContainer {
    private func makePublishDiaryUseCase() -> PublishDiaryUseCase {
        return DefaultPublishDiaryUseCase(repository: makePublishDiaryRepository())
    }
    
    private func makePublishDiaryRepository() -> PublishDiaryRepository {
        return DefaultPublishDiaryRepository(service: makeDiaryControlService())
    }
}

extension AppDIContainer {
    private func makeDiaryDetailViewModel(diaryId: Int) -> DiaryDetailViewModel {
        return DiaryDetailViewModel(diaryId: diaryId, deleteDiaryUseCase: makeDeleteDiaryUseCase(), publishDiaryUseCase: makePublishDiaryUseCase())
    }
        
    private func makeFeedbackViewModel(diaryId: Int) -> FeedbackViewModel {
        return FeedbackViewModel(diaryId: diaryId, diaryDetailUseCase: makeDiaryDetailUseCase(), feedbackUseCase: makeFeedbackUseCase(), homeUseCase: makeHomeUseCase())
    }
    
    private func makeFeedbackUseCase() -> FeedbackUseCase {
        return DefaultFeedbackUseCase(repository: makeFeedbackRepository())
    }
    
    private func makeFeedbackRepository() -> FeedbackRepository {
        return DefaultFeedbackRepository(service: makeFeedbackService())
    }
    
    private func makeFeedbackService() -> FeedbackService {
        return DefaultFeedbackService()
    }
        
    private func makeRecommendedExpressionViewModel(diaryId: Int) -> RecommendedExpressionViewModel {
        return RecommendedExpressionViewModel(diaryId: diaryId, recommendedExpressionUseCase: makeRecommendedExpressionUseCase(), toggleBookmarkUseCase: makeToggleBookmarkUseCase())
    }
    
    private func makeDiaryDetailUseCase() -> DiaryDetailUseCase {
        return DefaultDiaryDetailUseCase(repository: makeDiaryDetailRepository())
    }
    
    private func makeDiaryDetailRepository() -> DiaryDetailRepository {
        return DefaultDiaryDetailRepository(service: makeDiaryDetailService())
    }
    
    private func makeDiaryDetailService() -> DiaryDetailService {
        return DefaultDiaryDetailService()
    }
    
    private func makeRecommendedExpressionUseCase() -> RecommendedExpressionUseCase {
        return DefaultRecommendedExpressionUseCase(repository: makeRecommendedRepository())
    }
    
    private func makeRecommendedRepository() -> RecommendedExpressionRepository {
        return DefaultRecommendedExpressionRepository(service: makeRecommendedService())
    }
    
    private func makeRecommendedService() -> RecommendedExpressionService {
        return DefaultRecommendedExpressionService()
    }
}

// MARK: - HomeDIContainer

extension AppDIContainer {

    private func makeLocalPushRepository() -> LocalPushRepository {
        return DefaultLocalPushRepository()
    }

    func makeLocalPushUseCase() -> LocalPushUseCase {
        return DefaultLocalPushUseCase(repository: makeLocalPushRepository())
    }

    private func makeHomeService() -> HomeService {
        return DefaultHomeService()
    }

    private func makeHomeRepository() -> HomeRepository {
        return DefaultHomeRepository(service: makeHomeService())
    }

    private func makeHomeUseCase() -> HomeUseCase {
        return DefaultHomeUseCase(repository: makeHomeRepository())
    }

    private func makeHomeAdWatchService() -> HomeAdWatchService {
        return DefaultHomeAdWatchService()
    }

    private func makeHomeAdWatchRepository() -> HomeAdWatchRepository {
        return DefaultHomeAdWatchRepository(service: makeHomeAdWatchService())
    }

    private func makeHomeAdWatchUseCase() -> HomeAdWatchUseCase {
        return DefaultHomeAdWatchUseCase(repository: makeHomeAdWatchRepository())
    }
    
    private func makeHomeViewModel() -> HomeViewModel {
        return HomeViewModel(
            useCase: makeHomeUseCase(),
            fetchTemporaryDiaryUseCase: makeFetchTemporaryDiaryUseCase(),
            localPushUseCase: makeLocalPushUseCase(),
            homeAdWatchUseCase: makeHomeAdWatchUseCase(),
            diaryReminderUseCase: makeDiaryReminderUseCase(),
            diaryAdWatchUseCase: makeDiaryAdWatchUseCase()
        )
    }
}

// MARK: - WrapUpDIContainer

extension AppDIContainer {
    private func makeWrapUpService() -> WrapUpService {
        return DefaultWrapUpService()
    }

    private func makeWrapUpRepository() -> WrapUpRepository {
        return DefaultWrapUpRepository(service: makeWrapUpService())
    }

    private func makeWrapUpUseCase() -> WrapUpUseCase {
        return DefaultWrapUpUseCase(repository: makeWrapUpRepository())
    }

    public func makeWrapUpViewController() async throws -> WrapUpViewController {
        let useCase = makeWrapUpUseCase()
        let wrapUp = try await useCase.fetchWrapUp()
        let viewModel = WrapUpViewModel(wrapUp: wrapUp, useCase: useCase)
        await viewModel.loadDiaryImages()
        return WrapUpViewController(viewModel: viewModel)
    }
}

// MARK: - WidgetDIContainer

extension AppDIContainer {
    private func makeWidgetTopicService() -> WidgetTopicService {
        return DefaultWidgetTopicService()
    }

    private func makeWidgetStreakService() -> WidgetStreakService {
        return DefaultWidgetStreakService()
    }

    private func makeWidgetRepository() -> WidgetRepository {
        return DefaultWidgetRepository(
            topicService: makeWidgetTopicService(),
            streakService: makeWidgetStreakService()
        )
    }

    private func makeWidgetUseCase() -> WidgetUseCase {
        return DefaultWidgetUseCase(repository: makeWidgetRepository())
    }
}

// MARK: - LoadingDIContainer

extension AppDIContainer {
    private func makeLoadingViewModel() -> LoadingViewModel {
        return LoadingViewModel(
            diaryWritingUseCase: makeDiaryWritingUseCase(),
            uploadImageUseCase: makeUploadImageUseCase(),
            diaryAdWatchUseCase: makeDiaryAdWatchUseCase(),
            diaryReminderUseCase: makeDiaryReminderUseCase()
        )
    }
}

// MARK: - WordBookDIContainer

extension AppDIContainer {
    private func makeWordBookService() -> WordBookService {
        return DefaultWordBookService()
    }

    private func makeWordBookRepository() -> WordBookRepository {
        return DefaultWordRepository(service: makeWordBookService())
    }

    private func makeWordBookUseCase() -> WordBookUseCase {
        return DefaultWordBookUseCase(repository: makeWordBookRepository())
    }

    private func makeToggleBookmarkUseCase() -> ToggleBookmarkUseCase {
        return DefaultToggleBookmarkUseCase(repository: makeWordBookRepository())
    }

    private func makeWordBookViewmodel() -> WordBookViewModel {
        return WordBookViewModel(fetchWordListUseCase: makeWordBookUseCase(), toggleBookmarkUseCase: makeToggleBookmarkUseCase())
    }

    private func makeWordBookStudyViewModel() -> WordBookStudyViewModel {
        return WordBookStudyViewModel(useCase: makeWordBookUseCase())
    }
}

//MARK: - MypageDIContainer

extension AppDIContainer {

    private func makeMypageUseCase() -> MypageUseCase {
        return DefaultMypageUseCase(authRepository: makeAuthRepository())
    }

    private func makeMypageViewModel() -> MypageViewModel {
        return MypageViewModel(mypageUseCase: makeMypageUseCase(), fetchUserProfileUseCase: makefetchUserProfileUseCase())
    }
}

// MARK: - PaywallDIContainer

extension AppDIContainer {

    private func makePaywallViewModel() -> PaywallViewModel {
        return PaywallViewModel()
    }

    public func makePaywallViewController() -> PaywallViewController {
        return PaywallViewController(viewModel: makePaywallViewModel(), diContainer: self)
    }
}

//MARK: - BlockUserDIContainer

extension AppDIContainer {

    private func makeMockBlockUserService() -> BlockUserService {
        //TODO: - mock 변경하기!
        return MockBlockUserService()
    }

    private func makeBlockUserRepository() -> BlockUserRepository {
        return DefaultBlockUserRepository(service: makeMockBlockUserService())
    }
    private func makeBlockUserUsecase() -> BlockUserUseCase {
        return DefaultBlockUserUseCase(repository: makeBlockUserRepository())
    }

    private func makeBlockUserViewModel() -> BlockUserViewModel {
        return BlockUserViewModel(blockUserUseCase: makeBlockUserUsecase())
    }
}

// MARK: - NotificationDIContainer

extension AppDIContainer {

    private func makeNotificationSettingService() -> DefaultNotificationSettingService {
        return DefaultNotificationSettingService()
    }
    
    private func makeNotificationSettingRepository() -> AlarmSettingRepository {
        return DefaultAlarmSettingRepository(service: makeNotificationSettingService())
    }
    
    private func makeNotificationUseCase() -> AlarmSettingUseCase {
        return DefaultAlarmSettingUseCase(repository: makeNotificationSettingRepository())
    }
    
    private func makeDiaryReminderLocalDataSource() -> DiaryReminderLocalDataSource {
        return DiaryReminderLocalDataSource()
    }
    
    private func makeDiaryReminderRepository() -> DiaryReminderRepository {
        return DefaultDiaryReminderRepository(localDataSource: makeDiaryReminderLocalDataSource())
    }
    
    func makeDiaryReminderUseCase() -> DiaryReminderUseCase {
        return DefaultDiaryReminderUseCase(repository: makeDiaryReminderRepository())
    }
    
    private func makeNotificationSettingViewModel() -> NotificationSettingViewModel {
        return NotificationSettingViewModel(
            useCase: makeNotificationUseCase(),
            diaryReminderUseCase: makeDiaryReminderUseCase()
        )
    }
}

// MARK: - ReminderTimeDIContainer

extension AppDIContainer {

    private func makeReminderTimeSettingViewModel() -> ReminderTimeSettingViewModel {
        return ReminderTimeSettingViewModel(diaryReminderUseCase: makeDiaryReminderUseCase())
    }

    func makeReminderTimeSettingViewController() -> ReminderTimeSettingViewController {
        return ReminderTimeSettingViewController(
            viewModel: makeReminderTimeSettingViewModel(),
            diContainer: self
        )
    }
}

// MARK: - FollowListDIContainer

extension AppDIContainer {

    private func makeFollowListService() -> FollowListService {
        return DefaultFollowListService() // TODO: 실제 API 서비스로 교체
    }

    private func makeFollowListRepository() -> FollowListRepository {
        return DefaultFollowListRepository(service: makeFollowListService())
    }

    private func makeFollowListUseCase() -> FollowListUseCase {
        return DefaultFollowListUseCase(
            followListRepository: makeFollowListRepository(),
            followingRepository: makeFollowingRepository()
        )
    }

    private func makeFollowListViewModel(targetUserId: Int) -> FollowListViewModel {
        return FollowListViewModel(
            followListUseCase: makeFollowListUseCase(),
            targetUserId: targetUserId
        )
    }
    func makeFollowListViewController(targetUserId: Int) -> FollowListViewController {
        let viewController = FollowListViewController(
            viewModel: makeFollowListViewModel(targetUserId: targetUserId),
            diContainer: self
        )
        return viewController
    }
}

// MARK: - SharedDiaryDIContainer

extension AppDIContainer {
    
    private func makeSharedDiaryService() -> SharedDiaryService {
        return DefaultSharedDiaryService()
    }
    
    private func makeSharedDiaryRepository() -> SharedDiaryRepository {
        return DefaultSharedDiaryRepository(service: makeSharedDiaryService())
    }
    
    private func makeSharedDiaryUseCase() -> SharedDiaryUseCase {
        return DefaultSharedDiaryUseCase(repository: makeSharedDiaryRepository())
    }
    
    private func makeSharedDiaryViewModel(diaryId: Int) -> SharedDiaryViewModel {
        return SharedDiaryViewModel(diaryId: diaryId, sharedDiaryUseCase: makeSharedDiaryUseCase(), toggleLikeUseCase: makeToggleLikeUseCase(), publishDiaryUseCase: makePublishDiaryUseCase(), blockUserUseCase: makeBlockUserUsecase())
    }
    
    func makeSharedDiaryViewController(diaryId: Int) -> SharedDiaryViewController {
        return SharedDiaryViewController(viewModel: makeSharedDiaryViewModel(diaryId: diaryId), diContainer: self, diaryId: diaryId)
    }
    
    func makeToggleLikeUseCase() -> ToggleLikeUseCase {
        return DefaultToggleLikeUseCase(repository: makeSharedDiaryRepository())
    }
}

// MARK: - FeedSearchDIContainer

extension AppDIContainer {
    
    private func makeFollowingService() -> FollowingService {
        return DefaultFollowingService()
    }

    private func makeFollowingRepository() -> FollowingRepository {
        return DefaultFollowingRepository(service: makeFollowingService())
    }
    
    private func makeFeedSearchService() -> FeedSearchService {
        return DefaultFeedSearchService()
    }

    private func makeFeedSearchRepository() -> FeedSearchRepository {
        return DefaultFeedSearchRepository(service: makeFeedSearchService())
    }

    private func makeFeedSearchUseCase() -> FeedSearchUseCase {
        return DefaultFeedSearchUseCase(
            feedRepository: makeFeedSearchRepository(),
            followingRepository: makeFollowingRepository()
        )
    }

    private func makeFeedSearchViewModel() -> FeedSearchViewModel {
        return FeedSearchViewModel(useCase: makeFeedSearchUseCase())
    }
}

// MARK: - NotificiatoinDIContainer

extension AppDIContainer {
    private func makeNotificationService() -> DefaultNotificationService {
        return DefaultNotificationService()
    }

    private func makeNotificationRepository() -> NotificationRepository {
        return DefaultNotificationRepository(service: makeNotificationService())
    }

    private func makeNotificationuseCase() -> NotificationUseCase {
        return DefaultNotificationUseCase(repository: makeNotificationRepository())
    }

    private func makeNotificationViewModel() -> NotificationViewModel {
        return NotificationViewModel(useCase: makeNotificationuseCase())
    }
}

// MARK: - NotificationDetailDIContainer

extension AppDIContainer {
    private func makeNotificationDetailviewmodel(notiId: Int) -> NotificationDetailViewModel {
        return NotificationDetailViewModel(notiId: notiId, useCase: makeNotificationuseCase())
    }
}

// MARK: - FeedDIContainer
extension AppDIContainer {
    
    // ViewModel
    /// FeedViewController용 ViewModel
    private func makeFeedViewModel() -> FeedViewModel {
        return FeedViewModel(
            feedUseCase: makeFeedUseCase(),
            publishDiaryUseCase: makePublishDiaryUseCase(),
            toggleLikeUseCase: makeToggleLikeUseCase(),
            homeUseCase: makeHomeUseCase(),
            type: nil
        )
    }
    
    /// FeedListViewController용 ViewModel
    private func makeFeedViewModel(type: FeedListType) -> FeedViewModel {
        return FeedViewModel(
            feedUseCase: makeFeedUseCase(),
            publishDiaryUseCase: makePublishDiaryUseCase(),
            toggleLikeUseCase: makeToggleLikeUseCase(),
            homeUseCase: makeHomeUseCase(),
            type: type
        )
    }
    
    // UseCase
    private func makeFeedUseCase() -> FeedUseCase {
        DefaultFeedUseCase(repository: makeFeedRepository())
    }
    
    // Repository
    private func makeFeedRepository() -> FeedRepository {
        return DefaultFeedRepository(service: makeFeedService())
    }
    
    // Service
    private func makeFeedService() -> FeedService {
        return DefaultFeedService()
    }
}


// MARK: - FeedProfileDIContainer
extension AppDIContainer {
    
    // FeedProfile (공유/공감)
    private func makeFeedProfileViewModel(
        type: FeedProfileType,
        targetUserId: Int64
    ) -> FeedProfileViewModel {
        return FeedProfileViewModel(
            feedUseCase: makeFeedProfileUseCase(),
            profileInfoUseCase: makeFeedProfileInfoUseCase(),
            followUseCase: makeFollowListUseCase(),
            publishDiaryUseCase: makePublishDiaryUseCase(),
            toggleLikeUseCase: makeToggleLikeUseCase(),
            blockUserUseCase: makeBlockUserUsecase(),
            type: type,
            targetUserId: targetUserId
        )
    }
    
    private func makeFeedProfileUseCase() -> FeedProfileUseCase {
        DefaultFeedProfileUseCase(repository: makeFeedProfileRepository())
    }
    
    private func makeFeedProfileRepository() -> FeedProfileRepository {
        DefaultFeedProfileRepository(service: makeFeedProfileService())
    }
    
    private func makeFeedProfileService() -> FeedProfileService {
        return DefaultFeedProfileService()
    }
        
    // FeedProfileInfo (프로필 정보)
    private func makeFeedProfileInfoUseCase() -> FeedProfileInfoUseCase {
        DefaultFeedProfileInfoUseCase(repository: makeFeedProfileInfoRepository())
    }
    
    private func makeFeedProfileInfoRepository() -> FeedProfileInfoRepository {
        DefaultFeedProfileInfoRepository(service: makeFeedProfileInfoService())
    }
    
    private func makeFeedProfileInfoService() -> FeedProfileInfoService {
        return DefaultFeedProfileInfoService()
    }

    //MARK: - UploadImageDIContainer

    private func makeUploadImageUseCase() -> UploadImageUseCase {
        DefaultUploadImageUseCase(repository: makeUploadImageRepository())
    }

    private func makeUploadImageRepository() -> DefaultPresignedImageUploadRepository {
        DefaultPresignedImageUploadRepository(service: makeUploadImageService())
    }

    private func makeUploadImageService() -> PresignedURLService {
        DefaultPresignedURLService()
    }

    //MARK: - EditProfileDIContainer

    private func makefetchUserProfileUseCase() -> FetchUserProfileUseCase {
        return DefaultFetchUserProfileUseCase(repository: makeUserProfileRepository())
    }

    private func makeUserProfileRepository() -> UserProfileRepository {
        return DefaultUserProfileRepository(service: makeUserProfileService())
    }

    private func makeUserProfileService() -> UserProfileService {
        return DefaultUserProfileService()
    }

    private func makeEditProfileViewModel() -> EditProfileViewModel {
        return EditProfileViewModel(fetchUserProfileUseCase: makefetchUserProfileUseCase(), uploadImageUseCase: makeUploadImageUseCase(), mypageUseCase: makeMypageUseCase())
    }

    private func makeNicknameEditViewModel(currentNickname: String) -> NicknameEditViewModel {
        return NicknameEditViewModel(
            currentNickname: currentNickname,
            onBoardingUseCase: makeOnBoardingUseCase(),
            userProfileUseCase: makefetchUserProfileUseCase()
        )
    }
}
