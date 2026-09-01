//
//  HandleAssessmentUseCase.swift
//  SwiftArchitectureSample
//

import Dependencies
import Foundation

/// `Assessment`（分類）→ 対応の実行。**分類はしない**（それは Policy の仕事）。
///
/// 対応方針と失敗の扱い（＝この UseCase の設計の中身）:
/// 1. medium … 画面に出すだけ。記録は残さない
/// 2. high   … メディアを送信し、記録を保存する
///    - 送信の失敗は握る（best-effort）。`.pendingUpload` として**記録は落とさない**
///    - 記録の保存の失敗は握らない（throw して呼び出し側に伝える）
struct HandleAssessmentUseCase: Sendable {
    @Dependency(\.media) private var media
    @Dependency(\.records) private var records

    func callAsFunction(_ assessment: Assessment, frame: CapturedFrame) async throws {
        guard assessment.severity == .high else { return }

        let record = AnalysisRecord(id: UUID(),
                                    severity: .high,
                                    occurredAt: frame.capturedAt,
                                    media: await mediaState(for: frame))
        try await records.save(record)
    }

    /// 送信できたら `.uploaded`、失敗したら `.pendingUpload`（記録は残す）。
    private func mediaState(for frame: CapturedFrame) async -> AnalysisRecord.MediaState {
        do {
            return .uploaded(try await media.upload(frame))
        } catch {
            return .pendingUpload
        }
    }
}
