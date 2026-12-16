//
//  ErrorContentPolicy.swift
//  HilingualPresentation
//
//  Created by 성현주 on 6/27/26.
//

import UIKit
import HilingualCore

enum ErrorDisplayForm {
    case fullPage
    case fullPageFeedback
    case modal
    case toast
}

enum ErrorButtonRole {
    case retry
    case goBack
}

private enum FeedbackErrorType {
    case sentenceTooLong
    case specialChar
    case retry
}

struct FullPageErrorSpec {
    let content: FullPageErrorView.Content
    let role: ErrorButtonRole
}

enum ErrorContentPolicy {

    // MARK: - Full Page

    static func fullPage(for error: HilingualError) -> FullPageErrorSpec {
        switch error {
        case .dataNotFound:
            return FullPageErrorSpec(
                content: .init(
                    image: UIImage(resource: .imgErrorIos),
                    title: "정보를 불러오지 못했어요.",
                    subtitle: "이전 화면으로 돌아가 다시 확인 해주세요.",
                    buttonTitle: "이전 페이지로 돌아가기",
                    placement: .belowText,
                    fullWidthButton: false,
                    showsSupportLink: false
                ),
                role: .goBack
            )

        case .network:
            return FullPageErrorSpec(
                content: .init(
                    image: UIImage(resource: .imgNetworkErrorIos),
                    title: "인터넷 연결이 불안정해요.",
                    subtitle: "연결 상태를 확인한 뒤 다시 시도해주세요.",
                    buttonTitle: "다시 시도",
                    placement: .belowText,
                    fullWidthButton: false,
                    showsSupportLink: false
                ),
                role: .retry
            )

        case .server, .unauthorized:
            return FullPageErrorSpec(
                content: .init(
                    image: UIImage(resource: .imgErrorIos),
                    title: "일시적인 오류가 발생해\n내용을 불러오지 못했어요.",
                    subtitle: nil,
                    buttonTitle: "다시 시도",
                    placement: .belowText,
                    fullWidthButton: false,
                    showsSupportLink: false
                ),
                role: .retry
            )
        }
    }

    static func feedbackFullPage(for error: HilingualError) -> FullPageErrorSpec {
        let title = "피드백을 받는 중에\n일시적인 오류가 발생했어요!"
        let image = UIImage(resource: .imgErrorDiaryIos)

        switch feedbackErrorType(for: error) {
        case .sentenceTooLong:
            return FullPageErrorSpec(
                content: .init(
                    image: image,
                    title: title,
                    subtitle: "문장 길이를 줄여서 다시 시도해 주세요.",
                    buttonTitle: "일기 수정하러 가기",
                    placement: .bottom,
                    fullWidthButton: true,
                    showsSupportLink: true
                ),
                role: .goBack
            )

        case .specialChar:
            return FullPageErrorSpec(
                content: .init(
                    image: image,
                    title: title,
                    subtitle: "붙여넣은 내용이 있다면\n직접 입력한 후 다시 시도해 주세요.",
                    buttonTitle: "일기 수정하러 가기",
                    placement: .bottom,
                    fullWidthButton: true,
                    showsSupportLink: true
                ),
                role: .goBack
            )

        case .retry:
            return FullPageErrorSpec(
                content: .init(
                    image: image,
                    title: title,
                    subtitle: "오류가 반복될 경우 고객센터로 문의해 주세요.",
                    buttonTitle: "피드백 다시 요청하기",
                    placement: .bottom,
                    fullWidthButton: true,
                    showsSupportLink: true
                ),
                role: .retry
            )
        }
    }

    private static func feedbackErrorType(for error: HilingualError) -> FeedbackErrorType {
        guard case .server(let code) = error, let code else {
            return .retry
        }
        switch code {
        case 50012: return .sentenceTooLong
        case 50013: return .specialChar
        default: return .retry
        }
    }

    // MARK: - Modal / Toast

    static func modalTitle(for error: HilingualError) -> String {
        "앗! 일시적인 오류가 발생했어요."
    }

    static func toastMessage(for error: HilingualError) -> String {
        switch error {
        case .network:
            return "인터넷 연결이 불안정해요."
        default:
            return "앗! 일시적인 오류가 발생했어요."
        }
    }
}
