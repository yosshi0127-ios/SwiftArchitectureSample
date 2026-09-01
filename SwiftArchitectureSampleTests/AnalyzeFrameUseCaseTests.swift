//
//  AnalyzeFrameUseCaseTests.swift
//  SwiftArchitectureSampleTests
//

import Dependencies
import Foundation
import Testing
@testable import SwiftArchitectureSample

/// 「取得 → 読み取り → 分類 → 対応」を1本に合成した UseCase。
/// 合成しても各段は差し替え可能なまま、という点を検証する。
struct AnalyzeFrameUseCaseTests {
    @Test("制限語が読み取れたら high に分類され、記録まで到達する")
    func runsWholePipeline() async throws {
        let records = SpyAnalysisRecordRepository()

        let assessment = try await withDependencies {
            $0.frameSource = StubFrameSource()
            $0.ocr = StubOCRService(returning: [RecognizedText(text: "CONFIDENTIAL", confidence: 0.95)])
            $0.media = SpyMediaUploader()
            $0.records = records
        } operation: {
            try await AnalyzeFrameUseCase()()
        }

        #expect(assessment.severity == .high)
        #expect(await records.saved.count == 1)
    }

    @Test("対応不要なら送信も記録もされない")
    func benignLeavesNoRecord() async throws {
        let records = SpyAnalysisRecordRepository()

        let assessment = try await withDependencies {
            $0.frameSource = StubFrameSource()
            $0.ocr = StubOCRService(returning: [RecognizedText(text: "hello", confidence: 0.95)])
            $0.media = UnimplementedMediaUploader()   // 呼ばれたら fatalError
            $0.records = records
        } operation: {
            try await AnalyzeFrameUseCase()()
        }

        #expect(assessment.severity == nil)
        #expect(await records.saved.isEmpty)
    }
}
