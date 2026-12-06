//
//  WrapUpViewModel.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//


import Combine
import Foundation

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

    // MARK: - Mock Data

    private let letterCount = 3600
    private let longestStreak = 36
    private let vocabCount = 36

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
}
