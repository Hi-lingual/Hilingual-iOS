//
//  WrapUpAPI.swift
//  HilingualNetwork
//

import Foundation
import Moya

public enum WrapUpAPI {
    case getWrapUp
    case postTimeCapsule(TimeCapsuleRequestDTO)
}

extension WrapUpAPI: BaseTargetType {
    public var path: String {
        switch self {
        case .getWrapUp:
            return "/v1/wrap-up/2026"
        case .postTimeCapsule:
            return "/v1/wrap-up/2026/time-capsule"
        }
    }

    public var method: Moya.Method {
        switch self {
        case .getWrapUp:
            return .get
        case .postTimeCapsule:
            return .post
        }
    }

    public var task: Task {
        switch self {
        case .getWrapUp:
            return .requestPlain
        case let .postTimeCapsule(requestDTO):
            return .requestJSONEncodable(requestDTO)
        }
    }
}
