//
//  AdNativeView.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import UIKit
import GoogleMobileAds
import SnapKit

@MainActor
public final class AdNativeView: UIView {

    // MARK: - Callback

    public var onLoad: (() -> Void)?
    public var onFail: (() -> Void)?

    // MARK: - UI Components

    public var contentView: UIView { nativeAdView }
    public var adChoicesView: UIView { choicesView }

    private let nativeAdView = NativeAdView()
    private let choicesView = AdChoicesView()

    // MARK: - Properties

    private let placement: AdPlacement
    private var adLoader: AdLoader?
    private weak var rootViewController: UIViewController?
    private weak var headlineLabel: UILabel?
    private var headlineFallback: String?
    private var isLoading = false
    private var attempt = 0

    // MARK: - Init

    public init(placement: AdPlacement) {
        self.placement = placement
        super.init(frame: .zero)

        addSubview(nativeAdView)
        nativeAdView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        nativeAdView.adChoicesView = choicesView
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    public func setHeadlineLabel(_ label: UILabel, fallback: String) {
        headlineLabel = label
        headlineFallback = fallback
        nativeAdView.headlineView = label
    }

    public func load(from rootViewController: UIViewController?) {
        guard !isLoading else { return }
        isLoading = true
        attempt = 0
        self.rootViewController = rootViewController
        request()
    }

    // MARK: - Private Methods

    private func request() {
        AdsBootstrap.whenReady { [weak self] in
            guard let self else { return }
            guard let unitID = self.placement.unitID else {
                self.fail(with: .notConfigured)
                return
            }
            let loader = AdLoader(
                adUnitID: unitID,
                rootViewController: self.rootViewController,
                adTypes: [.native],
                options: nil
            )
            loader.delegate = self
            self.adLoader = loader
            loader.load(Request())
        }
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
        nativeAdView.nativeAd = nil
        AdFailureRecorder.record(error, at: placement)
        onFail?()
    }
}

// MARK: - NativeAdLoaderDelegate

extension AdNativeView: NativeAdLoaderDelegate {

    public nonisolated func adLoader(_ adLoader: AdLoader, didReceive nativeAd: NativeAd) {
        DispatchQueue.main.async {
            self.isLoading = false
            self.headlineLabel?.text = nativeAd.headline ?? self.headlineFallback
            self.nativeAdView.nativeAd = nativeAd
            self.onLoad?()
        }
    }

    public nonisolated func adLoader(_ adLoader: AdLoader, didFailToReceiveAdWithError error: Error) {
        DispatchQueue.main.async {
            self.fail(with: .load(error as NSError))
        }
    }
}
