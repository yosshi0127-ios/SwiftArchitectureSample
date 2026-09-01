//
//  VisionOCRService.swift
//  SwiftArchitectureSample
//

import Foundation
import Vision

/// Vision の文字認識でフレーム内の文字列を読む（オンデバイス）。
struct VisionOCRService: OCRService {
    func recognizeText(in frame: CapturedFrame) async throws -> [RecognizedText] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["ja-JP", "en-US"]
        let handler = VNImageRequestHandler(data: frame.imageData, options: [:])
        try handler.perform([request])

        return (request.results ?? []).compactMap { observation in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            return RecognizedText(text: candidate.string, confidence: Double(candidate.confidence))
        }
    }
}
