//
//  AppTheme.swift
//  SwiftArchitectureSample
//
//  画面の見た目の共通定義。View に色・数値のリテラルを散らばらせないための1ファイル。
//  規模が増えたら色 / 文字 / スタイルにファイル分割する（分けるまでは1枚で足りる）。
//

import SwiftUI

extension Color {
    static let warningAccent = Color.red
    static let cautionAccent = Color.orange
    static let successAccent = Color.green
    static let brandPrimary = Color.accentColor
}

extension Font {
    static let sectionTitle = Font.headline
    static let badge = Font.caption.bold()
}

enum AppSpacing {
    /// セクション間の余白
    static let section: Double = 16
}

extension View {
    /// 共通のカード装飾
    func card() -> some View {
        padding()
            .background(.regularMaterial, in: .rect(cornerRadius: 12))
    }
}

/// 共通プライマリボタン。`.buttonStyle(.primary)` で使う。
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 44)   // HIG の最小タップ領域
            .background(Color.brandPrimary, in: .capsule)
            .foregroundStyle(.white)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { .init() }
}
