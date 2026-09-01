//
//  Assessment.swift
//  SwiftArchitectureSample
//

import Foundation

/// 重大度。`SeverityPolicy` が生成する語彙。
/// 「対応不要」は case にせず `Assessment.severity == nil` で表す。
enum Severity: Sendable, Equatable {
    case medium, high
}

/// `SeverityPolicy` による「分類」結果。何をするか（対応）は含まない。
struct Assessment: Sendable, Equatable {
    let severity: Severity?
    /// 判定の根拠として読み取れた文字列（画面に出す用）。
    let texts: [RecognizedText]
}
