//
//  MypageView.swift
//  HilingualPresentation
//
//  Created by 성현주 on 8/20/25.
//

import UIKit
import SnapKit
import Kingfisher
import GoogleMobileAds

final class MypageView: BaseUIView {

    // MARK: - Menu Enum

    enum MenuItem {
        case notification
        case blockedUsers
        case support
        case policy
        #if DEBUG
        case debug
        #endif
    }

    // MARK: - Public

    var onMenuTap: ((MenuItem) -> Void)?
    var onEditProfileTap: (() -> Void)?

    // MARK: - UI Components

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.attributedText = .pretendard(.head_sb_18, text: "마이페이지")
        label.textColor = .black
        return label
    }()

    private let cardStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        return stackView
    }()

    private let profileCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        return view
    }()

    let membershipBannerView = MembershipBannerView()
    let membershipStatusCardView = MembershipStatusCardView()

    private let activityTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "나의 활동"
        label.font = .pretendard(.head_sb_16)
        label.textColor = .black
        return label
    }()

    private let diaryCountCardView = MypageActivityCardView(title: "작성한 일기", unit: "개", showsChevron: false)
    private let learningDaysCardView = MypageActivityCardView(title: "누적 학습일", unit: "일", showsChevron: false)
    let savedWordCardView = MypageActivityCardView(title: "저장한 단어", unit: "개", showsChevron: true)
    let myFeedCardView = MypageActivityCardView(title: "나의 피드", unit: "개", showsChevron: true)

    private let activityStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        return stackView
    }()

    private let menuCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        return view
    }()

    let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .gray200
        imageView.layer.cornerRadius = 30
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.borderWidth = 1
        imageView.layer.borderColor = UIColor.gray200.cgColor
        return imageView
    }()

    private let membershipCrownImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(resource: .icMembershipN20Ios))
        imageView.backgroundColor = .white
        imageView.layer.cornerRadius = 10
        return imageView
    }()

    let nicknameLabel: UILabel = {
        let label = UILabel()
        label.attributedText = .pretendard(.head_sb_18, text: "내 닉네임")
        label.textColor = .gray850
        return label
    }()

    let editButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(resource: .icPen24Ios), for: .normal)
        button.tintColor = .gray400
        return button
    }()

    let versionLabel: UILabel = {
        let label = UILabel()
        label.text = "버전 정보"
        label.font = .pretendard(.body_r_15)
        label.textColor = .black
        return label
    }()

    private let versionIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .icInfo24Ios).withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .gray700
        return imageView
    }()

    let versionValueLabel: UILabel = {
        let label = UILabel()
        label.text = "1.01.01"
        label.font = .pretendard(.body_r_14)
        label.textColor = UIColor(red: 110 / 255, green: 110 / 255, blue: 110 / 255, alpha: 1)
        return label
    }()

    let logoutButton: UIButton = {
        let button = UIButton()
        button.setAttributedTitle(
            NSAttributedString(
                string: "로그아웃",
                attributes: [
                    .font: UIFont.pretendard(.body_r_14),
                    .foregroundColor: UIColor.gray400,
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            ),
            for: .normal
        )
        button.setImage(UIImage(resource: .icLogout24Ios).withRenderingMode(.alwaysTemplate), for: .normal)
        button.tintColor = .gray400
        button.contentHorizontalAlignment = .leading
        button.semanticContentAttribute = .forceLeftToRight
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
        return button
    }()

    private let menuItems: [(item: MenuItem, title: String, icon: UIImage)] = {
        var items: [(item: MenuItem, title: String, icon: UIImage)] = [
            (.notification, "알림 설정", UIImage(resource: .icBell24Ios)),
            (.blockedUsers, "차단한 유저", UIImage(resource: .icBlockBlack24Ios)),
            (.support, "고객센터", UIImage(resource: .icCustomer24Ios)),
            (.policy, "개인정보 처리방침 및 이용약관", UIImage(resource: .icDocument24Ios))
        ]
        #if DEBUG
        items.append((.debug, "DEBUG", UIImage(resource: .icSetting24Ios)))
        #endif
        return items
    }()

    private var menuRows: [UIControl] = []
    private var bannerHeightConstraint: Constraint?
    
    let bannerContainerView = UIView()
    
    let bannerPlaceholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .imgLoadingMypageIos)
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    let bannerView = BannerView()
    
    // MARK: - Custom Method

    override func setUI() {
        backgroundColor = .gray100
        
        addSubviews(scrollView, bannerContainerView)
        scrollView.addSubview(contentView)
        contentView.addSubviews(
            titleLabel,
            cardStackView,
            activityTitleLabel,
            activityStackView,
            menuCardView,
            versionIconView,
            versionLabel,
            versionValueLabel,
            logoutButton
        )
        [profileCardView, membershipBannerView, membershipStatusCardView].forEach {
            cardStackView.addArrangedSubview($0)
        }
        profileCardView.addSubviews(profileImageView, membershipCrownImageView, nicknameLabel, editButton)
        [
            makeActivityRowView([diaryCountCardView, learningDaysCardView]),
            makeActivityRowView([savedWordCardView, myFeedCardView])
        ].forEach {
            activityStackView.addArrangedSubview($0)
        }
        bannerContainerView.addSubview(bannerView)
        bannerView.addSubview(bannerPlaceholderImageView)
        bannerContainerView.isHidden = false
        bannerHeightConstraint?.update(offset: 70)
        
        for item in menuItems {
            let row = makeMenuRowView(title: item.title, icon: item.icon) { [weak self] in
                self?.onMenuTap?(item.item)
            }
            menuCardView.addSubview(row)
            menuRows.append(row)
        }

        addGesture()
        updateMembershipStatus(.free)
    }

    override func setLayout() {
        scrollView.snp.makeConstraints {
            $0.top.horizontalEdges.equalToSuperview()
            $0.bottom.equalTo(bannerContainerView.snp.top)
        }

        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalToSuperview()
        }

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(15)
            $0.leading.equalToSuperview().inset(18)
        }

        cardStackView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(30)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        profileImageView.snp.makeConstraints {
            $0.verticalEdges.equalToSuperview().inset(16)
            $0.leading.equalToSuperview().inset(12)
            $0.size.equalTo(60)
        }

        membershipCrownImageView.snp.makeConstraints {
            $0.top.equalTo(profileImageView).offset(-1)
            $0.trailing.equalTo(profileImageView).offset(1)
            $0.size.equalTo(20)
        }

        nicknameLabel.snp.makeConstraints {
            $0.leading.equalTo(profileImageView.snp.trailing).offset(10)
            $0.trailing.lessThanOrEqualTo(editButton.snp.leading).offset(-8)
            $0.centerY.equalTo(profileImageView)
        }

        editButton.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalTo(nicknameLabel)
            $0.size.equalTo(24)
        }

        activityTitleLabel.snp.makeConstraints {
            $0.top.equalTo(cardStackView.snp.bottom).offset(20)
            $0.leading.equalToSuperview().inset(20)
        }

        activityStackView.snp.makeConstraints {
            $0.top.equalTo(activityTitleLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        menuCardView.snp.makeConstraints {
            $0.top.equalTo(activityStackView.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        
        for (index, row) in menuRows.enumerated() {
            row.snp.makeConstraints {
                $0.leading.trailing.equalToSuperview()
                $0.height.equalTo(52)
                if index == 0 {
                    $0.top.equalToSuperview().inset(2)
                } else {
                    $0.top.equalTo(menuRows[index - 1].snp.bottom)
                }
                if index == menuRows.count - 1 {
                    $0.bottom.equalToSuperview().inset(2)
                }
            }
        }

        versionIconView.snp.makeConstraints {
            $0.top.equalTo(menuCardView.snp.bottom).offset(22)
            $0.leading.equalToSuperview().inset(28)
            $0.size.equalTo(24)
        }

        versionLabel.snp.makeConstraints {
            $0.centerY.equalTo(versionIconView)
            $0.leading.equalTo(versionIconView.snp.trailing).offset(8)
        }

        versionValueLabel.snp.makeConstraints {
            $0.centerY.equalTo(versionLabel)
            $0.trailing.equalToSuperview().inset(28)
        }

        logoutButton.snp.makeConstraints {
            $0.top.equalTo(versionIconView.snp.bottom).offset(18)
            $0.leading.trailing.equalToSuperview().inset(28)
            $0.height.equalTo(44)
            $0.bottom.equalToSuperview().inset(40)
        }
        
        bannerContainerView.snp.makeConstraints {
            $0.bottom.equalTo(safeAreaLayoutGuide)
            $0.horizontalEdges.equalToSuperview()
            bannerHeightConstraint = $0.height.equalTo(0).constraint
        }

        bannerPlaceholderImageView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        bannerView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    // MARK: - Private Method

    private func makeActivityRowView(_ cardViews: [UIView]) -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: cardViews)
        stackView.axis = .horizontal
        stackView.spacing = 11
        stackView.distribution = .fillEqually
        return stackView
    }

    private func makeMenuRowView(title: String, icon: UIImage, action: @escaping () -> Void) -> UIControl {
        let container = UIControl()

        let iconView = UIImageView(image: icon.withRenderingMode(.alwaysTemplate))
        iconView.tintColor = .gray700

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .pretendard(.body_r_15)
        titleLabel.textColor = .gray700

        let chevron = UIImageView(image: UIImage(resource: .icArrowRightG24Ios))
        chevron.tintColor = .gray300

        container.addSubviews(iconView, titleLabel, chevron)

        iconView.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        titleLabel.snp.makeConstraints {
            $0.leading.equalTo(iconView.snp.trailing).offset(8)
            $0.centerY.equalToSuperview()
        }
        chevron.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(8)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        container.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return container
    }

    private func addGesture() {
        let imageTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleEditProfileTap))
        profileImageView.isUserInteractionEnabled = true
        profileImageView.addGestureRecognizer(imageTapGesture)

        let nicknameTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleEditProfileTap))
        nicknameLabel.isUserInteractionEnabled = true
        nicknameLabel.addGestureRecognizer(nicknameTapGesture)
    }

    //MARK: - Actions

    @objc private func handleEditProfileTap() {
        onEditProfileTap?()
    }

    // MARK: - Ad

    func updateBannerHeight(_ height: CGFloat) {
        bannerContainerView.isHidden = false
        bannerHeightConstraint?.update(offset: 70)
    }
}

