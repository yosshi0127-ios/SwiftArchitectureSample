//
//  AnalysisRecord+Samples.swift
//  SwiftArchitectureSample
//

import Foundation

/// Preview 用の見本データ。履歴が入った状態の画面を Preview で確認するために使う
/// （`DependencyValues+Records.swift` の previewValue が読み込む）。
extension AnalysisRecord {
    static let previewSamples: [AnalysisRecord] = [
        AnalysisRecord(
            id: UUID(),
            severity: .high,
            occurredAt: Date(timeIntervalSinceNow: -120),
            media: .uploaded(URL(string: "https://example.com/media/1.jpg")!)
        ),
        AnalysisRecord(
            id: UUID(),
            severity: .high,
            occurredAt: Date(timeIntervalSinceNow: -600),
            media: .pendingUpload
        )
    ]
}
