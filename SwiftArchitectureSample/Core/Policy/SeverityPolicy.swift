//
//  SeverityPolicy.swift
//  SwiftArchitectureSample
//

import Foundation

/// 純粋な分類器（依存なし・同期・最重要テスト対象）。
///
/// 入力（読み取れた文字列）→ 重大度(`Severity`)。
/// 「どう対応するか（送る / 記録する）」は持たない＝アプリ層(UseCase)の責務。
struct SeverityPolicy: Sendable {
    let rules: SeverityRules

    init(rules: SeverityRules = .standard) { self.rules = rules }

    func assess(texts: [RecognizedText]) -> Assessment {
        // 確度の低い読み取りは誤読として捨てる。
        let reliable = texts.filter { $0.confidence >= rules.minimumConfidence }

        if reliable.contains(where: { rules.contains(anyOf: rules.restrictedKeywords, in: $0.text) }) {
            return Assessment(severity: .high, texts: texts)
        }
        if reliable.contains(where: { rules.contains(anyOf: rules.cautionKeywords, in: $0.text) }) {
            return Assessment(severity: .medium, texts: texts)
        }
        return Assessment(severity: nil, texts: texts)   // 対応不要
    }
}
