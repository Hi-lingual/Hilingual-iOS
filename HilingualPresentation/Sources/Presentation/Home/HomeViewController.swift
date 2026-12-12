//
//  HomeViewController.swift
//  Hilingual
//
//  Created by 조영서 on 7/9/25.
//

import UIKit
import Combine
import HilingualCore
@preconcurrency import GoogleMobileAds

public final class HomeViewController: BaseUIViewController<HomeViewModel> {
    
    // MARK: - Properties
    
    private var hasShownOnboardingBottomSheet = false
    private var isShowingOnboardingBottomSheet = false
    private var onboardingBottomSheet: OnboardingBottomSheet?
    private var overlayView: UIControl?
    private let homeView = HomeView()
    let dialog = Dialog()
    private let homeModal = HomeModal()
    private let notificationPermissionModal = NotificationReminderModalView()
    private let input = HomeViewModel.Input()
    private var currentDateRequestCancellable: AnyCancellable?
    private var diaryDetailFetchCancellable: AnyCancellable?
    private var pendingDraftDate: Date?
    private var pendingDraftTopic: (String, String)?
    private var pendingDraftIsRecovery = false
    private var pendingRecoveryDate: Date?
    private var recoveryTickets = 0
    private var didLoadFilledDates = false
    private var temporarilyDismissedRecoveryMonth: String?
    private var isRecoveryWritingFlowActive = false
    private var recoveredDateKeys: Set<String> = []
    private let recoveredDateStorageKey = "home.recoveredDateKeys"
    private let dismissedRecoveryModalMonthStorageKey = "home.dismissedRecoveryModalMonth"
    private let didShowNotificationPermissionModalStorageKey = "home.didShowNotificationPermissionModal"
    private let localPushPermissionService = LocalPushPermissionService()
    private var rewardedInterstitial: RewardedInterstitialAd?
    private var didEarnRecoveryReward = false
    private var recoveryTransitionOverlay: UIView?
    // TODO: 연말결산 이벤트 종료 후 제거
    private let wrapUpBanner = WrapUpBanner()
    private var isLoadingWrapUp = false
    private var diaryInterstitial: InterstitialAd?
    private var diaryInterstitialLoadedAt: Date?
    private var isLoadingDiaryInterstitial = false
    private var pendingDiaryAd: (ad: InterstitialAd, diaryId: Int?)?
    
    // MARK: - Life Cycle
    
    public override func setUI() {
        super.setUI()
        view.addSubviews(homeView)
    }
    
    public override func setLayout() {
        homeView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        loadRecoveredDatesFromStorage()
        refreshUserInfo()
        homeView.selectedInfo.reset()
        
        let selectedDate = homeView.calendarView.selectedDate ?? Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: selectedDate)
        let month = calendar.component(.month, from: selectedDate)
        
        input.monthChange.send((year, month))
        checkAndRequestLocalPushPermission()
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AmplitudeManager.shared.send(.viewPage(page: .home))
        showOnboardingBottomSheet()

