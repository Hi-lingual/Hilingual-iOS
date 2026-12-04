//
//  NetworkError.swift
//  Hilingual
//
//  Created by 성현주 on 7/3/25.
//

import Foundation
import HilingualCore

public enum NetworkError: Error {
    case transport(URLError)
    case http(status: Int, server: ServerError?)
    case decoding(DecodingError)
    case missingData
}

public struct ServerError: Decodable, Error {
    let code: Int
    let message: String
}

// MARK: - 기록 형식

extension NetworkError: ReportableError {

    public var reportDomain: String {
        switch self {
        case .transport: "Network.transport"
        case .http: "Network.http"
        case .decoding: "Network.decoding"
        case .missingData: "Network.missingData"
        }
    }

    public var reportCode: Int {
        switch self {
        case .transport(let error): error.errorCode
        case .http(let status, _): status
        case .decoding, .missingData: 0
        }
    }

    public var reportSummary: String {
        switch self {
        case .transport(let error): error.localizedDescription
        case .http(_, let server?): "서버 코드 \(server.code) · \(server.message)"
        case .http: "오류 본문 없음"
        case .decoding(let error): error.summary
        case .missingData: "응답에 data가 없음"
        }
    }

    public var isExpected: Bool {
        switch self {
        case .transport(let error): [.notConnectedToInternet, .cancelled].contains(error.code)
        case .http(let status, _): [401, 404].contains(status)
        case .decoding, .missingData: false
        }
    }
}

private extension DecodingError {

    var summary: String {
        func path(_ keys: [CodingKey]) -> String {
            keys.map(\.stringValue).joined(separator: ".")
        }
        switch self {
        case .typeMismatch(let type, let context):
            return "\(path(context.codingPath)) — \(type) 타입 불일치"
        case .valueNotFound(let type, let context):
            return "\(path(context.codingPath)) — \(type) 값 없음"
        case .keyNotFound(let key, let context):
            return "\(path(context.codingPath + [key])) — 키 없음"
        case .dataCorrupted(let context):
            return "\(path(context.codingPath)) — \(context.debugDescription)"
        @unknown default:
            return "\(self)"
        }
    }
}
