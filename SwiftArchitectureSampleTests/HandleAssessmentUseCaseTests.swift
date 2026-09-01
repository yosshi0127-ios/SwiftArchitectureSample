//
//  HandleAssessmentUseCaseTests.swift
//  SwiftArchitectureSampleTests
//

import Dependencies
import Foundation
import Testing
@testable import SwiftArchitectureSample

/// 「対応の実行」のテスト。依存は `withDependencies` でこのスコープ内だけ差し替える。
///
/// 注意: `@Dependency` は**その値を持つ型を生成した時点**の context を捕捉するので、
/// 対象（UseCase）は必ず `operation:` の中で生成する。
struct HandleAssessmentUseCaseTests {
    private let frame = CapturedFrame(id: UUID(), capturedAt: Date(), imageData: Data([0xFF, 0xD8]))
    private func assessment(_ severity: Severity?) -> Assessment {
        Assessment(severity: severity, texts: [RecognizedText(text: "CONFIDENTIAL", confidence: 0.9)])
    }

    @Test("high は送信して記録する（発生時刻と送信先URLが残る）")
    func high() async throws {
        let uploader = SpyMediaUploader()
        let records = SpyAnalysisRecordRepository()

        try await withDependencies {
            $0.media = uploader
            $0.records = records
        } operation: {
            try await HandleAssessmentUseCase()(assessment(.high), frame: frame)
        }

        #expect(await uploader.uploadCount == 1)
        let saved = try #require(await records.saved.first)
        #expect(saved.severity == .high)
        #expect(saved.occurredAt == frame.capturedAt)
        #expect(saved.media == .uploaded(uploader.url))   // 不変の let なので await 不要
    }

    @Test("送信が失敗しても記録は .pendingUpload で残す（best-effort）")
    func uploadFailureKeepsRecord() async throws {
        let records = SpyAnalysisRecordRepository()

        try await withDependencies {
            $0.media = FailingMediaUploader()
            $0.records = records
        } operation: {
            try await HandleAssessmentUseCase()(assessment(.high), frame: frame)
        }

        #expect(await records.saved.map(\.media) == [.pendingUpload])
    }

    @Test("記録の保存が失敗したら throw する（ここは握らない責務）")
    func saveFailurePropagates() async throws {
        await #expect(throws: FailingAnalysisRecordRepository.SaveError.self) {
            try await withDependencies {
                $0.media = FailingMediaUploader()
                $0.records = FailingAnalysisRecordRepository()
            } operation: {
                try await HandleAssessmentUseCase()(assessment(.high), frame: frame)
            }
        }
    }

    @Test("medium は画面に出すだけ（送信も記録もしない）")
    func medium() async throws {
        let records = SpyAnalysisRecordRepository()

        try await withDependencies {
            $0.media = UnimplementedMediaUploader()   // 呼ばれたら fatalError = 呼ばれない証明
            $0.records = records
        } operation: {
            try await HandleAssessmentUseCase()(assessment(.medium), frame: frame)
        }

        #expect(await records.saved.isEmpty)
    }

    @Test("対応不要は副作用ゼロ")
    func benign() async throws {
        try await withDependencies {
            $0.media = UnimplementedMediaUploader()
            $0.records = UnimplementedAnalysisRecordRepository()
        } operation: {
            try await HandleAssessmentUseCase()(assessment(nil), frame: frame)
        }
    }
}