        if !isShowingOnboardingBottomSheet && !isHomeModalVisible {
            MilestonePopupPresenter.presentIfNeeded(from: self)
        }
    }
    
    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        if isRecoveryWritingFlowActive { return }
        temporarilyDismissedRecoveryMonth = nil
    }
    
    // MARK: - Bind
    
    public override func bind(viewModel: HomeViewModel) {
        let today = Date()
        homeView.calendarView.selectedDate = today
        homeView.calendarView.reload(for: today)
        homeView.selectedInfo.setSelectedDate(today)

        homeView.calendarView.onDateSelected = { [weak self] date in
            self?.fetchAndShowDateInfo(for: date)
        }
        
        homeView.onMonthChanged = { [weak self] year, month in
            guard let self else { return }
            
            let calendar = Calendar.current
            let today = Date()
            let selectedDate: Date
            if calendar.component(.year, from: today) == year,
               calendar.component(.month, from: today) == month {
                selectedDate = today
            } else {
                selectedDate = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
            }
            
            self.homeView.selectedInfo.updateView(
                for: selectedDate,
                diaryId: nil,
                isPublished: nil,
                remainingTime: 0,
                topicData: nil,
                diaryData: nil,
                imageURL: nil
            )
            
            self.homeView.selectedInfo.reset()
            self.homeView.calendarView.select(date: selectedDate)
            self.fetchAndShowDateInfo(for: selectedDate)
            self.input.monthChange.send((year, month))
        }
        
        let output = viewModel.transform(input: input)
        
        output.userInfo
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorPresenter.show(error, form: .fullPage, page: .home) {
                        self?.retryHomeInitialLoad()
                    }
                }
            }, receiveValue: { [weak self] userInfo in
                self?.errorPresenter.dismiss()
                self?.updateUserInfo(userInfo)
            })
            .store(in: &viewModel.cancellables)
        
        output.monthInfo
            .receive(on: RunLoop.main)
            .sink { [weak self] monthInfo in
                guard let self else { return }
                
                self.didLoadFilledDates = true
                self.homeView.calendarView.filledDates = monthInfo.writtenDates
                self.homeView.calendarView.recoveredDates = self.mergedRecoveredDates(
                    with: monthInfo.recoveredDates
                )
                self.fetchAndShowDateInfo(for: self.homeView.calendarView.selectedDate ?? Date())
                self.presentActiveHomeModalIfNeeded()
            }
            .store(in: &viewModel.cancellables)
        
        viewModel.hasDraft
            .receive(on: RunLoop.main)
            .sink { [weak self] hasDraft in
                guard let self else { return }
                
                let date = self.pendingDraftDate ?? self.homeView.calendarView.selectedDate ?? Date()
                let topic = self.pendingDraftTopic
                let isRecoveryWriting = self.pendingDraftIsRecovery
                
                if hasDraft {
                    self.hideRecoveryTransitionOverlay()
                    self.showDraftDialog(
                        selectedDate: date,
                        topicData: topic,
                        isRecoveryWriting: isRecoveryWriting
                    )
                } else {
                    self.goToDiaryWritingView(
                        topicData: topic,
                        selectedDate: date,
                        shouldLoadDraft: false,
                        isRecoveryWriting: isRecoveryWriting
                    )
                }
            }
            .store(in: &viewModel.cancellables)
    }
    
    // MARK: - Action

    public override func addTarget() {
        
        // TODO: 연말결산 이벤트 종료 후 제거
        wrapUpBanner.addTarget(self, action: #selector(wrapUpBannerTapped), for: .touchUpInside)
        NotificationCenter.default.addObserver(
            self, selector: #selector(updateWrapUpBanner),
            name: WrapUpAvailability.didChange, object: nil
        )
        updateWrapUpBanner()

        homeView.selectedInfo.cardTopicView.onTapWriteDiary = { [weak self] in
            guard let self else { return }
            guard let selectedDate = self.homeView.calendarView.selectedDate else { return }

            AmplitudeManager.shared.send(
                .clickHomeDiaryWrite(openTime: Date().timeIntervalSince1970)
            )

            let topic = self.homeView.selectedInfo.topicData

            self.pendingDraftDate = selectedDate
            self.pendingDraftTopic = topic
            self.pendingDraftIsRecovery = self.isRecoveredDate(selectedDate)

            self.input.checkDraft.send(selectedDate)
        }

        homeView.selectedInfo.onDiaryPreviewTapped = { [weak self] in
            guard let self,
                  let date = self.homeView.calendarView.selectedDate else { return }
            
            self.diaryDetailFetchCancellable = self.viewModel?.fetchDiary(for: date)
                .receive(on: RunLoop.main)
                .sink(receiveCompletion: { _ in }, receiveValue: { [weak self] diary in
                    guard let self, let diary else { return }
                    self.openDiaryDetail(diaryId: diary.diaryId, isAdWatched: diary.isAdWatched)
                })
        }

        homeView.selectedInfo.onMoreButtonTapped = { [weak self] _ in
            guard let self else { return }
            
            if self.homeView.selectedInfo.menu.isHidden {
                self.showOverlay()
            } else {
                self.dismissMenu()
            }
        }
        
        homeView.selectedInfo.onMenuAction = { [weak self] action, diaryId in
            guard let self else { return }

            let menuName: AnalyticsEvent.HomeMenuName
            switch action {
            case .publish: menuName = .publish
            case .unpublish: menuName = .unpublish
            case .delete: menuName = .delete
            }
            AmplitudeManager.shared.send(.clickHomeMoreMenu(menuName: menuName))

            switch action {
            case .publish:
                self.showDialog(for: .publish, diaryId: diaryId)

            case .unpublish:
                self.showDialog(for: .unpublish, diaryId: diaryId)

            case .delete:
                AmplitudeManager.shared.send(.clickHomeDeleteModal)
                self.dismissMenu()
                self.showDialog(for: .delete, diaryId: diaryId)
            }
        }
        
        homeView.profileView.alarmButton.addTarget(
            self,
            action: #selector(alarmButtonTapped),
            for: .touchUpInside
        )
        
        let profileTapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(profileImageTapped)
        )
        
        homeView.profileView.profileImageView.isUserInteractionEnabled = true
        homeView.profileView.profileImageView.addGestureRecognizer(profileTapGesture)
        
        homeView.selectedInfo.onTapRecovery = { [weak self] in
            guard let self else { return }
            guard let selectedDate = self.homeView.calendarView.selectedDate else { return }
            
            AmplitudeManager.shared.send(.clickHomeStreakRevive)
            
            self.pendingRecoveryDate = selectedDate
            self.isRecoveryWritingFlowActive = true
            self.loadInterstitialAdAndPresent()
        }
    }
    
    // MARK: - Private Methods
    
    // TODO: 연말결산 이벤트 종료 후 제거
    @objc private func updateWrapUpBanner() {
        let isAvailable = WrapUpAvailability.shared.isAvailable
        homeView.calendarView.setTopAccessory(
            isAvailable ? wrapUpBanner : nil,
            height: isAvailable ? 72 : 0
        )
    }

    // TODO: 연말결산 이벤트 종료 후 제거
    @objc private func wrapUpBannerTapped() {
        guard WrapUpAvailability.shared.isAvailable else { return }
        AmplitudeManager.shared.send(.wrapupBannerClick)
        goToWrapUpView()
    }

    // TODO: 연말결산 이벤트 종료 후 제거
    private func goToWrapUpView() {
        guard WrapUpAvailability.shared.isAvailable, !isLoadingWrapUp else { return }
        isLoadingWrapUp = true
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.center = view.center
        view.addSubview(indicator)
        indicator.startAnimating()

        Task { @MainActor [weak self] in
            guard let self else {
                indicator.removeFromSuperview()
                return
            }
            defer {
                self.isLoadingWrapUp = false
                indicator.removeFromSuperview()
            }
            do {
                let wrapUpVC = try await self.diContainer.makeWrapUpViewController()
                guard self.navigationController?.topViewController === self else { return }
                wrapUpVC.hidesBottomBarWhenPushed = true
                wrapUpVC.onWriteDiary = { [weak self] in
                    self?.closeWrapUpAndWriteTodayDiary()
                }
                self.navigationController?.pushViewController(wrapUpVC, animated: true)
            } catch {
                guard self.navigationController?.topViewController === self else { return }
                self.errorPresenter.show(error, form: .modal, page: .home) { [weak self] in
                    self?.goToWrapUpView()
                }
            }
        }
    }
    
    // TODO: 연말결산 이벤트 종료 후 제거
    private func closeWrapUpAndWriteTodayDiary() {
        navigationController?.popToViewController(self, animated: true)
        
        guard let transitionCoordinator = navigationController?.transitionCoordinator else {
            writeTodayDiary()
            return
        }
        
        transitionCoordinator.animate(alongsideTransition: nil) { [weak self] _ in
            self?.writeTodayDiary()
        }
    }
    
    private func writeTodayDiary() {
        let today = Date()
        
        viewModel?.fetchTopic(for: today)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { _ in }, receiveValue: { [weak self] topic in
                guard let self else { return }
                
                self.pendingDraftDate = today
                self.pendingDraftTopic = topic.map { ($0.topicKor, $0.topicEn) }
                self.pendingDraftIsRecovery = false
                
                self.input.checkDraft.send(today)
            })
            .store(in: &viewModel!.cancellables)
    }
    
    nonisolated private func fetchNotificationPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                let status = settings.authorizationStatus
                continuation.resume(returning: status == .authorized
                                            || status == .provisional
                                            || status == .ephemeral)
            }
        }
    }

    private func presentNotificationPermissionModal(on window: UIWindow) {
        guard notificationPermissionModal.superview == nil else { return }

        window.addSubview(notificationPermissionModal)
        notificationPermissionModal.snp.makeConstraints { $0.edges.equalToSuperview() }

        if let bottomSheet = onboardingBottomSheet {
            window.bringSubviewToFront(bottomSheet)
        }

        notificationPermissionModal.configure(
            laterAction: { [weak self] in
                self?.notificationPermissionModal.removeFromSuperview()
            },
            enableAction: { [weak self] in
                self?.notificationPermissionModal.removeFromSuperview()
                self?.openSystemSettings()
            }
        )
        notificationPermissionModal.dialog.showAnimation()
    }
    
    private func showOnboardingBottomSheet() {
        guard UserDefaults.standard.bool(forKey: "showHomeOnboarding") else { return }
        guard !hasShownOnboardingBottomSheet else { return }

        hasShownOnboardingBottomSheet = true
        isShowingOnboardingBottomSheet = true
        
        UserDefaults.standard.set(false, forKey: "showHomeOnboarding")

        let bottomSheet = OnboardingBottomSheet()
        onboardingBottomSheet = bottomSheet
        bottomSheet.onDismiss = { [weak self] in
            guard let self else { return }

            self.onboardingBottomSheet = nil
            self.isShowingOnboardingBottomSheet = false
            self.showNextHomeModal()
        }

        view.window?.addSubview(bottomSheet)
        bottomSheet.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
    
    private func showNextHomeModal() {
        guard !isHomeModalVisible else { return }
        presentActiveHomeModalIfNeeded()
    }
    
    private func finishRecoveryWritingFlowIfNeeded() {
        guard isRecoveryWritingFlowActive else { return }
        guard pendingRecoveryDate == nil,
              rewardedInterstitial == nil,
              recoveryTransitionOverlay == nil else { return }
        
        isRecoveryWritingFlowActive = false
    }
    
    private func presentActiveHomeModalIfNeeded() {
        guard !isShowingOnboardingBottomSheet,
              !UserDefaults.standard.bool(forKey: "showHomeOnboarding"),
              let window = view.window,
              !isHomeModalVisible else { return }

        let context = currentHomeModalContext()
        let isShown = UserDefaults.standard.bool(forKey: didShowNotificationPermissionModalStorageKey)

        guard let policy = HomeModalPolicy.evaluate(context: context, isNotificationPermissionModalShown: isShown) else {
            return
        }

        switch policy {
        case .notificationPermission:
            showNotificationPermissionModalIfNeeded()
        case .recoveryStreak(let date):
            showRecoveryModal(for: date)
        }
    }

    private func currentHomeModalContext() -> HomeModalContext {
        let today = Date()
        let currentMonthKey = monthKey(today)
        return HomeModalContext(
            today: today,
            selectedDate: homeView.calendarView.selectedDate ?? today,
            recoveryTickets: recoveryTickets,
            didLoadFilledDates: didLoadFilledDates,
            filledDates: homeView.calendarView.filledDates,
            recoveredDates: homeView.calendarView.recoveredDates,
            isAlreadyDismissedThisMonth: UserDefaults.standard.string(forKey: dismissedRecoveryModalMonthStorageKey) == currentMonthKey,
            isTemporarilyDismissedThisMonth: temporarilyDismissedRecoveryMonth == currentMonthKey
        )
    }
    
    private func showNotificationPermissionModalIfNeeded() {
        guard shouldShowNotificationPermissionModal() else { return }

        Task {
            let isGranted = await fetchNotificationPermission()

            await MainActor.run { [weak self] in
                guard let self else { return }
                guard !isGranted else {
                    self.markNotificationPermissionModalAsShown()
                    return
                }
                guard let window = self.view.window else { return }

                self.markNotificationPermissionModalAsShown()
                self.presentNotificationPermissionModal(on: window)
            }
        }
    }
    
    private func shouldShowNotificationPermissionModal() -> Bool {
        !UserDefaults.standard.bool(forKey: didShowNotificationPermissionModalStorageKey)
    }
    
    private func markNotificationPermissionModalAsShown() {
        UserDefaults.standard.set(true, forKey: didShowNotificationPermissionModalStorageKey)
    }
    
    private func dateKey(_ date: Date) -> String {
        date.toFormattedString("yyyy-MM-dd")
    }
    
    private func recoveredDatesFromKeys() -> [Date] {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return recoveredDateKeys.compactMap { formatter.date(from: $0) }
    }

    private func mergedRecoveredDates(with serverDates: [Date]) -> [Date] {
        let datesByKey = (serverDates + recoveredDatesFromKeys()).reduce(into: [String: Date]()) { result, date in
            result[dateKey(date)] = date
        }
        return Array(datesByKey.values)
    }

    private func loadRecoveredDatesFromStorage() {
        recoveredDateKeys = Set(UserDefaults.standard.stringArray(forKey: recoveredDateStorageKey) ?? [])
        homeView.calendarView.recoveredDates = recoveredDatesFromKeys()
    }

    private func isRecoveredDate(_ date: Date) -> Bool {
        recoveredDateKeys.contains(dateKey(date)) || homeView.calendarView.recoveredDates.contains {
            Calendar.current.isDate($0, inSameDayAs: date)
        }
    }

    private func saveRecoveredDate(_ date: Date) {
        recoveredDateKeys.insert(dateKey(date))
        UserDefaults.standard.set(Array(recoveredDateKeys), forKey: recoveredDateStorageKey)
        homeView.calendarView.recoveredDates = mergedRecoveredDates(
            with: homeView.calendarView.recoveredDates
        )
    }
    
    private func monthKey(_ date: Date) -> String {
        date.toFormattedString("yyyy-MM")
    }
    
    private func saveDismissedRecoveryModalMonth() {
        UserDefaults.standard.set(monthKey(Date()), forKey: dismissedRecoveryModalMonthStorageKey)
    }
    
    private var isHomeModalVisible: Bool {
        (homeModal.superview != nil && !homeModal.isHidden)
        || (notificationPermissionModal.superview != nil && !notificationPermissionModal.isHidden)
    }
    
    private func showRecoveryModal(for missedDate: Date) {
        guard let window = view.window else { return }
        
        if homeModal.superview == nil {
            window.addSubview(homeModal)
            homeModal.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
        }
        
        homeModal.onDismiss = { [weak self] in
            self?.temporarilyDismissedRecoveryMonth = self?.monthKey(Date())
        }
        homeModal.isHidden = false
        homeModal.configure(
            title: "연속 기록이 끊겼나요?",
            subtitle: "광고 한 번 보면 놓쳤던 날짜의 일기를\n다시 작성할 수 있어요.",
            image: UIImage(resource: .imgModalReturnRecordIos),
            buttonTitle: "기록 살리기",
            buttonText: "나중에 살리기",
            buttonAction: { [weak self] in
                guard let self else { return }
                
                self.saveDismissedRecoveryModalMonth()
                self.homeView.calendarView.select(date: missedDate)
                self.homeModal.dismissModal()
            },
            buttonTextAction: { [weak self] in
                guard let self else { return }
                
                self.saveDismissedRecoveryModalMonth()
                self.homeModal.dismissModal()
            }
        )
        homeModal.showAnimation()
    }

    private func removeFilledDate(_ date: Date) {
        homeView.calendarView.filledDates.removeAll {
            Calendar.current.isDate($0, inSameDayAs: date)
        }
    }

    private func fetchAndShowDateInfo(for date: Date) {
        currentDateRequestCancellable?.cancel()
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let selectedDay = calendar.startOfDay(for: date)
        
        homeView.selectedInfo.setSelectedDate(date)
        homeView.selectedInfo.currentDiaryId = nil

        if isRecoveredDate(date) {
            fetchRecoveredTopicIfAvailable(for: date)
            currentDateRequestCancellable?.store(in: &viewModel!.cancellables)
            return
        }
        
        let isDiaryDate = homeView.calendarView.filledDates.contains {
            calendar.isDate($0, inSameDayAs: date)
        }
        
        if isDiaryDate {
            currentDateRequestCancellable = viewModel?.fetchDiary(for: date)
                .receive(on: RunLoop.main)
                .sink(receiveCompletion: { [weak self] completion in
                    if case .failure = completion {
                        self?.removeFilledDate(date)
                        if self?.isRecoveredDate(date) == true {
                            self?.fetchRecoveredTopicIfAvailable(for: date)
                        } else {
                            self?.homeView.selectedInfo.updateView(
                                for: date,
                                diaryId: nil,
                                isPublished: nil,
                                remainingTime: 0,
                                topicData: nil,
                                diaryData: nil,
                                imageURL: nil
                            )
                        }
                    }
                }, receiveValue: { [weak self] diary in
                    guard let self else { return }
                    
                    if let diary {
                        if !diary.isAdWatched { self.preloadDiaryInterstitialIfNeeded() }
                        self.homeView.selectedInfo.updateView(
                            for: date,
                            diaryId: diary.diaryId,
                            isPublished: diary.isPublished,
                            remainingTime: 0,
                            topicData: nil,
                            diaryData: diary.originalText,
                            imageURL: diary.imageUrl
                        )
                    } else {
                        if selectedDay > today {
                            self.homeView.selectedInfo.updateView(
                                for: date,
                                diaryId: nil,
                                isPublished: nil,
                                remainingTime: 0,
                                topicData: nil,
                                diaryData: nil,
                                imageURL: nil
                            )
                        } else {
                            self.fetchTopicIfNeeded(
                                for: date,
                                today: today,
                                yesterday: yesterday
                            )
                        }
                    }
                })
        } else {
            if isRecoveredDate(date) {
                fetchRecoveredTopicIfAvailable(for: date)
            } else if selectedDay > today {
                homeView.selectedInfo.updateView(
                    for: date,
                    diaryId: nil,
                    isPublished: nil,
                    remainingTime: 0,
                    topicData: nil,
                    diaryData: nil,
                    imageURL: nil
                )
            } else {
                fetchTopicIfNeeded(
                    for: date,
                    today: today,
                    yesterday: yesterday
                )
            }
        }
        
        currentDateRequestCancellable?.store(in: &viewModel!.cancellables)
    }
    
    func showToast(message: String) {
        let toast = ToastMessage()
        view.addSubview(toast)
        toast.configure(type: .basic, message: message)
    }
    
    private func showDraftDialog(
        selectedDate: Date,
        topicData: (String, String)?,
        isRecoveryWriting: Bool
    ) {
        guard let window = view.window else { return }

        window.addSubview(dialog)
        dialog.snp.remakeConstraints {
            $0.edges.equalToSuperview()
        }

        dialog.configure(
            style: .normal,
            title: "작성 중인 일기가 있어요.",
            content: "임시저장한 일기를 이어 쓰시겠어요?",
            leftButtonTitle: "새로 쓰기",
            rightButtonTitle: "이어 쓰기",
            leftAction: { [weak self] in
                guard let self else { return }
                
                self.dialog.dismiss()

                self.goToDiaryWritingView(
                    topicData: topicData,
                    selectedDate: selectedDate,
                    shouldLoadDraft: false,
                    isRecoveryWriting: isRecoveryWriting
                )
            },
            rightAction: { [weak self] in
                guard let self else { return }
                
                self.dialog.dismiss()

                self.goToDiaryWritingView(
                    topicData: topicData,
                    selectedDate: selectedDate,
                    shouldLoadDraft: true,
                    isRecoveryWriting: isRecoveryWriting
                )
            }
        )

        dialog.showAnimation()
    }

    // MARK: - Topic 조회 로직 분리

    private func fetchRecoveredTopicIfAvailable(for date: Date) {
        currentDateRequestCancellable = viewModel?.fetchTopic(for: date)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure = completion {
                    self?.homeView.selectedInfo.updateView(
                        for: date,
                        diaryId: nil,
                        isPublished: nil,
                        remainingTime: 0,
                        topicData: nil,
                        diaryData: nil,
                        imageURL: nil
                    )
                }
            }, receiveValue: { [weak self] topic in
                guard let self else { return }
                guard let topic else {
                    self.homeView.selectedInfo.updateView(
                        for: date,
                        diaryId: nil,
                        isPublished: nil,
                        remainingTime: 0,
                        topicData: nil,
                        diaryData: nil,
                        imageURL: nil
                    )
                    return
                }

                let isRecovered = self.isRecoveredDate(date)
                let topicData = isRecovered ? (topic.topicKor, topic.topicEn) : nil
                self.homeView.selectedInfo.updateView(
                    for: date,
                    diaryId: nil,
                    isPublished: nil,
                    remainingTime: 0,
                    topicData: topicData,
                    diaryData: nil,
                    imageURL: nil,
                    isRecovered: isRecovered
                )
            })

        currentDateRequestCancellable?.store(in: &viewModel!.cancellables)
    }
    
    private func fetchTopicIfNeeded(for date: Date, today: Date, yesterday: Date) {
        let calendar = Calendar.current
        let selectedDay = calendar.startOfDay(for: date)
        if isRecoveredDate(date) {
            fetchRecoveredTopicIfAvailable(for: date)
            return
        }

        guard calendar.isDate(selectedDay, inSameDayAs: today)
                || calendar.isDate(selectedDay, inSameDayAs: yesterday) else {
            homeView.selectedInfo.updateView(
                for: date,
                diaryId: nil,
                isPublished: nil,
                remainingTime: 0,
                topicData: nil,
                diaryData: nil,
                imageURL: nil
            )
            return
        }
        
        currentDateRequestCancellable = viewModel?.fetchTopic(for: date)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure = completion {
                    self?.homeView.selectedInfo.updateView(
                        for: date,
                        diaryId: nil,
                        isPublished: nil,
                        remainingTime: 0,
                        topicData: nil,
                        diaryData: nil,
                        imageURL: nil
                    )
                }
            }, receiveValue: { [weak self] topic in
                guard let self else { return }
                
                let remaining = max(0, topic?.remainingTime ?? 0)
                let topicData = remaining > 0 ? topic.map { ($0.topicKor, $0.topicEn) } : nil
                
                self.homeView.selectedInfo.updateView(
                    for: date,
                    diaryId: nil,
                    isPublished: nil,
                    remainingTime: remaining,
                    topicData: topicData,
                    diaryData: nil,
                    imageURL: nil
                )
            })
        
        currentDateRequestCancellable?.store(in: &viewModel!.cancellables)
    }
    
    private func showOverlay() {
        let overlay = UIControl()
        overlay.backgroundColor = .clear
        overlay.addTarget(self, action: #selector(dismissMenu), for: .touchUpInside)
        
        view.addSubview(overlay)
        overlay.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        overlayView = overlay

        if homeView.selectedInfo.menu.superview != nil {
            homeView.selectedInfo.menu.removeFromSuperview()
        }
        
        view.addSubview(homeView.selectedInfo.menu)

        homeView.selectedInfo.menu.snp.remakeConstraints {
            $0.top.equalTo(homeView.selectedInfo.moreImageView.snp.bottom).offset(4)
            $0.trailing.equalTo(homeView.selectedInfo.moreImageView.snp.trailing)
            $0.height.equalTo(96)
            $0.width.equalTo(182)
        }

        homeView.selectedInfo.menu.isHidden = false
        view.bringSubviewToFront(homeView.selectedInfo.menu)
    }
    
    private func showDialog(for action: MenuAction, diaryId: Int) {
        guard let window = view.window else { return }

        window.addSubview(dialog)
        dialog.snp.remakeConstraints {
            $0.edges.equalToSuperview()
        }
        
        switch action {
        case .publish:
            dialog.configure(
                style: .normal,
                title: "영어 일기를 게시하시겠어요?",
                content: "공유된 일기는 모든 유저에게 게시되며,\n피드에서 확인하실 수 있어요.",
                leftButtonTitle: "아니요",
                rightButtonTitle: "게시하기",
                leftAction: { [weak dialog] in
                    dialog?.dismiss()
                },
                rightAction: { [weak self] in
                    guard let self else { return }
                    
                    self.viewModel?.publishDiary(diaryId: diaryId)
                        .receive(on: RunLoop.main)
                        .sink(receiveCompletion: { [weak self] completion in
                            if case let .failure(error) = completion {
                                self?.dialog.dismiss()
                                self?.errorPresenter.show(error, form: .modal, page: .home)
                            }
                        }, receiveValue: { [weak self] _ in
                            guard let self else { return }
                            
                            self.homeView.selectedInfo.updateDiaryState(isPublished: true)
                            self.homeView.selectedInfo.updateMenuState(isPublished: true)
                            self.dialog.dismiss()
                            
                            let toast = ToastMessage()
                            self.view.addSubview(toast)
                            toast.configure(
                                type: .withButton,
                                message: "일기가 게시되었어요!",
                                actionTitle: "보러가기"
                            )
                            
                            toast.action = { [weak self] in
                                guard let self else { return }
                                customTabBarController?.selectedIndex = 2
                            }
                        })
                        .store(in: &self.viewModel!.cancellables)
                }
            )
            
        case .unpublish:
            dialog.configure(
                style: .normal,
                title: "영어 일기를 비공개 하시겠어요?",
                content: "비공개로 전환 시, 해당 일기의\n피드 활동 내역은 모두 사라져요.",
                leftButtonTitle: "아니요",
                rightButtonTitle: "비공개하기",
                leftAction: { [weak dialog] in
                    dialog?.dismiss()
                },
                rightAction: { [weak self] in
                    guard let self else { return }
                    
                    self.viewModel?.unpublishDiary(diaryId: diaryId)
                        .receive(on: RunLoop.main)
                        .sink(receiveCompletion: { [weak self] completion in
                            if case let .failure(error) = completion {
                                self?.dialog.dismiss()
                                self?.errorPresenter.show(error, form: .modal, page: .home)
                            }
                        }, receiveValue: { [weak self] _ in
                            guard let self else { return }
                            
                            self.homeView.selectedInfo.updateDiaryState(isPublished: false)
                            self.homeView.selectedInfo.updateMenuState(isPublished: false)
                            self.dialog.dismiss()
                            
                            let toast = ToastMessage()
                            self.view.addSubview(toast)
                            toast.configure(type: .basic, message: "일기가 비공개 되었어요.")
                        })
                        .store(in: &self.viewModel!.cancellables)
                }
            )
            
        case .delete:
            dialog.configure(
                style: .normal,
                title: "영어 일기를 삭제하시겠어요?",
                content: "삭제한 일기를 다시 작성하기 위해서는\n기록 살리기권이 필요해요.",
                leftButtonTitle: "삭제하기",
                rightButtonTitle: "아니요",
                leftAction: { [weak self] in
                    guard let self else { return }
                    
                    AmplitudeManager.shared.send(.clickHomeDeleteBtn)
                    self.viewModel?.deleteDiary(diaryId: diaryId)
                        .receive(on: RunLoop.main)
                        .sink(receiveCompletion: { [weak self] completion in
                            if case let .failure(error) = completion {
                                self?.dialog.dismiss()
                                self?.errorPresenter.show(error, form: .modal, page: .home)
                            }
                        }, receiveValue: { [weak self] _ in
                            guard let self else { return }
                            
                            self.refreshUserInfo(shouldShowRecoveryModal: false)
                            
                            let selectedDate = self.homeView.calendarView.selectedDate ?? Date()
                            let calendar = Calendar.current
                            let year = calendar.component(.year, from: selectedDate)
                            let month = calendar.component(.month, from: selectedDate)
                            
                            self.input.monthChange.send((year, month))
                            
                            self.homeView.selectedInfo.updateView(
                                for: selectedDate,
                                diaryId: nil,
                                isPublished: nil,
                                remainingTime: 0,
                                topicData: nil,
                                diaryData: nil,
                                imageURL: nil
                            )
                            
                            let toast = ToastMessage()
                            self.view.addSubview(toast)
                            toast.configure(type: .basic, message: "삭제가 완료되었어요.")
                            
                            self.dialog.dismiss()
                        })
                        .store(in: &self.viewModel!.cancellables)
                },
                rightAction: { [weak dialog] in
                    dialog?.dismiss()
                }
            )
        }
        
        dialog.showAnimation()
    }
    
    @objc private func dismissMenu() {
        homeView.selectedInfo.menu.isHidden = true
        overlayView?.removeFromSuperview()
        overlayView = nil
    }
    
    @objc private func alarmButtonTapped() {
        let notificationVC = diContainer.makeNotificationViewController()
        notificationVC.hidesBottomBarWhenPushed = true
        
        navigationController?.pushViewController(notificationVC, animated: true)
    }
    
    @objc private func selectedInfoTapped() {
        guard let selectedDate = homeView.calendarView.selectedDate else { return }
        
        if !homeView.selectedInfo.menu.isHidden { return }
        
        let isDiaryDate = homeView.calendarView.filledDates.contains {
            Calendar.current.isDate($0, inSameDayAs: selectedDate)
        }
        
        guard isDiaryDate else { return }
        
        viewModel?.fetchDiary(for: selectedDate)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { _ in }, receiveValue: { [weak self] diary in
                guard let self, let diary else { return }
                self.openDiaryDetail(diaryId: diary.diaryId, isAdWatched: diary.isAdWatched)
            })
            .store(in: &viewModel!.cancellables)
    }
    
    @objc private func profileImageTapped() {
        AmplitudeManager.shared.send(.clickHomeProfile)
        goToMyFeedProefileView()
    }
    
    // MARK: - Navigation
    
    private func goToDiaryWritingView(
        topicData: (String, String)? = nil,
        selectedDate: Date? = nil,
        shouldLoadDraft: Bool = false,
        isRecoveryWriting: Bool = false
    ) {
        if isRecoveryWriting {
            isRecoveryWritingFlowActive = true
        }
        
        let diaryWritingVC = diContainer.makeDiaryWritingViewController(
            topicData: topicData,
            selectedDate: selectedDate ?? Date(),
            shouldLoadDraft: shouldLoadDraft,
            isRecoveryWriting: isRecoveryWriting
        )
        
        diaryWritingVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(diaryWritingVC, animated: true)

        guard recoveryTransitionOverlay != nil else { return }
        guard let transitionCoordinator = navigationController?.transitionCoordinator else {
            hideRecoveryTransitionOverlay()
            return
        }
        transitionCoordinator.animate(alongsideTransition: nil) { [weak self] _ in
            self?.hideRecoveryTransitionOverlay()
        }
    }
    
    private func goToDiaryDetailView(diaryId: Int, animated: Bool = true) {
        AmplitudeManager.shared.send(
            .clickHomeDiaryView(
                entryId: String(diaryId),
                entrySource: .home,
                openTime: Date().timeIntervalSince1970
            )
        )
        
        let detailVC = diContainer.makeDiaryDetailViewController(diaryId: diaryId)
        detailVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(detailVC, animated: animated)
    }
    
    private func goToMyFeedProefileView() {
        let myFeedProfileVC = diContainer.makeMyFeedProfileViewController()
        myFeedProfileVC.hidesBottomBarWhenPushed = true
        
        navigationController?.pushViewController(myFeedProfileVC, animated: true)
    }

    private func checkAndRequestLocalPushPermission() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let isGranted = await localPushPermissionService.checkAndRequestPermission()
            guard !isGranted else { return }
            if await localPushPermissionService.isPermissionDenied() {
                self.viewModel?.disableDiaryReminder()
            }
        }
    }
    
    private func fetchRecoveredTopicAndWrite(for date: Date) {
        viewModel?.fetchTopic(for: date)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure = completion {
                    self?.hideRecoveryTransitionOverlay()
                }
            }, receiveValue: { [weak self] topic in
                guard let self else { return }
                guard let topic else {
                    self.hideRecoveryTransitionOverlay()
                    return
                }

                let topicData = (topic.topicKor, topic.topicEn)
                self.homeView.selectedInfo.updateView(
                    for: date,
                    diaryId: nil,
                    isPublished: nil,
                    remainingTime: 0,
                    topicData: topicData,
                    diaryData: nil,
                    imageURL: nil,
                    isRecovered: true
                )

                self.pendingDraftDate = date
                self.pendingDraftTopic = topicData
                self.pendingDraftIsRecovery = true
                self.input.checkDraft.send(date)
            })
            .store(in: &viewModel!.cancellables)
    }

    private func showRecoveryTransitionOverlay() {
        guard recoveryTransitionOverlay == nil else { return }

        let overlay = UIView()
        overlay.backgroundColor = .white

        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .gray500
        indicator.startAnimating()

        overlay.addSubview(indicator)
        view.addSubview(overlay)

        overlay.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        indicator.snp.makeConstraints {
            $0.center.equalToSuperview()
        }

        recoveryTransitionOverlay = overlay
        view.layoutIfNeeded()
    }

    private func hideRecoveryTransitionOverlay() {
        recoveryTransitionOverlay?.removeFromSuperview()
        recoveryTransitionOverlay = nil
    }

    private func resetRecoveryAdState() {
        pendingRecoveryDate = nil
        rewardedInterstitial = nil
        didEarnRecoveryReward = false
        isRecoveryWritingFlowActive = false
        hideRecoveryTransitionOverlay()
    }

    private func canPresentRecoveryAd() -> Bool {
        view.window != nil && presentedViewController == nil && UIApplication.shared.topViewController() == self
    }

    @MainActor
    private func showRecoveryAdFailureDialog() {
        AmplitudeManager.shared.send(.viewAdAction(result: .failed, page: .home))
        DialogManager.shared.show(message: "광고를 불러오지 못했어요.\n잠시 후 다시 시도해주세요.")
    }
    
    private func loadInterstitialAdAndPresent() {
        let adUnitID = Bundle.main.infoDictionary?["AD_RECOVERY_UNIT_ID"] as? String ?? ""

        RewardedInterstitialAd.load(with: adUnitID, request: Request()) { [weak self] ad, error in
            nonisolated(unsafe) let loadedAd = ad
            let errorDescription = error.map { String(describing: $0) }

            Task { @MainActor [weak self] in
                guard let self else { return }

                if let errorDescription {
                    print("🚨 보상형 전면 광고 로드 실패: \(errorDescription)")
                    self.resetRecoveryAdState()
                    self.showRecoveryAdFailureDialog()
                    return
                }

                guard let loadedAd else {
                    self.resetRecoveryAdState()
                    self.showRecoveryAdFailureDialog()
                    return
                }

                guard self.canPresentRecoveryAd() else {
                    self.resetRecoveryAdState()
                    self.showRecoveryAdFailureDialog()
                    return
                }

                self.didEarnRecoveryReward = false
                self.rewardedInterstitial = loadedAd
                self.rewardedInterstitial?.fullScreenContentDelegate = self
                self.rewardedInterstitial?.present(from: self) { [weak self] in
                    print("✅ 전면 광고 시청 완료")
                    self?.didEarnRecoveryReward = true
                    AmplitudeManager.shared.send(.viewAdAction(result: .completed, page: .home))
                    self?.showRecoveryTransitionOverlay()
                }
            }
        }
    }

    // MARK: - Recall
    
    private func updateUserInfo(
        _ userInfo: HomeUserInfoViewData,
        shouldShowRecoveryModal: Bool = true
        ) {
        UserDefaults.standard.set(
            userInfo.nickname.trimmingCharacters(in: .whitespacesAndNewlines),
            forKey: "currentUser.nickname"
        )
        recoveryTickets = userInfo.recoveryTickets
        homeView.selectedInfo.canShowRecoveryView = userInfo.recoveryTickets > 0
        homeView.profileView.updateView(
            nickname: userInfo.nickname,
            profileImageURL: userInfo.profileImageURL,
            totalDiaries: userInfo.totalDiaries,
            streak: userInfo.streak,
            recoveryTickets: userInfo.recoveryTickets,
            newAlarm: userInfo.newAlarm
        )
        if let selectedDate = homeView.calendarView.selectedDate {
            fetchAndShowDateInfo(for: selectedDate)
        }
        if shouldShowRecoveryModal {
            presentActiveHomeModalIfNeeded()
        }
    }
    
    private func refreshUserInfo(shouldShowRecoveryModal: Bool = true) {
        viewModel?.fetchUserInfo()
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorPresenter.show(error, form: .fullPage, page: .home) {
                        self?.retryHomeInitialLoad()
                    }
                }
            }, receiveValue: { [weak self] userInfo in
                self?.errorPresenter.dismiss()
                self?.updateUserInfo(userInfo, shouldShowRecoveryModal: shouldShowRecoveryModal)
            })
            .store(in: &viewModel!.cancellables)
    }

    private func retryHomeInitialLoad() {
        let date = homeView.calendarView.selectedDate ?? Date()
        let calendar = Calendar.current
        input.monthChange.send((calendar.component(.year, from: date),
                                calendar.component(.month, from: date)))

        viewModel?.fetchUserInfo()
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorPresenter.show(error, form: .fullPage, page: .home) {
                        self?.retryHomeInitialLoad()
                    }
                }
            }, receiveValue: { [weak self] userInfo in
                self?.errorPresenter.dismiss()
                self?.updateUserInfo(userInfo)
            })
            .store(in: &viewModel!.cancellables)
    }
    
    // MARK: - Diary Interstitial

    private var hasValidDiaryInterstitial: Bool {
        guard diaryInterstitial != nil,
              let loadedAt = diaryInterstitialLoadedAt else { return false }
        return Date().timeIntervalSince(loadedAt) < 3600
    }

    private func preloadDiaryInterstitialIfNeeded() {
        guard !isLoadingDiaryInterstitial, !hasValidDiaryInterstitial else { return }
        isLoadingDiaryInterstitial = true

        let unitID = Bundle.main.infoDictionary?["AD_INTERSTITIAL_UNIT_ID"] as? String ?? ""

        InterstitialAd.load(with: unitID, request: Request()) { [weak self] ad, _ in
            nonisolated(unsafe) let loadedAd = ad

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isLoadingDiaryInterstitial = false
                guard let loadedAd else { return }
                self.diaryInterstitial = loadedAd
                self.diaryInterstitialLoadedAt = Date()
            }
        }
    }

    private func openDiaryDetail(diaryId: Int, isAdWatched: Bool) {
        guard !isAdWatched,
              hasValidDiaryInterstitial,
              let ad = diaryInterstitial else {
            goToDiaryDetailView(diaryId: diaryId)
            return
        }

        diaryInterstitial = nil
        diaryInterstitialLoadedAt = nil
        pendingDiaryAd = (ad, diaryId)
        ad.fullScreenContentDelegate = self
        ad.present(from: self)
    }
}

