//
//  TokenStoreUseCase.swift
//  HilingualDomain
//
//  Created by 성현주 on 7/15/25.
//

public protocol TokenStoreUseCase {
    func save(accessToken: String, refreshToken: String)
    func clear()
    func loadAccessToken() -> String
    func loadRefreshToken() -> String
    func saveUserId(_ userId: Int64)
    func loadUserId() -> Int64?
}
