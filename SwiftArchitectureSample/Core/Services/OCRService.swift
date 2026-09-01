//
//  OCRService.swift
//  SwiftArchitectureSample
//

import Foundation

/// テキスト抽出。フレームに写っている文字列を読む。
protocol OCRService: Sendable {
    func recognizeText(in frame: CapturedFrame) async throws -> [RecognizedText]
}
