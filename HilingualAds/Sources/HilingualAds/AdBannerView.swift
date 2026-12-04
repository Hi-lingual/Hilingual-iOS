//
//  AdBannerView.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import UIKit
import GoogleMobileAds

@MainActor
public final class AdBannerView: UIView {

    public enum Size {
        case inlineAdaptive(maxHeight: CGFloat)
        case fixed(height: CGFloat)
    }

    // MARK: - Callback

    public var onLoad: ((CGFloat) -> Void)?
    public var onFail: (() -> Void)?

    // MARK: - Properties

    private let placement: AdPlacement
    private let size: Size
    private let bannerView = BannerView()
    private var isLoading = false
    private var hasLoaded = false
    private var attempt = 0

    // MARK: - Init

    public init(placement: AdPlacement, size: Size) {
        self.placement = placement
        self.size = size
        super.init(frame: .zero)

        bannerView.delegate = self
        addSubview(bannerView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    public override func layoutSubviews() {
        super.layoutSubviews()
        guard !bounds.isEmpty else { return }
        bannerView.frame = bounds
    }

    // MARK: - Public Methods

    public func load(from rootViewController: UIViewController, width: CGFloat) {
        guard !isLoading, !hasLoaded, width > 0 else { return }
        isLoading = true
        attempt = 0

        bannerView.rootViewController = rootViewController
        switch size {
        case .inlineAdaptive(let maxHeight):
            bannerView.adSize = inlineAdaptiveBanner(width: width, maxHeight: maxHeight)
        case .fixed(let height):
            bannerView.adSize = adSizeFor(cgSize: CGSize(width: width, height: height))
        }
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
            self.bannerView.adUnitID = unitID
            self.bannerView.load(Request())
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
        AdFailureRecorder.record(error, at: placement)
        onFail?()
    }
}

// MARK: - BannerViewDelegate

extension AdBannerView: BannerViewDelegate {

    public func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        isLoading = false
        hasLoaded = true
        onLoad?(bannerView.adSize.size.height)
    }

    public func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        guard !hasLoaded else { return }
        fail(with: .load(error as NSError))
    }
}
