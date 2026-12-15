//
//  DefaultWrapUpService.swift
//  HilingualNetwork
//

import Foundation
import Moya

@MainActor
public protocol WrapUpService {
    func fetchWrapUp() async throws -> WrapUpResponseDTO
    func postTimeCapsule(requestDTO: TimeCapsuleRequestDTO) async throws
}

public final class DefaultWrapUpService: BaseService<WrapUpAPI>, WrapUpService {
    public func fetchWrapUp() async throws -> WrapUpResponseDTO {
        for try await response in request(.getWrapUp, as: WrapUpResponseDTO.self).values {
            return response
        }
        throw CancellationError()
    }

    public func postTimeCapsule(requestDTO: TimeCapsuleRequestDTO) async throws {
        for try await _ in requestPlain(.postTimeCapsule(requestDTO)).values {
            return
        }
        throw CancellationError()
    }
}
