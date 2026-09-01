//
//  SeverityPolicyTests.swift
//  SwiftArchitectureSampleTests
//

import Foundation
import Testing
@testable import SwiftArchitectureSample

/// Policy は依存ゼロの純粋関数なので、そのまま単体テストできる（差し替え不要）。
/// このサンプルで**最も手厚くテストする対象**がここ。
struct SeverityPolicyTests {
    let policy = SeverityPolicy()

    private func text(_ string: String, _ confidence: Double = 0.9) -> RecognizedText {
        RecognizedText(text: string, confidence: confidence)
    }

    // MARK: - 語彙による分類

    @Test("読み取りゼロは対応不要") func empty() {
        #expect(policy.assess(texts: []).severity == nil)
    }
    @Test("制限語を含めば high") func restricted() {
        #expect(policy.assess(texts: [text("CONFIDENTIAL")]).severity == .high)
    }
    @Test("注意語を含めば medium") func caution() {
        #expect(policy.assess(texts: [text("DRAFT")]).severity == .medium)
    }
    @Test("どちらも含まなければ対応不要") func plain() {
        #expect(policy.assess(texts: [text("good morning")]).severity == nil)
    }
    @Test("制限語と注意語が両方あれば high が勝つ") func restrictedWins() {
        #expect(policy.assess(texts: [text("draft"), text("社外秘")]).severity == .high)
    }
    @Test("英字の判定は大文字小文字を無視する") func caseInsensitive() {
        #expect(policy.assess(texts: [text("Confidential Report")]).severity == .high)
    }
    @Test("語は部分一致で拾う") func partialMatch() {
        #expect(policy.assess(texts: [text("この資料は社外秘です")]).severity == .high)
    }

    // MARK: - 読み取り確度による除外（境界値）

    @Test("確度が基準未満の読み取りは判定に使わない") func lowConfidenceIsIgnored() {
        #expect(policy.assess(texts: [text("CONFIDENTIAL", 0.49)]).severity == nil)
    }
    @Test("境界0.5は判定に使う") func boundaryConfidence() {
        #expect(policy.assess(texts: [text("CONFIDENTIAL", 0.5)]).severity == .high)
    }

    // MARK: - 根拠と基準の差し替え

    @Test("分類結果には読み取った文字が根拠として残る") func keepsTexts() {
        #expect(policy.assess(texts: [text("CONFIDENTIAL")]).texts.count == 1)
    }
    @Test("基準を差し替えれば同じ入力でも分類が変わる") func rulesAreInjectable() {
        let lenient = SeverityPolicy(rules: SeverityRules(
            minimumConfidence: 0.5, restrictedKeywords: [], cautionKeywords: ["confidential"]
        ))
        #expect(lenient.assess(texts: [text("CONFIDENTIAL")]).severity == .medium)
    }
}
