//
//  TimeCapsuleRequestDTO.swift
//  HilingualNetwork
//

import Foundation

public struct TimeCapsuleRequestDTO: Encodable {
    public let content: String

    public init(content: String) {
        self.content = content
    }
}
