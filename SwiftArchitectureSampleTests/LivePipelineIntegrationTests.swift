//
//  LivePipelineIntegrationTests.swift
//  SwiftArchitectureSampleTests
//

import Foundation
import Testing
@testable import SwiftArchitectureSample

/// live 実装そのものを DI を介さず直接動かし、「サンプルが実際に動く」ことを固定する。
/// ここが落ちたら README の説明が嘘になる、という位置づけのテスト。
struct LivePipelineIntegrationTests {
    @Test("合成フレームは JPEG として生成される")
    func syntheticFrameIsEncoded() async throws {
        let frame = try await SyntheticFrameSource().next()
        #expect(frame.imageData.prefix(2) == Data([0xFF, 0xD8]))   // JPEG の SOI マーカー
    }

    @Test("合成フレームの文字を Vision が実際に読み、Policy が high に分類する")
    func syntheticFrameIsClassifiedHigh() async throws {
        let frame = try await SyntheticFrameSource().next()

        let texts = try await VisionOCRService().recognizeText(in: frame)
        #expect(texts.contains { $0.text.lowercased().contains("confidential") })

        #expect(SeverityPolicy().assess(texts: texts).severity == .high)
    }

    @Test("送信先が未設定なら送信は .notConfigured で失敗する（= 記録は .pendingUpload になる）")
    func uploaderIsNotConfigured() async throws {
        let frame = try await SyntheticFrameSource().next()
        await #expect(throws: RemoteMediaUploader.UploadError.notConfigured) {
            _ = try await RemoteMediaUploader(endpoint: nil).upload(frame)
        }
    }
}
