//
//  LoadRecordsUseCase.swift
//  SwiftArchitectureSample
//

import Dependencies
import Foundation

/// 保存済みの記録を読み出す。
struct LoadRecordsUseCase: Sendable {
    @Dependency(\.records) private var records

    func callAsFunction() async throws -> [AnalysisRecord] {
        try await records.loadAll()
    }
}
