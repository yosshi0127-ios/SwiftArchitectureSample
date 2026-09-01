//
//  DependencyValues+OCR.swift
//  SwiftArchitectureSample
//

import Dependencies

// フレーム内のテキスト読み取り（Policy が制限語の判定に使う）。
private enum OCRServiceKey: DependencyKey {
    static let liveValue: any OCRService = VisionOCRService()
    static let previewValue: any OCRService = StubOCRService()
    static let testValue: any OCRService = UnimplementedOCRService()
}

extension DependencyValues {
    var ocr: any OCRService {
        get { self[OCRServiceKey.self] } set { self[OCRServiceKey.self] = newValue }
    }
}
