//
//  WrapUpViewModel.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//

import Combine
import Foundation
import HilingualCore

@MainActor
final class WrapUpViewModel {

    // MARK: - Type

    enum Chapter {
        case intro
        case level
    }

    // MARK: - Properties

    @Published private(set) var currentChapter: Chapter = .intro

    private let diaryCount: Int
    private let nickname: String

    var analyticsFlow: AnalyticsEvent.YearendFlow {
        switch diaryCount {
        case 10...:
            return .a
        case 1...9:
            return .b
        default:
            return .c
        }
    }

    // MARK: - Mock Data

    private let letterCount = 3600
    private let longestStreak = 36
    private let vocabCount = 36
    
    private let writingType: WrapUpPageFourView.Content.WritingType = .nightOwl
    private let averageHour = 22
    private let averageMinute = 40
    private let latestDiaryDate = "2026.12.05"
    private let latestDiaryTime = "11:40 PM"
    private let latestDiaryText = "Today was a meaningful day..."

    // MARK: - Life Cycle

    init(diaryCount: Int, nickname: String) {
        self.diaryCount = diaryCount
        self.nickname = nickname
    }

    // MARK: - Actions

    func startChapter() {
        currentChapter = .level
    }

    // MARK: - Content

    var levelContent: WrapUpPageTwoView.Content {
        let level = WrapUpLevel(diaryCount: diaryCount)

        return WrapUpPageTwoView.Content(
            level: level,
            nickname: nickname
        )
    }

    var pageThreeContent: WrapUpPageThreeView.Content {
        WrapUpPageThreeView.Content(
            diaryCount: diaryCount,
            letterCount: letterCount,
            longestStreak: longestStreak,
            vocabCount: vocabCount,
            nickname: nickname
        )
    }
    
    var pageFourContent: WrapUpPageFourView.Content {
        WrapUpPageFourView.Content(
            writingType: writingType,
            averageHour: averageHour,
            averageMinute: averageMinute,
            latestDiaryDate: latestDiaryDate.toDiaryDisplayDate() ?? latestDiaryDate,
            latestDiaryTime: latestDiaryTime,
            latestDiaryText: latestDiaryText
        )
    }
    
    var pageFiveContent: WrapUpPageFiveView.Content {
        .mock
    }
    
    var pageSixContent: WrapUpPageSixView.Content {
        .mock
    }

    var pageSevenContent: WrapUpPageSevenView.Content {
        WrapUpPageSevenView.Content(
            nickname: nickname,
            hasDiaries: diaryCount > 0
        )
    }
    
    func sealTimeCapsule(_ message: String) async -> Bool {
        true
    }

    func didTapPageSevenPrimary() {}
}
