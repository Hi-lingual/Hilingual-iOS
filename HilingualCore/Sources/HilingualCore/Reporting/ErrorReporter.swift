//
//  ErrorReporter.swift
//  HilingualCore
//
//  Created by 성현주 on 6/27/26.
//

import Foundation

public protocol CrashReporting: AnyObject {
    func record(_ error: NSError)
    func log(_ message: String)
    func setUserID(_ userID: String?)
}

public protocol ReportableError: Error {
    var reportDomain: String { get }
    var reportCode: Int { get }
    var reportSummary: String { get }
    var isExpected: Bool { get }
}

public enum ErrorReporter {

    nonisolated(unsafe) public static var reporter: CrashReporting?

    public static func report(_ error: ReportableError, at target: String, info: [String: String] = [:]) {
        let title = "\(error.reportDomain) \(target)"
        guard !error.isExpected else {
            log("expected: \(title) (\(error.reportCode)) \(error.reportSummary)")
            return
        }
        var userInfo: [String: Any] = info
        userInfo[NSLocalizedDescriptionKey] = error.reportSummary
        reporter?.record(NSError(domain: title, code: error.reportCode, userInfo: userInfo))
    }

    public static func log(_ message: String) {
        reporter?.log(message)
    }

    public static func setUserID(_ userID: String?) {
        reporter?.setUserID(userID)
    }
}
