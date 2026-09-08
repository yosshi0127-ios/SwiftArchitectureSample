//
//  AnalyzeFrameUseCase.swift
//  SwiftArchitectureSample
//

import Dependencies
import Foundation

/// 入力1枚を「取得 → 読み取り → 分類 → 対応」で1回分回すパイプライン。
///
/// この UseCase が知っているのは**順番だけ**。
/// - 取得と読み取りは Core の protocol 経由（実装が何かは知らない）
/// - 判断は `SeverityPolicy`（純粋・依存ゼロ）
/// - 対応の実行は `HandleAssessmentUseCase`（UseCase から UseCase を呼ぶ合成）
struct AnalyzeFrameUseCase: Sendable {
    @Dependency(\.frameSource) private var frameSource
    @Dependency(\.ocr) private var ocr

    private let policy = SeverityPolicy()
    private let handle = HandleAssessmentUseCase()

    func callAsFunction() async throws -> Assessment {
        let frame = try await frameSource.next()
        let texts = try await ocr.recognizeText(in: frame)
        let assessment = policy.assess(texts: texts)
        try await handle(assessment, frame: frame)
        return assessment
    }
}
