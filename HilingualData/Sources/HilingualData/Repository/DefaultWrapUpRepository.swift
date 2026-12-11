//
//  DefaultWrapUpRepository.swift
//  HilingualData
//

import Foundation
import HilingualDomain
import HilingualNetwork

public final class DefaultWrapUpRepository: WrapUpRepository {
    private let service: WrapUpService

    public init(service: WrapUpService) {
        self.service = service
    }

    public func fetchWrapUp() async throws -> WrapUpEntity {
        let dto = try await service.fetchWrapUp()
        guard let data = dto.data else {
            throw NetworkError.decoding
        }
        return try data.toEntity()
    }

    public func sealTimeCapsule(content: String) async throws {
        try await service.postTimeCapsule(requestDTO: TimeCapsuleRequestDTO(content: content))
    }
}
