//
//  RemoteMediaUploader.swift
//  SwiftArchitectureSample
//

import Foundation

/// メディアを HTTP PUT で送る。
///
/// サンプルでは送信先が未設定（`Const.uploadEndpoint == nil`）なので `.notConfigured` を投げる。
/// 呼び出し側（`HandleAssessmentUseCase`）はこの失敗を握って `.pendingUpload` で記録するので、
/// **未設定のままでも「送信失敗 → 記録は残す」の経路がそのまま動く**。
struct RemoteMediaUploader: MediaUploader {
    enum UploadError: Error, Equatable {
        case notConfigured
        case unexpectedStatus(Int)
    }

    let endpoint: URL?

    init(endpoint: URL? = Const.uploadEndpoint) { self.endpoint = endpoint }

    func upload(_ frame: CapturedFrame) async throws -> URL {
        guard let endpoint else { throw UploadError.notConfigured }

        let target = endpoint.appending(path: "\(frame.id.uuidString).jpg")
        var request = URLRequest(url: target)
        request.httpMethod = "PUT"
        request.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")

        let (_, response) = try await URLSession.shared.upload(for: request, from: frame.imageData)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            throw UploadError.unexpectedStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }
        return target
    }
}
