//
//  WrapUpMapper.swift
//  HilingualData
//

import Foundation
import HilingualDomain
import HilingualNetwork

extension WrapUpDataDTO {
    func toEntity() throws -> WrapUpEntity {
        guard let diaryType = WrapUpEntity.DiaryType(rawValue: diaryType) else {
            throw NetworkError.decoding
        }
        return WrapUpEntity(
            nickname: nickname,
            diaryType: diaryType,
            numbers: .init(entries: numbers.entries, letters: numbers.letters,
                           longestStreak: numbers.longestStreak, vocab: numbers.vocab),
            writingTime: try writingTime?.toEntity(),
            firstDiary: firstDiary?.toEntity(),
            longestDiary: longestDiary?.toEntity(),
            timeCapsule: .init(isSealed: timeCapsule.isSealed, sealedAt: timeCapsule.sealedAt)
        )
    }
}

extension WrapUpDiaryDTO {
    func toEntity() -> WrapUpEntity.Diary {
        WrapUpEntity.Diary(diaryId: diaryId, writtenDate: writtenDate,
                           originalText: originalText, imageUrl: imageUrl)
    }
}

extension WrapUpWritingTimeDTO {
    func toEntity() throws -> WrapUpEntity.WritingTime {
        guard let timeType = WrapUpEntity.TimeType(rawValue: timeType) else {
            throw NetworkError.decoding
        }
        return WrapUpEntity.WritingTime(
            timeType: timeType,
            averageTime: averageTime,
            latestDiary: .init(diaryId: latestDiary.diaryId, writtenDate: latestDiary.writtenDate,
                               originalText: latestDiary.originalText, imageUrl: latestDiary.imageUrl,
                               savedTime: latestDiary.savedTime)
        )
    }
}
