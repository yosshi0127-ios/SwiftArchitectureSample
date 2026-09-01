//
//  DependencyValues+FrameSource.swift
//  SwiftArchitectureSample
//

import Dependencies

// 解析対象フレームの供給元。
// live=画像を合成する実装（実運用ではカメラ実装に差し替える。変更はこの1行）
// preview=画像すら作らない Stub / test=未実装（上書き忘れ検知）
private enum FrameSourceKey: DependencyKey {
    static let liveValue: any FrameSource = SyntheticFrameSource()
    static let previewValue: any FrameSource = StubFrameSource()
    static let testValue: any FrameSource = UnimplementedFrameSource()
}

extension DependencyValues {
    var frameSource: any FrameSource {
        get { self[FrameSourceKey.self] } set { self[FrameSourceKey.self] = newValue }
    }
}
