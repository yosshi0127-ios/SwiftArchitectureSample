//
//  SwiftArchitectureSampleApp.swift
//  SwiftArchitectureSample
//

import Foundation
import SwiftUI

@main
struct SwiftArchitectureSampleApp: App {
    /// ユニットテストは**このアプリをホストにして**動く（テストバンドルがアプリのプロセスへ注入される）。
    /// そのままだとアプリ側の `.task`（履歴の読み込みなど）が走り、
    /// テスト文脈で解決される `testValue`(Unimplemented) を踏んでテストホストごと落ちる。
    /// そのためテスト実行時は画面を組み立てない。
    ///
    /// UI テストは別プロセスの runner からアプリを起動するため、この判定には該当しない（通常どおり起動する）。
    private static let isRunningUnitTests = NSClassFromString("XCTestCase") != nil

    var body: some Scene {
        WindowGroup {
            if Self.isRunningUnitTests {
                EmptyView()
            } else {
                RootView()
            }
        }
    }
}
