//
//  StubFrameSource.swift
//  SwiftArchitectureSample
//

import Foundation

/// Preview/テスト用：固定の1枚を返す安全な入力源（画像の合成すら行わない）。
struct StubFrameSource: FrameSource {
    func next() async throws -> CapturedFrame {
        CapturedFrame(id: UUID(), capturedAt: Date(), imageData: Data())
    }
}
