//
//  WrapUpRepository.swift
//  HilingualDomain
//

import Foundation

@MainActor
public protocol WrapUpRepository {
    func fetchWrapUp() async throws -> WrapUpEntity
    func sealTimeCapsule(content: String) async throws
}
