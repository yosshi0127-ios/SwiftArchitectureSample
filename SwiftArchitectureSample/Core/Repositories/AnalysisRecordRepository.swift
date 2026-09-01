//
//  AnalysisRecordRepository.swift
//  SwiftArchitectureSample
//

import Foundation

/// 記録の永続化（エンティティの出し入れ）。
protocol AnalysisRecordRepository: Sendable {
    func save(_ record: AnalysisRecord) async throws
    func loadAll() async throws -> [AnalysisRecord]
}
