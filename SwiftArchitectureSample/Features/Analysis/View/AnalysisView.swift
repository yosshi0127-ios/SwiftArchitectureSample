//
//  AnalysisView.swift
//  SwiftArchitectureSample
//

import SwiftUI

/// サンプルの唯一の画面。ボタン1つで
/// 「入力取得 → 読み取り → 分類(Policy) → 対応の実行(UseCase)」を通しで走らせる。
/// View は依存を一切知らない（`AnalysisState` が UseCase 経由で扱う）。
struct AnalysisView: View {
    @State private var state = AnalysisState()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.section) {
                    intro
                    analyzeButton
                    if let assessment = state.latestAssessment {
                        assessmentCard(assessment)
                    }
                    if let message = state.errorMessage {
                        Text(message)
                            .font(.badge)
                            .foregroundStyle(Color.warningAccent)
                    }
                    history
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle("Analysis")
            .task { await state.loadHistory() }
        }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("入力1枚をオンデバイスで解析します")
                .font(.sectionTitle)
            Text("読み取った文字を Policy が分類し、high なら UseCase が送信と記録を実行します。")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var analyzeButton: some View {
        Button {
            Task { await state.analyzeOnce() }
        } label: {
            if state.isAnalyzing {
                ProgressView()
            } else {
                Text("解析する")
            }
        }
        .buttonStyle(.primary)
        .disabled(state.isAnalyzing)
    }

    private func assessmentCard(_ assessment: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("分類結果")
                    .font(.sectionTitle)
                Spacer()
                severityBadge(assessment.severity)
            }
            if assessment.texts.isEmpty {
                Text("読み取れた文字はありません")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(assessment.texts, id: \.self) { recognized in
                    HStack {
                        Text(recognized.text)
                        Spacer()
                        Text(recognized.confidence, format: .number.precision(.fractionLength(2)))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .font(.footnote)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func severityBadge(_ severity: Severity?) -> some View {
        Text(severity?.displayName ?? "対応不要")
            .font(.badge)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(severity.badgeColor, in: .capsule)
            .foregroundStyle(.white)
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("記録（\(state.records.count)件）")
                .font(.sectionTitle)
            if state.records.isEmpty {
                Text("まだありません")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(state.records) { record in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(record.severity.displayName)
                            Spacer()
                            Text(record.occurredAt, format: .dateTime.hour().minute().second())
                                .foregroundStyle(.secondary)
                        }
                        Text(record.media.displayName)
                            .foregroundStyle(.secondary)
                    }
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .card()
                }
            }
        }
    }
}

#Preview {
    AnalysisView()
}
