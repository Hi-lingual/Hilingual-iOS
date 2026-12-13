//
//  WrapUpViewModel.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//

import Combine
import Foundation
import UIKit
import Kingfisher
import HilingualCore
import HilingualDomain

@MainActor
public final class WrapUpViewModel {

    // MARK: - Type
    enum Chapter {
        case intro
        case level
    }

    // MARK: - Properties

    @Published private(set) var currentChapter: Chapter = .intro
    private let wrapUp: WrapUpEntity
    private let useCase: WrapUpUseCase
    private var diaryImages: [String: UIImage] = [:]
    private(set) var isTimeCapsuleSealed: Bool

    // MARK: - Life Cycle

    public init(wrapUp: WrapUpEntity, useCase: WrapUpUseCase) {
        self.wrapUp = wrapUp
        self.useCase = useCase
        self.isTimeCapsuleSealed = wrapUp.timeCapsule.isSealed
    }

    // MARK: - Actions

    public func loadDiaryImages() async {
        let urls = [wrapUp.writingTime?.latestDiary.imageUrl,
                    wrapUp.firstDiary?.imageUrl, wrapUp.longestDiary?.imageUrl]
        for value in Set(urls.compactMap { $0 }) {
            guard let url = URL(string: value) else { continue }
            diaryImages[value] = try? await KingfisherManager.shared.retrieveImage(with: url).image
        }
    }

    var hasDiaries: Bool { wrapUp.numbers.entries > 0 }
    
    var hasDiaryPages: Bool { pageFourContent != nil && pageFiveContent != nil }
    
    var analyticsFlow: AnalyticsEvent.YearendFlow {
        switch wrapUp.numbers.entries {
        case 10...: return .a
        case 1...9: return .b
        default: return .c
        }
    }

    func startChapter() {
        currentChapter = .level
    }

    // MARK: - Content

    var levelContent: WrapUpPageTwoView.Content {
        let level: WrapUpLevel
        switch wrapUp.diaryType {
        case .freshStart: level = .freshStart
        case .justVibing: level = .justVibing
        case .onARoll: level = .onARoll
        case .lockedIn: level = .lockedIn
        case .builtDifferent: level = .builtDifferent
        }
        return .init(level: level, nickname: wrapUp.nickname)
    }

    var pageThreeContent: WrapUpPageThreeView.Content {
        .init(
            diaryCount: Int(clamping: wrapUp.numbers.entries),
            letterCount: Int(clamping: wrapUp.numbers.letters),
            longestStreak: wrapUp.numbers.longestStreak,
            vocabCount: Int(clamping: wrapUp.numbers.vocab),
            nickname: wrapUp.nickname
        )
    }

    var pageFourContent: WrapUpPageFourView.Content? {
        guard let writingTime = wrapUp.writingTime else { return nil }
        let writingType: WrapUpPageFourView.Content.WritingType
        switch writingTime.timeType {
        case .earlyBird: writingType = .earlyBird
        case .daydreamer: writingType = .daydreamer
        case .goldenHour: writingType = .goldenHour
        case .nightOwl: writingType = .nightOwl
        }
        let components = writingTime.averageTime.split(separator: ":").compactMap { Int($0) }
        guard components.count == 2 else { return nil }
        let diary = writingTime.latestDiary
        return .init(
            writingType: writingType,
            averageHour: components[0],
            averageMinute: components[1],
            latestDiaryDate: Self.displayDate(diary.writtenDate),
            latestDiaryTime: Self.displayTime(diary.savedTime),
            latestDiaryText: diary.originalText,
            latestDiaryImage: diary.imageUrl.flatMap { diaryImages[$0] }
        )
    }

    var latestDiaryContent: WrapUpDiaryDetailView.Content? {
        guard let diary = wrapUp.writingTime?.latestDiary else { return nil }
        return .init(
            headerTitle: "Up Late Writing... at \(Self.displayTime(diary.savedTime))",
            date: Self.displayDate(diary.writtenDate),
            imageURL: diary.imageUrl.flatMap(URL.init(string:)),
            text: diary.originalText
        )
    }

    var pageFiveContent: WrapUpPageFiveView.Content? {
        guard let first = wrapUp.firstDiary, let longest = wrapUp.longestDiary else { return nil }
        return .init(
            firstDiary: diaryContent(first),
            longestDiary: diaryContent(longest),
            hasOnlyOneDiary: wrapUp.numbers.entries == 1,
            isSameDiary: first.diaryId == longest.diaryId
        )
    }

    private func diaryContent(_ diary: WrapUpEntity.Diary) -> WrapUpPageFiveView.Content.Diary {
        .init(
            date: Self.displayDate(diary.writtenDate),
            text: diary.originalText,
            image: diary.imageUrl.flatMap { diaryImages[$0] }
        )
    }

    var pageSixContent: WrapUpPageSixView.Content {
        .init(nickname: wrapUp.nickname, isSealed: isTimeCapsuleSealed)
    }

    var pageSevenContent: WrapUpPageSevenView.Content {
        .init(nickname: wrapUp.nickname, hasDiaries: hasDiaries)
    }

    // MARK: - API

    func sealTimeCapsule(_ message: String) async -> Bool {
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              message.count <= 300 else { return false }
        guard !isTimeCapsuleSealed else { return true }
        do {
            try await useCase.sealTimeCapsule(content: message)
            isTimeCapsuleSealed = true
            return true
        } catch {
            return false
        }
    }

    // MARK: - Private Methods

    private static func displayDate(_ value: String) -> String {
        value.replacingOccurrences(of: "-", with: ".").toDiaryDisplayDate() ?? value
    }

    private static func displayTime(_ value: String) -> String {
        let parts = value.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]) else { return value }
        return "\(hour % 12 == 0 ? 12 : hour % 12):\(parts[1]) \(hour < 12 ? "AM" : "PM")"
    }
}