// MARK: - FullScreenContentDelegate

extension HomeViewController: FullScreenContentDelegate {
    public func adWillDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        guard let pending = pendingDiaryAd, ad === pending.ad,
              let diaryId = pending.diaryId else { return }

        pendingDiaryAd = (pending.ad, nil)
        AmplitudeManager.shared.send(.viewAdAction(result: .completed, page: .home))
        viewModel?.patchDiaryAdWatch(diaryId: diaryId)
        goToDiaryDetailView(diaryId: diaryId, animated: false)
    }
    
    public func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        if let pending = pendingDiaryAd, ad === pending.ad {
            pendingDiaryAd = nil
            return
        }

        guard let recoveryDate = pendingRecoveryDate else {
            resetRecoveryAdState()
            return
        }

        pendingRecoveryDate = nil
        rewardedInterstitial = nil

        guard didEarnRecoveryReward else {
            AmplitudeManager.shared.send(.viewAdAction(result: .dismissed, page: .home))
            resetRecoveryAdState()
            return
        }
        didEarnRecoveryReward = false

        viewModel?.postHomeAdWatch(for: recoveryDate)
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { completion in
                if case let .failure(error) = completion {
                    print("🚨 전면 광고 호출 실패: \(error)")
                    self.hideRecoveryTransitionOverlay()
                }
            }, receiveValue: { [weak self] in
                self?.saveRecoveredDate(recoveryDate)
                self?.fetchRecoveredTopicAndWrite(for: recoveryDate)
            })
            .store(in: &viewModel!.cancellables)
    }

    public func ad(
        _ ad: FullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {
        if let pending = pendingDiaryAd, ad === pending.ad {
            pendingDiaryAd = nil
            print("🚨 일기 전면 광고 표시 실패: \(error)")
            AmplitudeManager.shared.send(.viewAdAction(result: .failed, page: .home))
            if let diaryId = pending.diaryId {
                goToDiaryDetailView(diaryId: diaryId)
            }
            return
        }
        
        print("🚨 전면 광고 표시 실패: \(error)")
        resetRecoveryAdState()
        showRecoveryAdFailureDialog()
    }
}
