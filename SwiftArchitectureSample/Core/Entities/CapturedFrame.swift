//
//  CapturedFrame.swift
//  SwiftArchitectureSample
//

import Foundation

/// 解析対象の1フレーム。
struct CapturedFrame: Sendable, Identifiable {
    let id: UUID
    let capturedAt: Date

    /// エンコード済みの画像データ（JPEG）。
    ///
    /// Core は Foundation 以外を import しないため、`CVPixelBuffer` などの
    /// プラットフォーム型は持たない。ピクセルバッファ → Data の変換は Infrastructure の責務。
    let imageData: Data
}
