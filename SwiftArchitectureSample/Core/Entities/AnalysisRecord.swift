//
//  AnalysisRecord.swift
//  SwiftArchitectureSample
//

import Foundation

/// 保存対象のエンティティ。「解析して対応した」1件分の記録。
struct AnalysisRecord: Sendable, Identifiable, Equatable {
    /// 添付メディアの状態。送信できたかどうかを記録に残す
    /// （`pendingUpload` を「送信済み」と畳み込まないことで、再送を後から設計できる）。
    enum MediaState: Sendable, Equatable {
        case uploaded(URL)   // 送信完了
        case pendingUpload   // 送信に失敗。記録だけ残した（再送は後続の常駐処理の責務）
    }

    let id: UUID
    let severity: Severity
    let occurredAt: Date
    let media: MediaState
}
