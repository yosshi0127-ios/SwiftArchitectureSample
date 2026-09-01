//
//  DependencyValues+Media.swift
//  SwiftArchitectureSample
//

import Dependencies

// メディアの送信。high 判定時のみ使う。preview=Stub でネットワークに触れない。
private enum MediaUploaderKey: DependencyKey {
    static let liveValue: any MediaUploader = RemoteMediaUploader()
    static let previewValue: any MediaUploader = StubMediaUploader()
    static let testValue: any MediaUploader = UnimplementedMediaUploader()
}

extension DependencyValues {
    var media: any MediaUploader {
        get { self[MediaUploaderKey.self] } set { self[MediaUploaderKey.self] = newValue }
    }
}
