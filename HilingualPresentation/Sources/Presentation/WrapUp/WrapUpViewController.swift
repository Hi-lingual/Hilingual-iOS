//
//  WrapUpViewController.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//

import UIKit
import Combine
import SafariServices
import SnapKit
import HilingualCore

public final class WrapUpViewController: UIViewController, UIGestureRecognizerDelegate {

    // MARK: - Properties

    private let viewModel: WrapUpViewModel
    private var cancellables = Set<AnyCancellable>()

    public var onWriteDiary: (() -> Void)?
    
    private enum Page {
        case intro
        case two
        case three
        case four
        case five
        case six
        case seven

        var analyticsPage: AnalyticsEvent.YearendPage {
            switch self {
            case .intro: return .p0
            case .two: return .p1
            case .three: return .p2
            case .four: return .p3
            case .five: return .p4
            case .six: return .p5
            case .seven: return .p6
            }
        }
    }

    private static let surveyURL = URL(string: "https://forms.gle/wxovvJJxKpojVuM89")

    private var currentPage: Page = .intro
    private var lastTrackedPage: Page?

    private var levelCardView: WrapUpPageTwoView?
    private var pageThreeView: WrapUpPageThreeView?
    private let backgroundGradientLayer = CAGradientLayer()
    private var pageFourView: WrapUpPageFourView?
    private var pageFiveView: WrapUpPageFiveView?
    private var pageSixView: WrapUpPageSixView?
    private var pageSevenView: WrapUpPageSevenView?
    private var diaryDetailView: WrapUpDiaryDetailView?
    private var isDiaryDetailVisible = false

    private var isSelectingDiaryCard: Bool {
        currentPage == .five && pageFiveView?.isSelecting == true
    }

    private var isPageSixSealed: Bool {
        viewModel.isTimeCapsuleSealed
    }

    private var isPageSixLocked: Bool {
        currentPage == .six && pageSixView?.isNavigationLocked == true
    }

    private var isPageSevenLocked: Bool {
        currentPage == .seven && pageSevenView?.isNavigationLocked == true
    }

    private var isNavigationBlocked: Bool {
        isDiaryDetailVisible || isSelectingDiaryCard || isPageSixLocked || isPageSevenLocked
    }

    // MARK: - UI Components

