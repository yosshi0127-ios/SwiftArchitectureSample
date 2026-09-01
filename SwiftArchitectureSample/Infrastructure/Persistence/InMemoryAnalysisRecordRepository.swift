//
//  InMemoryAnalysisRecordRepository.swift
//  SwiftArchitectureSample
//

import Foundation

/// メモリ内の記録ストア。プロセスを終了すると消える
/// （永続化は実装フェーズで DB / API 実装に差し替える。契約は変えない）。
///
/// `seed` は Preview 用。履歴が入った状態の画面を Preview で確認できるようにするため。
actor InMemoryAnalysisRecordRepository: AnalysisRecordRepository {
    private var storage: [AnalysisRecord]

    init(seed: [AnalysisRecord] = []) { self.storage = seed }

    func save(_ record: AnalysisRecord) async throws {
        storage.append(record)
    }

    func loadAll() async throws -> [AnalysisRecord] {
        storage
    }
}
