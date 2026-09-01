//
//  AnalysisState.swift
//  SwiftArchitectureSample
//

import Foundation
import Observation

/// 解析画面の UI 状態。
/// 依存は UseCase 経由のみ（生のサービス/リポジトリは State に持たない）。init は引数ゼロ。
@MainActor
@Observable
final class AnalysisState {
    private(set) var latestAssessment: Assessment?
    private(set) var records: [AnalysisRecord] = []
    private(set) var isAnalyzing = false
    private(set) var errorMessage: String?

    private let analyze = AnalyzeFrameUseCase()
    private let loadRecords = LoadRecordsUseCase()

    init() {}

    /// 入力1枚を解析し、分類結果と履歴を更新する。
    func analyzeOnce() async {
        isAnalyzing = true
        errorMessage = nil
        defer { isAnalyzing = false }
        do {
            latestAssessment = try await analyze()
            await loadHistory()
        } catch {
            errorMessage = "解析に失敗しました（\(error)）"
        }
    }

    /// 保存済みの記録を読み直す（新しい順に並べるのは表示の関心事なのでここで行う）。
    func loadHistory() async {
        do {
            records = try await loadRecords().sorted { $0.occurredAt > $1.occurredAt }
        } catch {
            errorMessage = "履歴の読み込みに失敗しました（\(error)）"
        }
    }
}
