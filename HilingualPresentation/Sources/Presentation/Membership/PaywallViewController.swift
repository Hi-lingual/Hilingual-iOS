import Combine
import SafariServices
import UIKit

public final class PaywallViewController: BaseUIViewController<PaywallViewModel> {

    // MARK: - Link

    private enum Link {
        static let terms = "https://app.notion.com/p/22ca178ee9bd8006b1c2cfd47cea3932?source=copy_link"
        static let privacy = "https://app.notion.com/p/22da178ee9bd805c819aee9b2e455d10?source=copy_link"
    }

    // MARK: - Properties

    private let paywallView = PaywallView()
    private let planSelectedSubject = PassthroughSubject<MembershipPlan, Never>()
    private let startTappedSubject = PassthroughSubject<Void, Never>()
    private let restoreTappedSubject = PassthroughSubject<Void, Never>()

    // MARK: - Life Cycle

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    // MARK: - Custom Method

    public override func setUI() {
        super.setUI()

        view.addSubview(paywallView)
        paywallView.configurePlans(
            annualPrice: "[연 요금]",
            annualMonthlyPrice: "[월 환산가]",
            monthlyPrice: "[월 요금]"
        )
    }

    public override func setLayout() {
        paywallView.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    public override func addTarget() {
        paywallView.backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        paywallView.annualPlanView.addTarget(self, action: #selector(annualPlanTapped), for: .touchUpInside)
        paywallView.monthlyPlanView.addTarget(self, action: #selector(monthlyPlanTapped), for: .touchUpInside)
        paywallView.startButton.addTarget(self, action: #selector(startButtonTapped), for: .touchUpInside)
        paywallView.restoreButton.addTarget(self, action: #selector(restoreButtonTapped), for: .touchUpInside)
        paywallView.termsButton.addTarget(self, action: #selector(termsButtonTapped), for: .touchUpInside)
        paywallView.privacyButton.addTarget(self, action: #selector(privacyButtonTapped), for: .touchUpInside)
    }

    public override func bind(viewModel: PaywallViewModel) {
        let input = PaywallViewModel.Input(
            planSelected: planSelectedSubject.eraseToAnyPublisher(),
            startTapped: startTappedSubject.eraseToAnyPublisher(),
            restoreTapped: restoreTappedSubject.eraseToAnyPublisher()
        )

        let output = viewModel.transform(input: input)

        output.selectedPlan
            .receive(on: RunLoop.main)
            .sink { [weak self] plan in
                self?.paywallView.updateSelectedPlan(plan)
            }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    @objc
    public override func backButtonTapped() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    @objc
    private func annualPlanTapped() {
        planSelectedSubject.send(.annual)
    }

    @objc
    private func monthlyPlanTapped() {
        planSelectedSubject.send(.monthly)
    }

    @objc
    private func startButtonTapped() {
        // TODO: 선택한 플랜으로 스토어 결제창 호출 (3. 결제 플로우)
        startTappedSubject.send(())
    }

    @objc
    private func restoreButtonTapped() {
        // TODO: 구매 내역 복원 - 스토어 이동 연결
        restoreTappedSubject.send(())
    }

    @objc
    private func termsButtonTapped() {
        presentSafari(Link.terms)
    }

    @objc
    private func privacyButtonTapped() {
        presentSafari(Link.privacy)
    }

    // MARK: - Private Methods

    private func presentSafari(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        let safariVC = SFSafariViewController(url: url)
        present(safariVC, animated: true)
    }
}
