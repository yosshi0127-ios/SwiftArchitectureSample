//
//  StubMediaUploader.swift
//  SwiftArchitectureSample
//

import Foundation

/// Preview/テスト用：実際には送らず固定 URL を返す（ネットワークに触れない）。
struct StubMediaUploader: MediaUploader {
    func upload(_ frame: CapturedFrame) async throws -> URL {
        URL(string: "https://example.com/stub")!
    }
}
