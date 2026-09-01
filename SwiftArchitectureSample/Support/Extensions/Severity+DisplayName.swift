//
//  Severity+DisplayName.swift
//  SwiftArchitectureSample
//

import SwiftUI

/// ユーザー向け表示（presentation 層の関心事なので Core には置かない）。
extension Severity {
    var displayName: String {
        switch self {
        case .medium: "中"
        case .high: "高"
        }
    }
}

extension Optional<Severity> {
    /// 重大度バッジの色。「対応不要」も含めて1か所で決める。
    var badgeColor: Color {
        switch self {
        case .none: Color.successAccent
        case .medium: Color.cautionAccent
        case .high: Color.warningAccent
        }
    }
}

extension AnalysisRecord.MediaState {
    var displayName: String {
        switch self {
        case .uploaded: "送信済み"
        case .pendingUpload: "未送信（送信待ち）"
        }
    }
}
