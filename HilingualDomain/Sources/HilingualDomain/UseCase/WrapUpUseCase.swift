//
//  WrapUpUseCase.swift
//  HilingualDomain
//

import Foundation

@MainActor
public protocol WrapUpUseCase {
    func fetchWrapUp() async throws -> WrapUpEntity
    func sealTimeCapsule(content: String) async throws
}

public final class DefaultWrapUpUseCase: WrapUpUseCase {
    private let repository: WrapUpRepository

    public init(repository: WrapUpRepository) {
        self.repository = repository
    }

    public func fetchWrapUp() async throws -> WrapUpEntity {
        return try await repository.fetchWrapUp()
    }

    public func sealTimeCapsule(content: String) async throws {
        try await repository.sealTimeCapsule(content: content)
    }
}
