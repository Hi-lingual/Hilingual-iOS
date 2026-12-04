//
//  FullScreenAdPresenter.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import UIKit
import GoogleMobileAds
import HilingualCore

@MainActor
public final class FullScreenAdPresenter: NSObject {

    public enum Result {
        case finished(rewardEarned: Bool)
        case failed(AdError)
    }

    public enum Status: Equatable {
        case idle
        case loading
        case ready
        case failed(String)
    }

    private struct Presentation {
        let id = UUID()
        let placement: AdPlacement
        weak var viewController: UIViewController?
        let onRewardEarned: (@MainActor () -> Void)?
        let onWillDismiss: (@MainActor () -> Void)?
        let completion: @MainActor (Result) -> Void
        var rewardEarned = false
    }

    // MARK: - Properties

    public static let shared = FullScreenAdPresenter()
    public static let didChange = Notification.Name("FullScreenAdPresenter.didChange")

    private static let waitTimeout: TimeInterval = 10

    private var loaders: [AdPlacement: FullScreenAdLoader] = [:]
    private var waiting: [AdPlacement: Presentation] = [:]
    private var current: Presentation?

    private override init() {}

    // MARK: - Public Methods

    public func status(of placement: AdPlacement) -> Status {
        let loader = loader(for: placement)
        if loader.isLoading { return .loading }
        if loader.isReady { return .ready }
        if let failure = loader.lastFailure { return .failed(failure) }
        return .idle
    }

    public func preload(_ placement: AdPlacement) {
        loader(for: placement).load()
    }

    public func present(
        _ placement: AdPlacement,
        from viewController: UIViewController,
        onRewardEarned: (@MainActor () -> Void)? = nil,
        onWillDismiss: (@MainActor () -> Void)? = nil,
        completion: @escaping @MainActor (Result) -> Void
    ) {
        guard current == nil else {
            completion(.failed(.notPresentable))
            return
        }

        let presentation = Presentation(
            placement: placement,
            viewController: viewController,
            onRewardEarned: onRewardEarned,
            onWillDismiss: onWillDismiss,
            completion: completion
        )
        if loader(for: placement).isReady {
            show(presentation)
        } else {
            wait(for: presentation)
        }
    }

    // MARK: - Private Methods

    private func wait(for presentation: Presentation) {
        waiting[presentation.placement] = presentation

        DispatchQueue.main.asyncAfter(deadline: .now() + Self.waitTimeout) { [weak self] in
            self?.timeOut(presentation)
        }
        loader(for: presentation.placement).load()
    }

    private func timeOut(_ presentation: Presentation) {
        let placement = presentation.placement
        guard waiting[placement]?.id == presentation.id else { return }

        AdFailureRecorder.record(.notReady, at: placement)
        finishWaiting(for: placement, error: .notReady)
    }

    private func finishWaiting(for placement: AdPlacement, error: AdError?) {
        guard let presentation = waiting.removeValue(forKey: placement) else { return }

        if let error {
            presentation.completion(.failed(error))
        } else {
            show(presentation)
        }
    }

    private func show(_ presentation: Presentation) {
        let placement = presentation.placement

        guard let viewController = presentation.viewController else {
            presentation.completion(.failed(.notPresentable))
            return
        }
        guard isPresentable(viewController) else {
            AdFailureRecorder.record(.notPresentable, at: placement)
            presentation.completion(.failed(.notPresentable))
            return
        }
        guard let ad = loader(for: placement).takeAd() else {
            presentation.completion(.failed(.notReady))
            return
        }

        current = presentation
        ad.fullScreenContentDelegate = self

        if let interstitial = ad as? InterstitialAd {
            interstitial.present(from: viewController)
        } else if let rewarded = ad as? RewardedInterstitialAd {
            rewarded.present(from: viewController) { [weak self] in
                self?.current?.rewardEarned = true
                presentation.onRewardEarned?()
            }
        }
    }

    private func isPresentable(_ viewController: UIViewController) -> Bool {
        let navigation = viewController.navigationController
        return viewController.view.window != nil
            && viewController.presentedViewController == nil
            && (navigation == nil || navigation?.topViewController === viewController)
    }

    private func loader(for placement: AdPlacement) -> FullScreenAdLoader {
        if let loader = loaders[placement] { return loader }

        let loader = FullScreenAdLoader(placement: placement)
        loader.onChange = {
            NotificationCenter.default.post(name: Self.didChange, object: nil)
        }
        loader.onFinish = { [weak self] error in
            self?.finishWaiting(for: placement, error: error)
        }
        loaders[placement] = loader
        return loader
    }
}

// MARK: - FullScreenContentDelegate

extension FullScreenAdPresenter: FullScreenContentDelegate {

    public func adWillDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        current?.onWillDismiss?()
    }

    public func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        guard let finished = current else { return }
        current = nil
        finished.completion(.finished(rewardEarned: finished.rewardEarned))
    }

    public func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        guard let failed = current else { return }
        current = nil
        let error = AdError.present(error as NSError)
        AdFailureRecorder.record(error, at: failed.placement)
        failed.completion(.failed(error))
    }
}
