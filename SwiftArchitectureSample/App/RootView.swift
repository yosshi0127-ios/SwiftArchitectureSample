//
//  RootView.swift
//  SwiftArchitectureSample
//

import SwiftUI

/// 結線点。依存は UseCase 側が `@Dependency` で取得するため、ここでは何も渡さない。
/// アプリ横断の観測状態（`AppState`）だけをここで所有し、`@Environment` で配る。
struct RootView: View {
    @State private var appState = AppState()

    var body: some View {
        Group {
            switch appState.phase {
            case .launching:
                ProgressView()
            case .ready:
                AnalysisView()
            }
        }
        .environment(appState)
        .task { await appState.bootstrap() }
    }
}
