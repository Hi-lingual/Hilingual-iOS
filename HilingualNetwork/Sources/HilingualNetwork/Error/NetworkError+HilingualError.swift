//
//  NetworkError+HilingualError.swift
//  HilingualNetwork
//
//  Created by 성현주 on 6/27/26.
//

import Foundation
import HilingualCore

extension NetworkError {

    func toHilingualError() -> HilingualError {
        switch self {
        case .http(404, _):
            return .dataNotFound

        case .http(401, _):
            return .unauthorized

        case .transport(let error) where [.timedOut, .unknown].contains(error.code):
            return .server

        case .transport:
            return .network

        case .http, .decoding, .missingData:
            return .server
        }
    }
}
