//
//  SeverityRules.swift
//  SwiftArchitectureSample
//

import Foundation

/// `SeverityPolicy` が使う分類基準。マジックナンバーと語彙をここに集約する。
///
/// 将来サーバ設定から差し替える場合も、変更は Policy の内側に閉じる。
struct SeverityRules: Sendable {
    /// この確度未満の読み取りは誤読とみなし、判定に使わない
    let minimumConfidence: Double
    /// 含まれていたら high（小文字で保持する）
    let restrictedKeywords: Set<String>
    /// 含まれていたら medium（小文字で保持する）
    let cautionKeywords: Set<String>

    static let standard = SeverityRules(
        minimumConfidence: 0.5,
        restrictedKeywords: ["confidential", "社外秘"],
        cautionKeywords: ["draft", "社内限"]
    )

    /// テキストが指定の語のいずれかを含むか（英字は大文字小文字を無視）。
    func contains(anyOf keywords: Set<String>, in text: String) -> Bool {
        let lowered = text.lowercased()
        return keywords.contains { lowered.contains($0) }
    }
}
