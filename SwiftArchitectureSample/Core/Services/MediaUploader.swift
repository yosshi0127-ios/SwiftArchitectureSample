//
//  MediaUploader.swift
//  SwiftArchitectureSample
//

import Foundation

/// メディアを送る。読み戻し要件が出たら MediaRepository に拡張する。
protocol MediaUploader: Sendable {
    func upload(_ frame: CapturedFrame) async throws -> URL
}
