//
//  UnimplementedServices.swift
//  SwiftArchitectureSample
//
//  testValue 用の「未実装」実装。テストで上書きし忘れて呼ばれたら fatalError で気づかせる。
//  依存4点ぶんだけを置く（DI に登録した protocol と1対1）。
//

import Foundation

struct UnimplementedFrameSource: FrameSource {
    func next() async throws -> CapturedFrame {
        fatalError("Unimplemented: frameSource.next() — テストは withDependencies で上書きしてください")
    }
}

struct UnimplementedOCRService: OCRService {
    func recognizeText(in frame: CapturedFrame) async throws -> [RecognizedText] {
        fatalError("Unimplemented: ocr.recognizeText()")
    }
}

struct UnimplementedMediaUploader: MediaUploader {
    func upload(_ frame: CapturedFrame) async throws -> URL {
        fatalError("Unimplemented: media.upload()")
    }
}

struct UnimplementedAnalysisRecordRepository: AnalysisRecordRepository {
    func save(_ record: AnalysisRecord) async throws { fatalError("Unimplemented: records.save()") }
    func loadAll() async throws -> [AnalysisRecord] { fatalError("Unimplemented: records.loadAll()") }
}
