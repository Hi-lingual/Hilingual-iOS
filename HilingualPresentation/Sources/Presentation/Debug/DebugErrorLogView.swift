//
//  DebugErrorLogView.swift
//  HilingualPresentation
//
//  Created by 성현주 on 11/30/26.
//

#if DEBUG
import SwiftUI
import HilingualCore

struct DebugErrorLogView: View {

    @State private var entries = DebugCrashReporter.shared.entries
    @State private var searchText = ""
    @State private var selectedKind: DebugCrashReporter.Kind?

    private var filteredEntries: [DebugCrashReporter.Entry] {
        entries.filter { entry in
            let matchesSearch = searchText.isEmpty || entry.message.localizedCaseInsensitiveContains(searchText)
            let matchesKind = selectedKind == nil || entry.kind == selectedKind
            return matchesSearch && matchesKind
        }
    }

    var body: some View {
        List(filteredEntries) { entry in
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.date.formatted(date: .omitted, time: .standard))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(entry.kind.rawValue)
                        .font(.caption.bold())
                        .foregroundStyle(entry.kind == .issue ? .red : .secondary)
                }
                Text(entry.message)
                    .font(.footnote)
                    .monospaced()
            }
            .contextMenu {
                Button {
                    UIPasteboard.general.string = entry.message
                } label: {
                    Label("복사", systemImage: "doc.on.doc")
                }
            }
        }
        .overlay {
            if filteredEntries.isEmpty {
                Text("기록된 오류가 없어요")
                    .foregroundStyle(.secondary)
            }
        }
        .searchable(text: $searchText, prompt: "검색")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Menu {
                    Button("전체") { selectedKind = nil }
                    ForEach(DebugCrashReporter.Kind.allCases, id: \.self) { kind in
                        Button(kind.rawValue) { selectedKind = kind }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                Button {
                    DebugCrashReporter.shared.clear()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: DebugCrashReporter.didChange)) { _ in
            entries = DebugCrashReporter.shared.entries
        }
    }

    private var shareText: String {
        filteredEntries
            .map { "[\($0.date.formatted(date: .numeric, time: .standard))] [\($0.kind.rawValue)]\n\($0.message)" }
            .joined(separator: "\n\n")
    }
}
#endif
