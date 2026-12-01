//
//  DebugAdTestView.swift
//  HilingualPresentation
//
//  Created by 성현주 on 12/1/26.
//

#if DEBUG
import SwiftUI
import HilingualAds

struct DebugAdTestView: View {

    @State private var statuses: [AdPlacement: FullScreenAdPresenter.Status] = [:]
    @State private var lastResult = "아직 표시한 광고가 없어요"

    var body: some View {
        List {
            ForEach(AdPlacement.fullScreen, id: \.self) { placement in
                Section(placement.rawValue) {
                    LabeledContent("상태", value: label(for: statuses[placement] ?? .idle))
                    Button("미리 불러오기") {
                        FullScreenAdPresenter.shared.preload(placement)
                    }
                    Button("표시하기") {
                        present(placement)
                    }
                }
            }
            Section("마지막 결과") {
                Text(lastResult)
                    .font(.system(.footnote, design: .monospaced))
            }
        }
        .onAppear(perform: refresh)
        .onReceive(NotificationCenter.default.publisher(for: FullScreenAdPresenter.didChange)) { _ in
            refresh()
        }
    }

    private func refresh() {
        statuses = Dictionary(uniqueKeysWithValues: AdPlacement.fullScreen.map {
            ($0, FullScreenAdPresenter.shared.status(of: $0))
        })
    }

    private func present(_ placement: AdPlacement) {
        guard let viewController = UIApplication.shared.topViewController() else { return }
        FullScreenAdPresenter.shared.present(placement, from: viewController) { result in
            switch result {
            case .finished(let rewardEarned):
                lastResult = "\(placement.rawValue): 표시 완료 (보상 \(rewardEarned ? "받음" : "없음"))"
            case .failed(let error):
                lastResult = "\(placement.rawValue): 실패 \(error.stage) / \(error.reason) / \(error.reportSummary)"
            }
        }
    }

    private func label(for status: FullScreenAdPresenter.Status) -> String {
        switch status {
        case .idle: "대기"
        case .loading: "불러오는 중"
        case .ready: "준비됨"
        case .failed(let reason): "실패 (\(reason))"
        }
    }
}
#endif
