//
//  UserDefaultHandler.swift
//  HilingualNetwork
//
//  Created by 성현주 on 7/11/25.
//

import Foundation
import HilingualCore

public struct UserDefaultHandler {
    @UserDefault(key: "accessToken", defaultValue: "")
    public static var accessToken: String

    @UserDefault(key: "refreshToken", defaultValue: "")
    public static var refreshToken: String

    public static var userId: Int64? {
        get { (UserDefaults.standard.object(forKey: "currentUserId") as? NSNumber)?.int64Value }
        set { UserDefaults.standard.set(newValue.map(NSNumber.init(value:)), forKey: "currentUserId") }
    }

    public static func clearSession() {
        accessToken = ""
        refreshToken = ""
        userId = nil
        UserIdentity.clear()
    }
}
