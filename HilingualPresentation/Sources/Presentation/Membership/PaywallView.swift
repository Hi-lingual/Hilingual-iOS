import UIKit
import SnapKit

final class PaywallView: BaseUIView {

    let backButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(resource: .icArrowLeftB44Ios), for: .normal)
        return button
    }()

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()

    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4
        paragraphStyle.alignment = .center

        let label = UILabel()
        label.numberOfLines = 2
        label.attributedText = NSAttributedString(
            string: "더 자유롭고 즐거운\n영어를 경험하세요!",
            attributes: [
                .font: UIFont.pretendard(.head_b_26),
                .foregroundColor: UIColor.black,
                .paragraphStyle: paragraphStyle
            ]
        )
        return label
    }()

    private let carouselView = PaywallCarouselView()

    let annualPlanView = PlanOptionView()
    let monthlyPlanView = PlanOptionView()

    private let planStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 10
        return stackView
    }()

    private let benefitTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "멤버십으로 누리는 혜택"
        label.font = .pretendard(.head_sb_16)
        label.textColor = .black
        return label
    }()

    private let benefitStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        return stackView
    }()

    private let reviewSectionView = PaywallReviewSectionView()

    let restoreButton = PaywallView.makeLinkButton(title: "구매 내역 복원")
    let termsButton = PaywallView.makeLinkButton(title: "이용약관")
    let privacyButton = PaywallView.makeLinkButton(title: "개인정보처리방침")

    private let linkStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 20
        return stackView
    }()

    private let bottomView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        return view
    }()

    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray100
        return view
    }()

    let startButton = CTAButton(style: .TextButton("멤버십 시작하기"))

    private let guideLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.cap_r_12)
        label.textColor = .gray400
        label.textAlignment = .center
        return label
    }()

    override func setUI() {
        backgroundColor = .white

        addSubviews(backButton, scrollView, bottomView)
        scrollView.addSubview(contentView)
        contentView.addSubviews(
            titleLabel,
            carouselView,
            planStackView,
            benefitTitleLabel,
            benefitStackView,
            reviewSectionView,
            linkStackView
        )
        bottomView.addSubviews(dividerView, startButton, guideLabel)

        [annualPlanView, monthlyPlanView].forEach { planStackView.addArrangedSubview($0) }
        [restoreButton, termsButton, privacyButton].forEach { linkStackView.addArrangedSubview($0) }

        setBenefits()
        setPlaceholderReviews()
        updateSelectedPlan(.annual)
    }

    override func setLayout() {
        backButton.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide)
            $0.leading.equalToSuperview().inset(4)
            $0.size.equalTo(44)
        }

        scrollView.snp.makeConstraints {
            $0.top.equalTo(backButton.snp.bottom)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.equalTo(bottomView.snp.top)
        }

        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalToSuperview()
        }

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(4)
            $0.centerX.equalToSuperview()
        }

        carouselView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.horizontalEdges.equalToSuperview()
        }

        planStackView.snp.makeConstraints {
            $0.top.equalTo(carouselView.snp.bottom).offset(36)
            $0.horizontalEdges.equalToSuperview().inset(16)
        }

        benefitTitleLabel.snp.makeConstraints {
            $0.top.equalTo(planStackView.snp.bottom).offset(40)
            $0.horizontalEdges.equalToSuperview().inset(20)
        }
        
        benefitStackView.snp.makeConstraints {
            $0.top.equalTo(benefitTitleLabel.snp.bottom).offset(16)
            $0.horizontalEdges.equalToSuperview().inset(16)
        }
        
        reviewSectionView.snp.makeConstraints {
            $0.top.equalTo(benefitStackView.snp.bottom).offset(40)
            $0.horizontalEdges.equalToSuperview()
        }
        
        linkStackView.snp.makeConstraints {
            $0.top.equalTo(reviewSectionView.snp.bottom).offset(32)
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview().inset(16)
        }

        bottomView.snp.makeConstraints {
            $0.horizontalEdges.bottom.equalToSuperview()
        }

        dividerView.snp.makeConstraints {
            $0.top.horizontalEdges.equalToSuperview()
            $0.height.equalTo(1)
        }

        startButton.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.horizontalEdges.equalToSuperview().inset(16)
        }

        guideLabel.snp.makeConstraints {
            $0.top.equalTo(startButton.snp.bottom).offset(8)
            $0.horizontalEdges.equalToSuperview().inset(16)
            $0.bottom.equalTo(safeAreaLayoutGuide).offset(-12)
        }
    }

    func configurePlans(annualPrice: String, annualMonthlyPrice: String, monthlyPrice: String) {
        annualPlanView.configure(
            title: "연간 결제",
            price: "연 \(annualPrice)",
            subPrice: "월 \(annualMonthlyPrice)",
            showsBadge: true
        )
        monthlyPlanView.configure(
            title: "월간 결제",
            price: "월 \(monthlyPrice)"
        )
    }

    func updateSelectedPlan(_ plan: MembershipPlan) {
        annualPlanView.isSelected = plan == .annual
        monthlyPlanView.isSelected = plan == .monthly

        switch plan {
        case .annual:
            guideLabel.text = "언제든 해지할 수 있어요"
        case .monthly:
            guideLabel.text = "월간 결제로 시작해도 연간 결제로 전환할 수 있어요"
        }
    }

    private func setBenefits() {
        let benefits: [(icon: UIImage?, title: String, description: String)] = [
            (UIImage(resource: .icPen24Ios), "고쳐쓰기", "고친 문장으로 한 번 더 피드백받아요"),
            (UIImage(resource: .icGrammar24Ios), "문법, 철자 상세 피드백", "5개에서 최대 10개까지 받아요"),
            (UIImage(resource: .icAdfree24Ios), "광고 전체 제거", "앱의 모든 광고가 사라져요"),
            (UIImage(resource: .icLength24Ios), "5,000자까지 작성", "1,000자에서 5배로 늘어나요"),
            // TODO : 에셋 수정
            (UIImage(systemName: "arrow.counterclockwise"), "기록 살리기 3회 추가", "놓친 날에도 연속 기록을 지켜요")
        ]

        benefits.forEach { benefit in
            let rowView = PaywallBenefitRowView()
            rowView.configure(
                icon: benefit.icon,
                title: benefit.title,
                description: benefit.description
            )
            benefitStackView.addArrangedSubview(rowView)
        }
    }

    private func setPlaceholderReviews() {
        let reviews = (1...3).map {
            PaywallReview(
                content: "[유저 후기 \($0)] 실제 스토어 리뷰나 인터뷰에서 고른 문장, 최대 3줄",
                nickname: "[닉네임]",
                usagePeriod: "[사용 기간]"
            )
        }
        reviewSectionView.configure(rating: "[평점]", reviews: reviews)
    }

    private static func makeLinkButton(title: String) -> UIButton {
        let button = UIButton()
        button.setAttributedTitle(
            NSAttributedString(
                string: title,
                attributes: [
                    .font: UIFont.pretendard(.cap_r_12),
                    .foregroundColor: UIColor.gray400,
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            ),
            for: .normal
        )
        return button
    }
}
