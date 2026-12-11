//
//  WrapUpEntity.swift
//  HilingualDomain
//

import Foundation

public struct WrapUpEntity: Sendable {
    public let nickname: String
    public let diaryType: DiaryType
    public let numbers: Numbers
    public let writingTime: WritingTime?
    public let firstDiary: Diary?
    public let longestDiary: Diary?
    public let timeCapsule: TimeCapsule

    public init(nickname: String, diaryType: DiaryType, numbers: Numbers, writingTime: WritingTime?, firstDiary: Diary?, longestDiary: Diary?, timeCapsule: TimeCapsule) {
        self.nickname = nickname
        self.diaryType = diaryType
        self.numbers = numbers
        self.writingTime = writingTime
        self.firstDiary = firstDiary
        self.longestDiary = longestDiary
        self.timeCapsule = timeCapsule
    }
}

extension WrapUpEntity {
    public struct Numbers: Sendable {
        public let entries: Int64
        public let letters: Int64
        public let longestStreak: Int
        public let vocab: Int64
    
        public init(entries: Int64, letters: Int64, longestStreak: Int, vocab: Int64) {
            self.entries = entries
            self.letters = letters
            self.longestStreak = longestStreak
            self.vocab = vocab
        }
    }

    public struct Diary: Sendable {
        public let diaryId: Int64
        public let writtenDate: String
        public let originalText: String
        public let imageUrl: String?
    
        public init(diaryId: Int64, writtenDate: String, originalText: String, imageUrl: String?) {
            self.diaryId = diaryId
            self.writtenDate = writtenDate
            self.originalText = originalText
            self.imageUrl = imageUrl
        }
    }

    public struct LatestDiary: Sendable {
        public let diaryId: Int64
        public let writtenDate: String
        public let originalText: String
        public let imageUrl: String?
        public let savedTime: String
    
        public init(diaryId: Int64, writtenDate: String, originalText: String, imageUrl: String?, savedTime: String) {
            self.diaryId = diaryId
            self.writtenDate = writtenDate
            self.originalText = originalText
            self.imageUrl = imageUrl
            self.savedTime = savedTime
        }
    }

    public struct WritingTime: Sendable {
        public let timeType: TimeType
        public let averageTime: String
        public let latestDiary: LatestDiary
    
        public init(timeType: TimeType, averageTime: String, latestDiary: LatestDiary) {
            self.timeType = timeType
            self.averageTime = averageTime
            self.latestDiary = latestDiary
        }
    }

    public struct TimeCapsule: Sendable {
        public let isSealed: Bool
        public let sealedAt: String?
    
        public init(isSealed: Bool, sealedAt: String?) {
            self.isSealed = isSealed
            self.sealedAt = sealedAt
        }
    }
    public enum DiaryType: String, Sendable {
        case freshStart = "FRESH_START"
        case justVibing = "JUST_VIBING"
        case onARoll = "ON_A_ROLL"
        case lockedIn = "LOCKED_IN"
        case builtDifferent = "BUILT_DIFFERENT"
    }

    public enum TimeType: String, Sendable {
        case earlyBird = "EARLY_BIRD"
        case daydreamer = "DAYDREAMER"
        case goldenHour = "GOLDEN_HOUR"
        case nightOwl = "NIGHT_OWL"
    }
}
