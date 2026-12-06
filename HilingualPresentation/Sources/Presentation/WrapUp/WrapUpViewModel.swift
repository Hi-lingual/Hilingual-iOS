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

    // MARK: - Life Cycle

    init(diaryCount: Int, nickname: String) {
        self.diaryCount = diaryCount
        self.nickname = nickname
    }

    // MARK: - Actions

    func startChapter() {
        currentChapter = .level
    }

    var levelContent: WrapUpLevelCardView.Content {
        let level = WrapUpLevel(diaryCount: diaryCount)

        return WrapUpLevelCardView.Content(
            level: level,
            nickname: nickname
        )
    }
}
