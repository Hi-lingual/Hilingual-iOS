//
//  PaywallViewModel.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import Combine
import Foundation

enum MembershipPlan {
    case annual
    case monthly
}

public final class PaywallViewModel: BaseViewModel {

    // MARK: - Input

    public struct Input {
        let planSelected: AnyPublisher<MembershipPlan, Never>
        let startTapped: AnyPublisher<Void, Never>
        let restoreTapped: AnyPublisher<Void, Never>
    }

    // MARK: - Output

    public struct Output {
        let selectedPlan: AnyPublisher<MembershipPlan, Never>
        let purchaseRequested: AnyPublisher<MembershipPlan, Never>
        let restoreRequested: AnyPublisher<Void, Never>
    }

    // MARK: - Properties

    private let selectedPlanSubject = CurrentValueSubject<MembershipPlan, Never>(.annual)

    // MARK: - Transform

    public func transform(input: Input) -> Output {
        input.planSelected
            .sink { [weak self] plan in
                self?.selectedPlanSubject.send(plan)
            }
            .store(in: &cancellables)

        let purchaseRequested = input.startTapped
            .compactMap { [weak self] in
                self?.selectedPlanSubject.value
            }
            .eraseToAnyPublisher()

        return Output(
            selectedPlan: selectedPlanSubject.removeDuplicates().eraseToAnyPublisher(),
            purchaseRequested: purchaseRequested,
            restoreRequested: input.restoreTapped
        )
    }
}
