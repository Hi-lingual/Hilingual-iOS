//
//  UserIdentity.swift
//  HilingualCore
//
//  Created by 성현주 on 11/30/26.
//

import Foundation

public enum UserIdentity {

    public static func set(_ userID: Int64) {
        ErrorReporter.setUserID(String(userID))
        Task { @MainActor in
            AmplitudeManager.shared.updateUserId(userID)
        }
    }

    public static func clear() {
        ErrorReporter.setUserID(nil)
        Task { @MainActor in
            AmplitudeManager.shared.clearUserId()
        }
    }
}
