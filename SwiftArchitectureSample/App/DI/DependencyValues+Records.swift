//
//  DependencyValues+Records.swift
//  SwiftArchitectureSample
//

import Dependencies

// 記録の永続化・履歴取得。
// preview は見本データを積んだ状態で生成し、履歴のある画面を Preview で確認できるようにする。
private enum AnalysisRecordRepositoryKey: DependencyKey {
    static let liveValue: any AnalysisRecordRepository = InMemoryAnalysisRecordRepository()
    static let previewValue: any AnalysisRecordRepository =
        InMemoryAnalysisRecordRepository(seed: AnalysisRecord.previewSamples)
    static let testValue: any AnalysisRecordRepository = UnimplementedAnalysisRecordRepository()
}

extension DependencyValues {
    var records: any AnalysisRecordRepository {
        get { self[AnalysisRecordRepositoryKey.self] } set { self[AnalysisRecordRepositoryKey.self] = newValue }
    }
}
