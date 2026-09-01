//
//  SyntheticFrameSource.swift
//  SwiftArchitectureSample
//

import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// 解析対象フレームを合成して供給する（サンプルの live 実装）。
///
/// CoreGraphics + CoreText で「読み取れるテキストを含む画像」を描き、JPEG にエンコードして返す。
/// 実機・シミュレータのどちらでも同じ結果になるので、パイプラインを通しで動かす入力として使える。
/// 実運用ではカメラ実装（AVFoundation）に差し替える。
struct SyntheticFrameSource: FrameSource {
    enum RenderError: Error {
        case contextUnavailable
        case encodingFailed
    }

    /// 画像に描き込む文字列。既定値は `SeverityRules.standard` の制限語を含む
    /// ＝ 解析すると high に分類される（サンプルとして対応の実行まで通したいため）。
    let text: String
    let size: CGSize

    init(text: String = "CONFIDENTIAL", size: CGSize = CGSize(width: 640, height: 360)) {
        self.text = text
        self.size = size
    }

    func next() async throws -> CapturedFrame {
        CapturedFrame(id: UUID(), capturedAt: Date(), imageData: try render())
    }

    /// 1関数の中で描画からエンコードまで完結させる（CG/CT の値が隔離境界を越えない）。
    private func render() throws -> Data {
        let width = Int(size.width)
        let height = Int(size.height)
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw RenderError.contextUnavailable
        }

        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(origin: .zero, size: size))

        let font = CTFontCreateWithName("Helvetica-Bold" as CFString, size.height * 0.18, nil)
        let attributed = NSAttributedString(string: text, attributes: [
            .init(kCTFontAttributeName as String): font,
            .init(kCTForegroundColorAttributeName as String): CGColor(gray: 0, alpha: 1)
        ])
        let line = CTLineCreateWithAttributedString(attributed)
        context.textPosition = CGPoint(x: size.width * 0.06, y: size.height * 0.42)
        CTLineDraw(line, context)

        guard let image = context.makeImage() else { throw RenderError.encodingFailed }
        let buffer = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            buffer, UTType.jpeg.identifier as CFString, 1, nil
        ) else {
            throw RenderError.encodingFailed
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw RenderError.encodingFailed }
        return buffer as Data
    }
}
