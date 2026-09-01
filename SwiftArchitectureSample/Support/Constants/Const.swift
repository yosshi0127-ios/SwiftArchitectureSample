//
//  Const.swift
//  SwiftArchitectureSample
//

import Foundation

/// localize 不要な定数（識別子・キー名・エンドポイントなど）。ユーザー向け文字列はここに書かない。
enum Const {
    /// メディア送信先。**サンプルでは未設定（nil）**。
    /// そのため送信は必ず失敗し、「送信失敗 → 記録は `.pendingUpload` で残す」経路が動く。
    static let uploadEndpoint: URL? = nil
}
