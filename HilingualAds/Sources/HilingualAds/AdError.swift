//
//  AdError.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import Foundation
import GoogleMobileAds
import HilingualCore

public enum AdError: Error {
    case notConfigured
    case notReady
    case notPresentable
    case load(NSError)
    case present(NSError)
}

extension AdError: ReportableError {

    public var reportDomain: String {
        "Ads.\(stage)"
    }

    public var reportCode: Int {
        switch self {
        case .load(let error), .present(let error): error.code
        case .notConfigured, .notReady, .notPresentable: 0
        }
    }

    public var reportSummary: String {
        switch self {
        case .notConfigured: "광고 단위 ID가 설정되지 않음"
        case .notReady: "제한 시간 안에 광고가 준비되지 않음"
        case .notPresentable: "광고를 띄울 수 있는 화면 상태가 아님"
        case .load(let error), .present(let error): error.localizedDescription
        }
    }

    public var isExpected: Bool {
        switch self {
        case .load: ["no_fill", "network"].contains(reason)
        case .notPresentable: true
        case .notConfigured, .notReady, .present: false
        }
    }
}

public extension AdError {

    var isRetryable: Bool {
        ["network", "timeout"].contains(reason)
    }

    var stage: String {
        switch self {
        case .notConfigured: "notConfigured"
        case .notReady: "notReady"
        case .notPresentable: "notPresentable"
        case .load: "load"
        case .present: "present"
        }
    }

    var reason: String {
        switch self {
        case .notConfigured: return "not_configured"
        case .notReady: return "not_ready"
        case .notPresentable: return "not_presentable"
        case .present: return "present_failed"
        case .load(let error):
            guard error.domain == RequestError.errorDomain,
                  let code = RequestError.Code(rawValue: error.code) else { return "unknown" }
            switch code {
            case .noFill: return Self.isGenuineNoFill(error) ? "no_fill" : "publisher_config"
            case .networkError: return "network"
            case .timeout: return "timeout"
            case .invalidRequest, .invalidArgument, .applicationIdentifierMissing: return "invalid_request"
            case .mediationAdapterError, .mediationDataError, .mediationInvalidAdSize: return "mediation"
            default: return "sdk_internal"
            }
        }
    }

    private static func isGenuineNoFill(_ error: NSError) -> Bool {
        let message = error.localizedDescription.lowercased()
        return message.contains("no ad to show") || message.contains("no fill")
    }
}
