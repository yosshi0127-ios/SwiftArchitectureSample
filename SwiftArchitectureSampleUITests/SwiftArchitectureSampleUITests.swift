//
//  SwiftArchitectureSampleUITests.swift
//  SwiftArchitectureSampleUITests
//

import XCTest

final class SwiftArchitectureSampleUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// 実アプリ（live 実装）で「解析する」を押すと、分類結果が出て記録が1件増えることを確認する。
    /// 送信先は未設定なので、内部では「送信失敗 → 記録は .pendingUpload で残す」経路が走っている。
    @MainActor
    func testAnalyzeOnceProducesRecord() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["記録（0件）"].waitForExistence(timeout: 10),
                      "起動直後は記録ゼロ件で表示される")

        app.buttons["解析する"].tap()

        XCTAssertTrue(app.staticTexts["分類結果"].waitForExistence(timeout: 20),
                      "解析が完了して分類結果カードが出る")
        XCTAssertTrue(app.staticTexts["記録（1件）"].waitForExistence(timeout: 20),
                      "high に分類され、記録が1件保存される")
        XCTAssertTrue(app.staticTexts["未送信（送信待ち）"].exists,
                      "送信先未設定なので、送信失敗のまま記録が残る")
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
