//
//  FrameSource.swift
//  SwiftArchitectureSample
//

import Foundation

/// 解析対象フレームの供給元（契約）。
///
/// サンプルの live 実装は画像を合成する `SyntheticFrameSource`。
/// 実運用ではカメラ実装（AVFoundation）に差し替えるが、**変更は `App/DI` の登録1行に閉じる**
/// ＝ Features 側は入力源が何かを知らない。
///
/// 連続供給（`AsyncStream<CapturedFrame>`）は常駐処理(Worker)を入れる段で追加する。
/// そのときの契約は「消費側（解析）は生産側より遅い前提＝最新優先・取りこぼし許容」。
protocol FrameSource: Sendable {
    /// 解析対象を1枚取得する。
    func next() async throws -> CapturedFrame
}