//MARK: - Extension

extension MypageView {
    public func configure(nickname: String, profileImageURL: String?) {
        nicknameLabel.attributedText = .pretendard(.head_sb_18, text: nickname)

        if let urlString = profileImageURL, let url = URL(string: urlString) {
            profileImageView.kf.setImage(
                with: url,
                placeholder: UIImage(resource: .imgProfileNormalIos),
                options: [
                    .transition(.fade(0.2)),
                    .cacheOriginalImage
                ]
            )
        } else {
            profileImageView.image = UIImage(resource: .imgProfileNormalIos)
        }
    }

    func updateMembershipStatus(_ status: MembershipStatus) {
        switch status {
        case .free:
            membershipBannerView.isHidden = false
            membershipStatusCardView.isHidden = true
            membershipCrownImageView.isHidden = true
        case .subscribed(let plan):
            membershipBannerView.isHidden = true
            membershipStatusCardView.isHidden = false
            membershipCrownImageView.isHidden = false
            membershipStatusCardView.configure(plan: plan)
        }
    }

    func updateActivity(diaryCount: Int?, learningDays: Int?, savedWordCount: Int?, feedCount: Int?) {
        diaryCountCardView.updateValue(diaryCount)
        learningDaysCardView.updateValue(learningDays)
        savedWordCardView.updateValue(savedWordCount)
        myFeedCardView.updateValue(feedCount)
    }
}
