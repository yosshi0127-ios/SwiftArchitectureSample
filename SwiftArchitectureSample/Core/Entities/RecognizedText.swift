//
//  RecognizedText.swift
//  SwiftArchitectureSample
//

import Foundation

/// フレームから読み取れた文字列1件（OCR の出力）。
/// `confidence` は読み取りの確度（0...1）で、Policy は確度の低い読み取りを判定から除く。
struct RecognizedText: Sendable, Hashable {
    let text: String
    let confidence: Double
}
