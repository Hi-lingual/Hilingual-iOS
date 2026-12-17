//
//  WrapUpResponseDTO.swift
//  HilingualNetwork
//

import Foundation

public struct WrapUpResponseDTO: Decodable, Sendable {
    public let code: Int
    public let data: WrapUpDataDTO?
    public let message: String?
}

public struct WrapUpDataDTO: Decodable, Sendable {
    public let nickname: String
    public let diaryType: String
    public let numbers: WrapUpNumbersDTO
    public let writingTime: WrapUpWritingTimeDTO?
    public let firstDiary: WrapUpDiaryDTO?
    public let longestDiary: WrapUpDiaryDTO?
    public let timeCapsule: WrapUpTimeCapsuleDTO
}

public struct WrapUpNumbersDTO: Decodable, Sendable {
    public let entries: Int64
    public let letters: Int64
    public let longestStreak: Int
    public let vocab: Int64
}

public struct WrapUpDiaryDTO: Decodable, Sendable {
    public let diaryId: Int64
    public let writtenDate: String
    public let originalText: String
    public let imageUrl: String?
}

public struct WrapUpLatestDiaryDTO: Decodable, Sendable {
    public let diaryId: Int64
    public let writtenDate: String
    public let originalText: String
    public let imageUrl: String?
    public let savedTime: String
}

public struct WrapUpWritingTimeDTO: Decodable, Sendable {
    public let timeType: String
    public let averageTime: String
    public let latestDiary: WrapUpLatestDiaryDTO
}

public struct WrapUpTimeCapsuleDTO: Decodable, Sendable {
    public let isSealed: Bool
    public let sealedAt: String?
}
