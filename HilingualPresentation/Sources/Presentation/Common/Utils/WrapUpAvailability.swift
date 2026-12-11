//
//  WrapUpAvailability.swift
//  HilingualPresentation
//

import UIKit
import FirebaseRemoteConfig

@MainActor
final class WrapUpAvailability: NSObject {

    // MARK: - Properties

    static let shared = WrapUpAvailability()
    static let didChange = Notification.Name("WrapUpAvailabilityDidChange")

    private let remoteConfig = RemoteConfig.remoteConfig()
    private var timer: Timer?
    private var isChangingIcon = false

    private var period: (start: Date, end: Date)? {
        let formatter = ISO8601DateFormatter()
        guard let start = formatter.date(from: remoteConfig["wrapup_2026_start_at"].stringValue),
              let end = formatter.date(from: remoteConfig["wrapup_2026_end_at"].stringValue),
              start < end else { return nil }
        return (start, end)
    }

    var isAvailable: Bool {
        guard remoteConfig["wrapup_enabled"].boolValue,
              let period else { return false }
        let now = Date()
        return now >= period.start && now < period.end
    }

    // MARK: - Init

    private override init() {
        super.init()
        remoteConfig.setDefaults([
            "wrapup_enabled": true as NSObject,
            "wrapup_2026_start_at": "2026-12-15T00:00:00+09:00" as NSObject,
            "wrapup_2026_end_at": "2027-01-16T00:00:00+09:00" as NSObject
        ])
        NotificationCenter.default.addObserver(
            self, selector: #selector(refresh),
            name: UIApplication.didBecomeActiveNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(refresh),
            name: UIApplication.significantTimeChangeNotification, object: nil
        )
    }

    // MARK: - Update

    @objc func refresh() {
        timer?.invalidate()
        if remoteConfig["wrapup_enabled"].boolValue, let period {
            let now = Date()
            if let next = [period.start, period.end].first(where: { $0 > now }) {
                let timer = Timer(fireAt: next, interval: 0, target: self,
                                  selector: #selector(refresh), userInfo: nil, repeats: false)
                RunLoop.main.add(timer, forMode: .common)
                self.timer = timer
            }
        }

        NotificationCenter.default.post(name: Self.didChange, object: nil)
        updateIcon()
    }

    private func updateIcon() {
        let application = UIApplication.shared
        let iconName: String? = isAvailable ? "AppIcon.wrap-up" : nil
        guard application.applicationState == .active,
              application.supportsAlternateIcons,
              application.alternateIconName != iconName,
              !isChangingIcon else { return }

        isChangingIcon = true
        Task {
            defer { isChangingIcon = false }
            do {
                try await application.setAlternateIconName(iconName)
            } catch {
                print("앱 아이콘 변경 실패: \(error.localizedDescription)")
            }
        }
    }
}
