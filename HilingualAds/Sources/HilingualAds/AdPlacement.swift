//
//  AdPlacement.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import Foundation

public enum AdPlacement: String, CaseIterable, Sendable {
    case feedbackInterstitial
    case diaryInterstitial
    case recoveryReward
    case feedbackBanner
    case recommendedBanner
    case myPageBanner
    case tabBarNative

    public static let fullScreen: [AdPlacement] = [.feedbackInterstitial, .diaryInterstitial, .recoveryReward]

    public var analyticsName: String {
        switch self {
        case .feedbackInterstitial: "feedback_interstitial"
        case .diaryInterstitial: "diary_interstitial"
        case .recoveryReward: "recovery_reward"
        case .feedbackBanner: "feedback_banner"
        case .recommendedBanner: "recommended_banner"
        case .myPageBanner: "my_page_banner"
        case .tabBarNative: "tab_bar_native"
        }
    }

    var unitID: String? {
        let value = Bundle.main.infoDictionary?[infoKey] as? String
        return value?.isEmpty == false ? value : nil
    }

    private var infoKey: String {
        switch self {
        case .feedbackInterstitial, .diaryInterstitial: "AD_INTERSTITIAL_UNIT_ID"
        case .recoveryReward: "AD_RECOVERY_UNIT_ID"
        case .feedbackBanner, .recommendedBanner: "AD_FEEDBACK_UNIT_ID"
        case .myPageBanner: "AD_BANNER_UNIT_ID"
        case .tabBarNative: "AD_NATIVE_UNIT_ID"
        }
    }
}