    private var introView: WrapUpView? = WrapUpView()
    private let chapterProgressView = WrapUpChapterProgressView(currentChapter: 1)
    private let snowView = WrapUpSnowView()
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .imgLogoIos)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(
            UIImage(resource: .icClose44WIos),
            for: .normal
        )
        return button
    }()

    private let saveButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(
            UIImage(resource: .icDownloadDiary58Ios),
            for: .normal
        )
        button.layer.cornerRadius = 8
        button.clipsToBounds = true
        return button
    }()
    
    private let shareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("공유하기", for: .normal)
        button.setTitleColor(.hilingualBlack, for: .normal)
        button.titleLabel?.font = .pretendard(.body_m_16)
        button.backgroundColor = .white
        button.layer.cornerRadius = 8
        return button
    }()

    private let bottomButtonStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .fill
        return stackView
    }()

    // MARK: - Life Cycle

    public init(viewModel: WrapUpViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
        setLayout()
        setDelegate()
        bind(viewModel: viewModel)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackCurrentPage()
    }

    // MARK: - Analytics

    private func trackCurrentPage() {
        guard viewIfLoaded?.window != nil, lastTrackedPage != currentPage else { return }
        AmplitudeManager.shared.send(
            .viewYearend(page: currentPage.analyticsPage, flow: viewModel.analyticsFlow)
        )
        lastTrackedPage = currentPage
    }

    // MARK: - Setup Methods

    private func setUI() {
        view.backgroundColor = .nightBase

        if let introView {
            view.addSubviews(introView)

            introView.onStart = { [weak self] in
                self?.viewModel.startChapter()
            }

            introView.onClose = { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        }

        closeButton.addTarget(
            self,
            action: #selector(closeDidTap),
            for: .touchUpInside
        )

        saveButton.addTarget(
            self,
            action: #selector(saveDidTap),
            for: .touchUpInside
        )

        shareButton.addTarget(
            self,
            action: #selector(shareDidTap),
            for: .touchUpInside
        )

        bottomButtonStackView.addArrangedSubviews(
            saveButton,
            shareButton
        )
        
        backgroundGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)

        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
    }

    private func setLayout() {
        introView?.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    private func setDelegate() {
        let leftSwipe = UISwipeGestureRecognizer(
            target: self,
            action: #selector(handleSwipe(_:))
        )
        leftSwipe.direction = .left

        let rightSwipe = UISwipeGestureRecognizer(
            target: self,
            action: #selector(handleSwipe(_:))
        )
        rightSwipe.direction = .right

        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(handleScreenTap(_:))
        )
        tap.delegate = self
        tap.cancelsTouchesInView = false

        view.addGestureRecognizer(leftSwipe)
        view.addGestureRecognizer(rightSwipe)
        view.addGestureRecognizer(tap)
    }
    
    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }

    // MARK: - Page Navigation

    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        switch gesture.direction {
        case .left:
            moveToNextPage()

        case .right:
            moveToPreviousPage()

        default:
            break
        }
    }

    @objc private func handleScreenTap(_ gesture: UITapGestureRecognizer) {
        if isSelectingDiaryCard {
            pageFiveView?.closeSelection()
            return
        }

        if currentPage == .six, isPageSixSealed, !isNavigationBlocked {
            showPage(.seven)
            return
        }

        let location = gesture.location(in: view)

        if location.x >= view.bounds.midX {
            moveToNextPage()
        } else {
            moveToPreviousPage()
        }
    }
    
    private func moveToNextPage() {
        guard !isNavigationBlocked else { return }

        switch currentPage {
        case .intro:
            return

        case .two:
            showPage(viewModel.hasDiaries ? .three : .six)

        case .three:
            showPage(viewModel.hasDiaryPages ? .four : .six)

        case .four:
            showPage(.five)

        case .five:
            showPage(.six)

        case .six:
            guard isPageSixSealed else { return }
            showPage(.seven)

        case .seven:
            return
        }
    }

    private func moveToPreviousPage() {
        guard !isNavigationBlocked else { return }

        switch currentPage {
        case .intro:
            break

        case .two:
            break

        case .three:
            showPage(.two)

        case .four:
            showPage(.three)

        case .five:
            showPage(.four)

        case .six:
            if viewModel.hasDiaryPages {
                showPage(.five)
            } else {
                showPage(viewModel.hasDiaries ? .three : .two)
            }

        case .seven:
            showPage(.six)
        }
    }

    public func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        var touchedView = touch.view

        while let currentView = touchedView {
            if currentView is UIControl {
                return false
            }
            touchedView = currentView.superview
        }

        return true
    }

    private func bind(viewModel: WrapUpViewModel) {
        viewModel.$currentChapter
            .receive(on: RunLoop.main)
            .sink { [weak self] chapter in
                switch chapter {
                case .intro:
                    break
                case .level:
                    self?.showPage(.two)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Chapter
    
    private func configurePageFourBackground(
        writingType: WrapUpPageFourView.Content.WritingType
    ) {
        backgroundGradientLayer.locations = nil
        backgroundGradientLayer.colors = writingType.gradientColors.map {
            $0.cgColor
        }
    }

    private func configurePageSevenBackground() {
        backgroundGradientLayer.locations = [0, 0.34, 0.72, 1]
        backgroundGradientLayer.colors = [
            UIColor(red: 6.0 / 255.0, green: 10.0 / 255.0, blue: 38.0 / 255.0, alpha: 1),
            UIColor(red: 11.0 / 255.0, green: 19.0 / 255.0, blue: 64.0 / 255.0, alpha: 1),
            UIColor(red: 20.0 / 255.0, green: 33.0 / 255.0, blue: 122.0 / 255.0, alpha: 1),
            UIColor(red: 28.0 / 255.0, green: 47.0 / 255.0, blue: 146.0 / 255.0, alpha: 1)
        ].map { $0.cgColor }
    }
   
    private func showPage(_ page: Page) {
        hideDiaryDetail(animated: false)
        pageFiveView?.resetSelectionForPageTransition()

        currentPage = page
        backgroundGradientLayer.isHidden = page != .four && page != .seven

        switch page {
        case .intro:
            introView?.isHidden = false

            levelCardView?.isHidden = true
            pageThreeView?.isHidden = true
            pageFourView?.isHidden = true
            pageFiveView?.isHidden = true
            pageSixView?.isHidden = true
            pageSevenView?.isHidden = true

            chapterProgressView.isHidden = true
            logoImageView.isHidden = true
            closeButton.isHidden = true
            bottomButtonStackView.isHidden = true
            snowView.isHidden = true

        case .two, .three, .four, .five, .six, .seven:
            introView?.removeFromSuperview()
            introView = nil
            
            switch page {
            case .two:
                chapterProgressView.updateChapter(1)
                
            case .three:
                chapterProgressView.updateChapter(2)
                
            case .four:
                chapterProgressView.updateChapter(3)

            case .five:
                chapterProgressView.updateChapter(4)

            case .six:
                chapterProgressView.updateChapter(5)

            case .seven:
                chapterProgressView.updateChapter(6)
                
            case .intro:
                break
            }
            
            if chapterProgressView.superview == nil {
                view.addSubviews(
                    chapterProgressView,
                    logoImageView,
                    closeButton,
                    bottomButtonStackView
                )

                chapterProgressView.snp.makeConstraints {
                    $0.top.equalTo(view.safeAreaLayoutGuide).offset(12)
                    $0.leading.trailing.equalToSuperview().inset(16)
                    $0.height.equalTo(4)
                }

                logoImageView.snp.makeConstraints {
                    $0.top.equalTo(chapterProgressView.snp.bottom).offset(20)
                    $0.leading.equalToSuperview().inset(16)
                    $0.size.equalTo(CGSize(width: 100, height: 25))
                }

                closeButton.snp.makeConstraints {
                    $0.centerY.equalTo(logoImageView)
                    $0.trailing.equalToSuperview().inset(16)
                    $0.size.equalTo(44)
                }

                bottomButtonStackView.snp.makeConstraints {
                    $0.leading.trailing.equalToSuperview().inset(16)
                    $0.bottom.equalToSuperview().inset(50)
                    $0.height.equalTo(58)
                }

                saveButton.snp.makeConstraints {
                    $0.width.equalTo(56)
                }
            }
            
            chapterProgressView.isHidden = false
            logoImageView.isHidden = false
            closeButton.isHidden = false
            bottomButtonStackView.isHidden = false
            
            if snowView.superview == nil {
                view.addSubview(snowView)

                snowView.snp.makeConstraints {
                    $0.edges.equalToSuperview()
                }
            }

            snowView.isHidden = false

            switch page {
            case .intro:
                break
                
            case .two:
                pageThreeView?.isHidden = true
                pageFourView?.isHidden = true
                pageFiveView?.isHidden = true
                pageSixView?.isHidden = true
                pageSevenView?.isHidden = true

                let isFirstDisplay = levelCardView == nil

                if levelCardView == nil {
                    let cardView = WrapUpPageTwoView(
                        content: viewModel.levelContent,
                        cardTopInset: 0
                    )

                    levelCardView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalTo(bottomButtonStackView.snp.top).offset(-20)
                        $0.leading.trailing.equalToSuperview()
                    }

                    if isFirstDisplay {
                        cardView.play()
                    }
                }

                levelCardView?.isHidden = false

            case .three:
                levelCardView?.isHidden = true
                pageFourView?.isHidden = true
                pageFiveView?.isHidden = true
                pageSixView?.isHidden = true
                pageSevenView?.isHidden = true

                if pageThreeView == nil {
                    let cardView = WrapUpPageThreeView(
                        content: viewModel.pageThreeContent
                    )

                    pageThreeView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalTo(bottomButtonStackView.snp.top).offset(-20)
                        $0.leading.trailing.equalToSuperview()
                    }
                }

                pageThreeView?.isHidden = false

            case .four:
                levelCardView?.isHidden = true
                pageThreeView?.isHidden = true
                pageFiveView?.isHidden = true
                pageSixView?.isHidden = true
                pageSevenView?.isHidden = true

                guard let content = viewModel.pageFourContent else { return }

                configurePageFourBackground(
                    writingType: content.writingType
                )

                if pageFourView == nil {
                    let cardView = WrapUpPageFourView(content: content)
                    cardView.onLatestDiaryTap = { [weak self] in
                        self?.showDiaryDetail()
                    }

                    pageFourView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalTo(bottomButtonStackView.snp.top)
                        $0.leading.trailing.equalToSuperview()
                    }
                }

                pageFourView?.isHidden = false
                pageFourView?.playIntroAnimation()

            case .five:
                levelCardView?.isHidden = true
                pageThreeView?.isHidden = true
                pageFourView?.isHidden = true
                pageSixView?.isHidden = true
                pageSevenView?.isHidden = true

                if pageFiveView == nil {
                    guard let content = viewModel.pageFiveContent else { return }
                    let cardView = WrapUpPageFiveView(
                        content: content
                    )
                    cardView.onSelectionStateChanged = { [weak self] isSelected in
                        self?.bottomButtonStackView.isHidden = isSelected
                    }

                    pageFiveView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalTo(bottomButtonStackView.snp.top)
                        $0.leading.trailing.equalToSuperview()
                    }
                }

                pageFiveView?.isHidden = false

            case .six:
                levelCardView?.isHidden = true
                pageThreeView?.isHidden = true
                pageFourView?.isHidden = true
                pageFiveView?.isHidden = true
                pageSevenView?.isHidden = true

                bottomButtonStackView.isHidden = true

                if pageSixView == nil {
                    let cardView = WrapUpPageSixView(
                        content: viewModel.pageSixContent
                    )
                    cardView.onSealRequested = { [weak self] message, completion in
                        guard let self else { return }

                        Task { @MainActor in
                            completion(await self.viewModel.sealTimeCapsule(message))
                        }
                    }

                    pageSixView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalToSuperview()
                        $0.leading.trailing.equalToSuperview()
                    }
                }

                pageSixView?.isHidden = false

            case .seven:
                levelCardView?.isHidden = true
                pageThreeView?.isHidden = true
                pageFourView?.isHidden = true
                pageFiveView?.isHidden = true
                pageSixView?.isHidden = true

                bottomButtonStackView.isHidden = true
                configurePageSevenBackground()

                if pageSevenView == nil {
                    let cardView = WrapUpPageSevenView(
                        content: viewModel.pageSevenContent
                    )
                    cardView.onPrimaryTap = { [weak self] in
                        self?.handlePageSevenPrimaryTap()
                    }
                    cardView.onCloseTap = { [weak self] in
                        self?.navigationController?.popViewController(animated: true)
                    }

                    pageSevenView = cardView
                    view.addSubview(cardView)

                    cardView.snp.makeConstraints {
                        $0.top.equalTo(logoImageView.snp.bottom).offset(20)
                        $0.bottom.equalToSuperview()
                        $0.leading.trailing.equalToSuperview()
                    }

                    cardView.play()
                }

                pageSevenView?.isHidden = false
            }

            view.bringSubviewToFront(chapterProgressView)
            view.bringSubviewToFront(logoImageView)
            view.bringSubviewToFront(closeButton)
            view.bringSubviewToFront(bottomButtonStackView)
        }

        trackCurrentPage()
    }

    // MARK: - Diary Detail

    private func showDiaryDetail() {
        guard currentPage == .four, !isDiaryDetailVisible else { return }
        isDiaryDetailVisible = true

        guard let content = viewModel.latestDiaryContent else {
            isDiaryDetailVisible = false
            return
        }
        let detailView = WrapUpDiaryDetailView(content: content)
        detailView.onClose = { [weak self] in
            self?.hideDiaryDetail()
        }

        diaryDetailView = detailView
        view.addSubview(detailView)

        detailView.snp.makeConstraints {
            $0.top.equalTo(logoImageView.snp.bottom).offset(20)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(526)
        }

        detailView.alpha = 0
        bottomButtonStackView.isHidden = true

        UIView.animate(withDuration: 0.2) {
            detailView.alpha = 1
            self.pageFourView?.alpha = 0
        }
    }

    private func hideDiaryDetail(animated: Bool = true) {
        guard isDiaryDetailVisible else { return }
        isDiaryDetailVisible = false

        let detailView = diaryDetailView
        diaryDetailView = nil
        bottomButtonStackView.isHidden = false

        let changes = {
            detailView?.alpha = 0
            self.pageFourView?.alpha = 1
        }

        guard animated else {
            changes()
            detailView?.removeFromSuperview()
            return
        }

        UIView.animate(withDuration: 0.2, animations: changes) { _ in
            detailView?.removeFromSuperview()
        }
    }

    // MARK: - Page Seven

    private func handlePageSevenPrimaryTap() {
        guard viewModel.pageSevenContent.hasDiaries else {
            onWriteDiary?()
            return
        }

        guard let url = Self.surveyURL else { return }

        let safariViewController = SFSafariViewController(url: url)
        present(safariViewController, animated: true)
    }
    
    // MARK: - Actions

    @objc private func closeDidTap() {
        if currentPage == .six, pageSixView?.handleExitRequest() == true {
            return
        }

        navigationController?.popViewController(animated: true)
    }
    
    @MainActor
    private func makeCurrentShareImage() -> UIImage? {
        switch currentPage {
        case .intro, .two:
            return WrapUpPageTwoView.makeShareImage(
                content: viewModel.levelContent
            )

        case .three:
            return WrapUpPageThreeView.makeShareImage(
                content: viewModel.pageThreeContent
            )
            
        case .four:
            guard let content = viewModel.pageFourContent else { return nil }
            return WrapUpPageFourView.makeShareImage(content: content)

        case .five:
            guard let content = viewModel.pageFiveContent else { return nil }
            return WrapUpPageFiveView.makeShareImage(content: content)

        case .six, .seven:
            return nil
        }
    }

    @objc private func saveDidTap() {
        AmplitudeManager.shared.send(
            .clickYearendSave(page: currentPage.analyticsPage, flow: viewModel.analyticsFlow)
        )
        guard let image = makeCurrentShareImage() else { return }

        Task { @MainActor in
            do {
                try await WrapUpImageExporter.saveToPhotos(image)
                showSaveToast()
            } catch {
                return
            }
        }
    }

    @objc private func shareDidTap() {
        AmplitudeManager.shared.send(
            .clickYearendShare(page: currentPage.analyticsPage, flow: viewModel.analyticsFlow)
        )
        guard let image = makeCurrentShareImage() else { return }

        WrapUpImageExporter.share(
            image,
            from: self,
            sourceView: shareButton,
            onSavedToPhotos: { [weak self] in
                self?.showSaveToast()
            }
        )
    }
    
    private func showSaveToast() {
        let toast = ToastMessage()
        toast.configure(
            type: .basic,
            message: "연말결산이 이미지로 저장되었어요."
        )
        view.addSubview(toast)

        toast.snp.makeConstraints {
            $0.bottom.equalTo(bottomButtonStackView.snp.top).offset(-8)
        }
    }
}
