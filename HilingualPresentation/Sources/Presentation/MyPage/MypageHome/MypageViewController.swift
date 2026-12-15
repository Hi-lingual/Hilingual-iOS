//
//  MypageViewController.swift
//  Hilingual
//
//  Created by 성현주 on 7/2/25.
//

import Combine
import Foundation
import SafariServices
import GoogleMobileAds
import HilingualCore

public final class MypageViewController: BaseUIViewController<MypageViewModel> {
    
    // MARK: - Properties
    
    private let mypageView = MypageView()
    private let logoutTappedSubject = PassthroughSubject<Void, Never>()
    private let wordBookTabIndex = 1
    private var hasReceivedBannerOnce = false
    private var didLoadBannerAd = false
    private var bannerRetryCount = 0
    private let maxBannerRetryCount = 3
    private var bannerRetryToken: Int = 0
    
    // MARK: - Life Cycle
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        viewModel?.fetchUserProfile()
    }
    
    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        guard !didLoadBannerAd else { return }
        
        let width = floor(view.bounds.width)
        guard width > 0 else { return }
        
        didLoadBannerAd = true
        loadBannerAd(width: width)
    }
    
    // MARK: - Custom Method
    
    public override func setUI() {
        super.setUI()
        
        view.addSubview(mypageView)
                
        if let value = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            mypageView.versionValueLabel.text = "\(value)"
        }

        mypageView.membershipBannerView.configure(monthlyPrice: "4,900원")

        #if DEBUG
        mypageView.updateActivity(diaryCount: 192, learningDays: 281, savedWordCount: 142, feedCount: 12)
        #endif
    }
    
    public override func setLayout() {
        mypageView.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
    
    public override func addTarget() {
        mypageView.logoutButton.addTarget(self, action: #selector(presentLogoutDialog), for: .touchUpInside)
        mypageView.editButton.addTarget(self, action: #selector(editButtonTapped), for: .touchUpInside)
        mypageView.membershipBannerView.addTarget(self, action: #selector(membershipBannerTapped), for: .touchUpInside)
        mypageView.savedWordCardView.addTarget(self, action: #selector(savedWordCardTapped), for: .touchUpInside)
        mypageView.myFeedCardView.addTarget(self, action: #selector(myFeedCardTapped), for: .touchUpInside)

        mypageView.onEditProfileTap = { [weak self] in
            self?.editButtonTapped()
        }
        
        mypageView.onMenuTap = { [weak self] menu in
            guard let self else { return }
            switch menu {
            case .notification:
                let vc = self.diContainer.makeNotificationSettingViewController()
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
                
            case .blockedUsers:
                let vc = self.diContainer.makeBlockUserViewController()
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
                
            case .support:
                guard let url = URL(string: "https://pf.kakao.com/_kNTvn/chat") else { return }
                let safariVC = SFSafariViewController(url: url)
                self.present(safariVC, animated: true)
                
            case .policy:
                guard let url = URL(string: "https://hilingual.notion.site/230829677ebf8104b52ce74c65c27607") else { return }
                let safariVC = SFSafariViewController(url: url)
                self.present(safariVC, animated: true)

            #if DEBUG
            case .debug:
                let vc = DebugViewController()
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            #endif
            }
        }
    }
    
    public override func bind(viewModel: MypageViewModel) {
        let input = MypageViewModel.Input(
            logoutTapped: logoutTappedSubject.eraseToAnyPublisher()
        )
        
        let output = viewModel.transform(input: input)
        
        output.logoutCompleted
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                guard let self else { return }
                FCMTokenSyncService.shared.sessionDidEnd()
                let onboardingVC = self.diContainer.makeSplashViewController()
                changeRootVC(onboardingVC, animated: true)
            }
            .store(in: &cancellables)
        
        output.logoutError
            .receive(on: RunLoop.main)
            .sink { [weak self] error in
                self?.errorPresenter.show(error, form: .modal, page: .myPage)
            }
            .store(in: &cancellables)

        output.userProfile
            .compactMap { $0 }
            .receive(on: RunLoop.main)
            .sink { [weak self] profile in
                self?.errorPresenter.dismiss()
                self?.mypageView.configure(
                    nickname: profile.nickname,
                    profileImageURL: profile.profileImg
                )
            }
            .store(in: &cancellables)

        output.loadError
            .receive(on: RunLoop.main)
            .sink { [weak self] error in
                self?.errorPresenter.show(error, form: .fullPage, page: .myPage) {
                    self?.viewModel?.fetchUserProfile()
                }
            }
            .store(in: &cancellables)

        output.membershipStatus
            .receive(on: RunLoop.main)
            .sink { [weak self] status in
                self?.mypageView.updateMembershipStatus(status)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Private Methods

    @objc
    private func presentLogoutDialog() {
        guard let window = UIApplication.shared.windows.first else { return }
        
        let dialog = Dialog()
        
        dialog.configure(
            style: .normal,
            title: "하이링구얼에서 로그아웃 하시겠어요?",
            leftButtonTitle: "아니요",
            rightButtonTitle: "로그아웃하기",
            leftAction: {
                dialog.dismiss()
            },
            rightAction: { [weak self] in
                dialog.dismiss()
                self?.logoutTappedSubject.send(())
            }
        )
        
        window.addSubview(dialog)
        dialog.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        dialog.showAnimation()
    }
    
    @objc
    private func editButtonTapped() {
        let editProfileVC = self.diContainer.makeEditProfileViewController()
        editProfileVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(editProfileVC, animated: true)
    }

    @objc
    private func membershipBannerTapped() {
        AmplitudeManager.shared.send(.clickMypageMembershipUnsubscribeBanner)

        let paywallVC = self.diContainer.makePaywallViewController()
        paywallVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(paywallVC, animated: true)
    }

    @objc
    private func savedWordCardTapped() {
        customTabBarController?.selectedIndex = wordBookTabIndex
    }
    
    @objc
    private func myFeedCardTapped() {
        let myFeedProfileVC = self.diContainer.makeMyFeedProfileViewController()
        myFeedProfileVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(myFeedProfileVC, animated: true)
    }
    
    private func loadBannerAd(width: CGFloat) {
        let adSize = adSizeFor(
            cgSize: CGSize(width: width, height: 70)
        )

        mypageView.bannerView.delegate = self
        mypageView.bannerView.adSize = adSize
        mypageView.bannerView.rootViewController = self
        mypageView.bannerView.adUnitID = Bundle.main.infoDictionary?["AD_BANNER_UNIT_ID"] as? String ?? ""

        mypageView.updateBannerHeight(70)

        mypageView.bannerView.load(Request())
    }
}

// MARK: - BannerViewDelegate

extension MypageViewController: BannerViewDelegate {
    
    public func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        bannerRetryCount = 0
        bannerRetryToken &+= 1

        mypageView.bannerPlaceholderImageView.removeFromSuperview()

        hasReceivedBannerOnce = true
        bannerView.alpha = 0

        UIView.animate(withDuration: 1) {
            bannerView.alpha = 1
        }

        mypageView.updateBannerHeight(bannerView.adSize.size.height)
    }
    
    public func bannerView(
        _ bannerView: BannerView,
        didFailToReceiveAdWithError error: Error
    ) {
        print("AdMob error:", error)

        didLoadBannerAd = false

        guard bannerRetryCount < maxBannerRetryCount else { return }

        bannerRetryCount += 1

        bannerRetryToken &+= 1
        let currentToken = bannerRetryToken

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            guard let self else { return }
            guard currentToken == self.bannerRetryToken else { return }

            let width = floor(self.view.bounds.width)
            guard width > 0 else { return }

            self.didLoadBannerAd = true
            self.loadBannerAd(width: width)
        }
    }
}
