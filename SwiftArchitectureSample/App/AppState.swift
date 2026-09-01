//
//  AppState.swift
//  SwiftArchitectureSample
//

import Foundation
import Observation

/// アプリ全体の観測状態（画面横断）。root(`RootView`) が `@State` で所有し `@Environment` で配る。
///
/// 設計メモ:
/// - 「する」能力は DI（`@Dependency`）、「観る可変状態」がこの `@Observable`。**DependencyValues には入れない**。
/// - 画面スコープの状態は `AnalysisState`、アプリ横断の状態がこの `AppState`。
/// - 入場条件は「phase を遷移させるフローを持つか」。太ってきたら `@Observable` を分割して
///   `.environment` に複数並べる（分割コストが安いのが `.shared` との差）。
/// - 永続値（起動済み/オンボ完了など、起動をまたぐ値）は UseCase 経由でロードして公開する。
@MainActor
@Observable
final class AppState {
    /// 今回の起動プロセスの段階（過去に起動したかを表す永続フラグとは別物）。
    enum Phase {
        case launching
        case ready
    }

    private(set) var phase: Phase = .launching

    // 取得は UseCase 経由（State は生サービス/リポジトリを持たない＝AnalysisState と同じ規約）。用意したら有効化:
    // private let loadInitial = LoadInitialStateUseCase()   // session/settings を読む操作を内包

    init() {}

    /// 起動時の初期化（`RootView` の `.task` から呼ばれる）。
    /// フローは「遷移 + UseCase 呼び出し」の調停に留め、ロジック本体は UseCase に置く。
    func bootstrap() async {
        // TODO: loadInitial() でセッション/永続フラグを読み、完了したら phase = .ready にする。
        phase = .ready
    }
}
