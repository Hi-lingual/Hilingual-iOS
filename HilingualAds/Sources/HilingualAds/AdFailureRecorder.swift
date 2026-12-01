//
//  AdFailureRecorder.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import Foundation
import HilingualCore

@MainActor
enum AdFailureRecorder {

    static let maxRetry = 2

    static func record(_ error: AdError, at placement: AdPlacement) {
        ErrorReporter.report(error, at: placement.rawValue)
        AmplitudeManager.shared.send(
            .adFailed(
                placement: placement.analyticsName,
                stage: error.stage,
                reason: error.reason,
                code: error.reportCode
            )
        )
    }

    static func retryDelay(after error: AdError, attempt: Int) -> TimeInterval? {
        guard error.isRetryable, attempt < maxRetry else { return nil }
        return pow(2, Double(attempt))
    }
}
