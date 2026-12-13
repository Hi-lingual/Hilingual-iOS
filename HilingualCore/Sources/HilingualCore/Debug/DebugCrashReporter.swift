//
//  DebugCrashReporter.swift
//  HilingualCore
//
//  Created by 성현주 on 11/30/26.
//

import Foundation

#if DEBUG
public final class DebugCrashReporter: CrashReporting, @unchecked Sendable {

    public enum Kind: String, CaseIterable, Sendable {
        case issue = "이슈"
        case log = "로그"
        case user = "사용자"
    }

    public struct Entry: Identifiable, Sendable {
        public let id = UUID()
        public let date = Date()
        public let kind: Kind
        public let message: String
    }

    public static let shared = DebugCrashReporter()
    public static let didChange = Notification.Name("DebugCrashReporter.didChange")

    private let lock = NSLock()
    private var storage: [Entry] = []
    private var lastUserID: String?

    private init() {}

    public var entries: [Entry] {
        lock.withLock { storage }
    }

    public func clear() {
        lock.withLock { storage.removeAll() }
        notify()
    }

    // MARK: - CrashReporting

    public func record(_ error: NSError) {
        let info = error.userInfo
            .filter { $0.key != NSLocalizedDescriptionKey }
            .map { "\($0.key)=\($0.value)" }
            .sorted()
        let lines = ["\(error.domain) (\(error.code))", error.localizedDescription] + info
        append(.issue, lines.joined(separator: "\n"))
    }

    public func log(_ message: String) {
        append(.log, message)
    }

    public func setUserID(_ userID: String?) {
        let changed = lock.withLock {
            defer { lastUserID = userID }
            return lastUserID != userID
        }
        guard changed else { return }
        append(.user, userID ?? "해제")
    }

    // MARK: - Private

    private func append(_ kind: Kind, _ message: String) {
        print("🧯 [\(kind.rawValue)] \(message)")
        lock.withLock { storage.insert(Entry(kind: kind, message: message), at: 0) }
        notify()
    }

    private func notify() {
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: Self.didChange, object: nil)
        }
    }
}
#endif
