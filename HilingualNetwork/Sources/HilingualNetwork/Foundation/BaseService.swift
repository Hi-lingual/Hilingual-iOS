//
//  BaseService.swift
//  Hilingual
//
//  Created by 성현주 on 7/3/25.
//

import Foundation
import Combine
import Moya
import Alamofire
import HilingualCore

public class BaseService<API: TargetType> {

    // MARK: - 응답 분류

    static func classify(_ result: Result<Response, MoyaError>) -> Result<Data, NetworkError> {
        switch result {
        case .success(let response):
            return classify(status: response.statusCode, data: response.data)

        case .failure(let error):
            if let response = error.response, !(200..<300).contains(response.statusCode) {
                return classify(status: response.statusCode, data: response.data)
            }
            guard case .underlying(let underlying, _) = error else {
                return .failure(.transport(URLError(.unknown)))
            }
            return .failure(.transport(urlError(in: underlying)))
        }
    }

    static func classify(status: Int, data: Data) -> Result<Data, NetworkError> {
        guard (200..<300).contains(status) else {
            let server = try? JSONDecoder().decode(ServerError.self, from: data)
            return .failure(.http(status: status, server: server))
        }
        return .success(data)
    }

    private static func urlError(in error: Error) -> URLError {
        if let urlError = error as? URLError {
            return urlError
        }
        if let afError = error as? AFError, let underlying = afError.underlyingError {
            return urlError(in: underlying)
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return URLError(URLError.Code(rawValue: nsError.code))
        }
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? NSError {
            return urlError(in: underlying)
        }
        return URLError(.unknown)
    }

    // MARK: - 기록 대상

    static func reportTarget(method: String, path: String) -> String {
        let normalized = path.split(separator: "/")
            .map { $0.first?.isNumber == true ? "{id}" : String($0) }
            .joined(separator: "/")
        return "\(method) /\(normalized)"
    }

    // MARK: - Properties

    private let provider: MoyaProvider<API>

    // MARK: - Init

    public init(provider: MoyaProvider<API> = NetworkProvider.make()) {
        self.provider = provider
    }

    // MARK: - Request

    public func request<T: Decodable>(_ target: API, as type: T.Type) -> AnyPublisher<T, HilingualError> {
        send(target) { data in
            Result { try JSONDecoder().decode(T.self, from: data) }
                .mapError { error in
                    .decoding(error as? DecodingError
                              ?? .dataCorrupted(.init(codingPath: [], debugDescription: "\(error)")))
                }
        }
    }

    public func requestPlain(_ target: API) -> AnyPublisher<Void, HilingualError> {
        send(target) { _ in .success(()) }
    }

    private func send<T>(_ target: API,
                         map: @escaping (Data) -> Result<T, NetworkError>) -> AnyPublisher<T, HilingualError> {
        #if DEBUG
        if let forced = NetworkDebug.forcedError(for: target.path) {
            return Fail<T, HilingualError>(error: forced).eraseToAnyPublisher()
        }
        #endif
        return Future<T, NetworkError> { [weak self] promise in
            self?.provider.request(target) { result in
                promise(Self.classify(result).flatMap(map))
            }
        }
        .handleEvents(receiveCompletion: { completion in
            if case .failure(let error) = completion {
                ErrorReporter.report(
                    error,
                    at: Self.reportTarget(method: target.method.rawValue, path: target.path),
                    info: ["path": target.path]
                )
            }
        })
        .mapError { $0.toHilingualError() }
        .eraseToAnyPublisher()
    }
}
