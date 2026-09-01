//
//  StubOCRService.swift
//  SwiftArchitectureSample
//

import Foundation

/// 固定の抽出結果を返す Stub
struct StubOCRService: OCRService {
    let result: [RecognizedText]
    init(returning result: [RecognizedText] = []) { self.result = result }
    func recognizeText(in frame: CapturedFrame) async throws -> [RecognizedText] { result }
}
