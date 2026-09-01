//
//  TestDoubles.swift
//  SwiftArchitectureSampleTests
//
//  依存4点ぶんのテストダブル。Spy（呼ばれた内容を記録）と Failing（失敗経路の検証）だけを置く。
//  「呼ばれてはいけない」ことの証明には、アプリ側の `Unimplemented*`（fatalError）をそのまま使う。
//

import Foundation
@testable import SwiftArchitectureSample

// MARK: - Spy

actor SpyMediaUploader: MediaUploader {
    private(set) var uploadCount = 0
    let url: URL
    init(url: URL = URL(string: "https://example.com/uploaded")!) { self.url = url }
    func upload(_ frame: CapturedFrame) async throws -> URL { uploadCount += 1; return url }
}

actor SpyAnalysisRecordRepository: AnalysisRecordRepository {
    private(set) var saved: [AnalysisRecord] = []
    func save(_ record: AnalysisRecord) async throws { saved.append(record) }
    func loadAll() async throws -> [AnalysisRecord] { saved }
}

// MARK: - Failing（失敗経路の検証用）

struct FailingMediaUploader: MediaUploader {
    struct UploadError: Error {}
    func upload(_ frame: CapturedFrame) async throws -> URL { throw UploadError() }
}

actor FailingAnalysisRecordRepository: AnalysisRecordRepository {
    struct SaveError: Error {}
    func save(_ record: AnalysisRecord) async throws { throw SaveError() }
    func loadAll() async throws -> [AnalysisRecord] { throw SaveError() }
}
