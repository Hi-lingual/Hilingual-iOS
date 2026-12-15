//
//  ViewControllerFactory.swift
//  HilingualPresentation
//
//  Created by 성현주 on 7/5/25.
//

import Foundation

@MainActor
public protocol ViewControllerFactory {
    func makeSplashViewController() -> SplashViewController
    func makeTabBarViewController() -> TabBarViewController
    func makeLoginViewController() -> LoginViewController
    func makeLoginOnBoardingViewController() -> LoginOnBoardingViewController
    func makeOnboardingViewController() -> OnBoardingViewController
    func makeHomeViewController() -> HomeViewController
    func makeWrapUpViewController() async throws -> WrapUpViewController
    func makeMypageViewController() -> MypageViewController
    func makeLoadingViewController() -> LoadingViewController
    func makeWordBookViewController() -> WordBookViewController
    func makeWordBookStudyViewController(words: [PhraseData]) -> WordBookStudyViewController
    func makeDiaryDetailViewController(diaryId: Int) -> DiaryDetailViewController
    func makeFeedbackViewController(diaryId: Int) -> FeedbackViewController
    func makeDiaryExportViewController(
        diaryId: Int,
        data: DiaryViewData,
        topic: String
    ) -> DiaryExportViewController
    func makeRecommendedExpressionViewController(diaryId: Int) -> RecommendedExpressionViewController
    func makeDiaryWritingViewController(
        topicData: (String, String)?,
        selectedDate: Date,
        shouldLoadDraft: Bool,
        isRecoveryWriting: Bool
    ) -> DiaryWritingViewController
    func makeVerificationCodeViewController() -> VerificationCodeViewController
    func makeFollowListViewController(targetUserId:Int) -> FollowListViewController
    func makeSharedDiaryViewController(diaryId: Int) -> SharedDiaryViewController
    func makeFeedSearchViewController() -> FeedSearchViewController
    func makeNotificationViewController() -> NotificationViewController
    func makeNotificationDetailViewController(notiId: Int) -> NotificationDetailViewController
    func makeFeedViewController() -> FeedViewController
    func makeFeedListViewController(type: FeedListType) -> FeedListViewController
    func makeMyFeedProfileViewController() -> MyFeedProfileViewController
    func makeUserFeedProfileViewController(userId: Int64) -> UserFeedProfileViewController
    func makeFeedProfileListViewController(
        type: FeedProfileListType,
        userId: Int64
    ) -> FeedProfileViewController
    func makeEditProfileViewController() -> EditProfileViewController
    func makeNicknameEditViewController(currentNickname: String) -> NicknameEditViewController
    func makeBlockUserViewController() -> BlockUserViewController
    func makeNotificationSettingViewController() -> NotificationSettingViewController
    func makeReminderTimeSettingViewController() -> ReminderTimeSettingViewController
    func makePaywallViewController() -> PaywallViewController
}
