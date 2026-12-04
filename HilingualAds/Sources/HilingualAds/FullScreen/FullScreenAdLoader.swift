//
//  FullScreenAdLoader.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import Foundation
import GoogleMobileAds

@MainActor
final class FullScreenAdLoader {

    // MARK: - Callback

    var onFinish: ((AdError?) -> Void)?
    var onChange: (() -> Void)?

    // MARK: - Properties

    private static let validDuration: TimeInterval = 3600

    private let placement: AdPlacement
    private var ad: FullScreenPresentingAd?
    private var loadedAt: Date?
    private var attempt = 0

    private(set) var isLoading = false
    private(set) var lastFailure: String?

    var isReady: Bool {
        guard ad != nil, let loadedAt else { return false }
        return Date().timeIntervalSince(loadedAt) < Self.validDuration
    }

    // MARK: - Init

    init(placement: AdPlacement) {
        self.placement = placement
    }

    // MARK: - Public Methods

    func load() {
        guard !isLoading, !isReady else { return }
        ad = nil
        isLoading = true
        attempt = 0
        lastFailure = nil
        onChange?()

        request()
    }

    func takeAd() -> FullScreenPresentingAd? {
        let loadedAd = ad
        ad = nil
        loadedAt = nil
        onChange?()
        return loadedAd
    }

    // MARK: - Private Methods

    private func request() {
        AdsBootstrap.whenReady { [weak self] in
            guard let self else { return }
            guard let unitID = self.placement.unitID else {
                self.fail(with: .notConfigured)
                return
            }

            switch self.placement {
            case .feedbackInterstitial, .diaryInterstitial:
                InterstitialAd.load(with: unitID, request: Request()) { ad, error in
                    DispatchQueue.main.async { self.didReceive(ad, error: error) }
                }
            case .recoveryReward:
                RewardedInterstitialAd.load(with: unitID, request: Request()) { ad, error in
                    DispatchQueue.main.async { self.didReceive(ad, error: error) }
                }
            case .feedbackBanner, .recommendedBanner, .myPageBanner, .tabBarNative:
                self.fail(with: .notConfigured)
            }
        }
    }

    private func didReceive(_ ad: FullScreenPresentingAd?, error: Error?) {
        guard let ad else {
            fail(with: error.map { .load($0 as NSError) } ?? .notReady)
            return
        }
        self.ad = ad
        loadedAt = Date()
        isLoading = false
        onChange?()
        onFinish?(nil)
    }

    private func fail(with error: AdError) {
        if let delay = AdFailureRecorder.retryDelay(after: error, attempt: attempt) {
            attempt += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.request()
            }
            return
        }
        isLoading = false
        lastFailure = error.reason
        onChange?()
        AdFailureRecorder.record(error, at: placement)
        onFinish?(error)
    }
}
