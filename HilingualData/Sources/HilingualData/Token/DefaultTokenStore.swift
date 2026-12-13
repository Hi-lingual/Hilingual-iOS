//
//  DefaultTokenStore.swift
//  HilingualData
//
//  Created by 성현주 on 7/15/25.
//

import HilingualDomain
import HilingualNetwork

public final class DefaultTokenStore: TokenStoreUseCase {
    public init() {}

    public func save(accessToken: String, refreshToken: String) {
        UserDefaultHandler.accessToken = accessToken
        UserDefaultHandler.refreshToken = refreshToken
    }

    public func clear() {
        UserDefaultHandler.clearSession()
    }

    public func loadAccessToken() -> String {
        print("엑세스 토큰 로드\(UserDefaultHandler.accessToken)")
        return UserDefaultHandler.accessToken
    }

    public func loadRefreshToken() -> String {
        print("리프레시 토큰 로드\(UserDefaultHandler.refreshToken)")
        return UserDefaultHandler.refreshToken
    }

    public func saveUserId(_ userId: Int64) {
        UserDefaultHandler.userId = userId
    }

    public func loadUserId() -> Int64? {
        UserDefaultHandler.userId
    }
}
