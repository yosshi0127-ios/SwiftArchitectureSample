# SwiftArchitectureSample

小規模 iOS 案件向けアーキテクチャのサンプル実装（**クリーン3層 + swift-dependencies DI**）。
アーキテクチャの全体像は `README.md`、規約の詳細はスキル `architecture-guide` を参照。

## 恒常ルール（違反する変更は入れない）

1. 生の依存（`@Dependency`）を持てるのは **UseCase だけ**
2. State は **UseCase 経由のみ**（生サービス/リポジトリ禁止）。View / RootView は依存ノータッチ
3. `Core/` は **Foundation 以外 import 禁止**（SwiftUI / Dependencies / Infrastructure 不可）。実装の隔離（`@MainActor` 等）を Core の protocol に書かない
4. **分類は Policy、対応の実行は UseCase**（Policy に副作用・I/O を書かない）
5. 依存の追加は3点セット:「Core protocol → Infrastructure 実装 → `App/DI/DependencyValues+<名前>.swift`（liveValue / previewValue / testValue の3値）」
   - `liveValue` には本番実装だけを登録する（Stub / Noop / Unimplemented を live に置かない）

## ビルド / テスト

```bash
xcodebuild build -scheme SwiftArchitectureSample -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4'
xcodebuild test  -scheme SwiftArchitectureSample -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4'
```

- Xcode プロジェクトは repo ルート直下（`SwiftArchitectureSample.xcodeproj`）。`cd` は不要
- 初回ビルドは2分超かかることがある（タイムアウトに注意、バックグラウンド実行推奨）
- SourceKit の diagnostics（`No such module 'Dependencies'` / `Cannot find type`）はインデックス誤検知が多い。真実は xcodebuild の結果

## アーキ規約の機械検査

- 恒常ルール1〜4（+ Features→Infra 具象参照）: `.swiftlint.yml` の custom_rules（スタイルルールは無効）
- 恒常ルール5（DI 3値・1依存1ファイル・Core protocol の登録漏れ・liveValue が本番実装）: `scripts/arch-check.sh`

Swift ファイル編集時は PostToolUse hook で SwiftLint が自動実行される。

**作業手順のセンサー（`.claude/settings.json` の hooks）**。スキルカタログを Claude の記憶に頼らず機械で見る:

- `scripts/skill-sensor.sh`（UserPromptSubmit）: 入力にトリガー語があり、該当スキルをこの文脈（直近の compaction 以降）で読んでいなければ注意を注入する。強制ではない
- `scripts/commit-gate.sh`（PreToolUse / `git commit`）: Swift を変更したのに最後の編集より後に `verify` を読んでいない、View を変更したのに `swiftui-pro` を読んでいない、なら止める。トランスクリプトの Skill 呼び出しで判定するので手動の申告は不要（非常用の抜け道は `GATE_SKIP=1`）

全体検査は repo ルートで:

```bash
swiftlint lint --strict --quiet && scripts/arch-check.sh   # exit 0 以外 = 違反あり
```

同じ2つ + テスト（Unit / UI）は CI（`.github/workflows/ci.yml`）でも回る。

## スキルカタログ（該当する話題では必ず Skill ツールで発火する）

| 話題・トリガー | 使うスキル |
|---|---|
| 機能・画面・サービス・依存を「追加/作成」する | `add-feature` |
| アーキテクチャ / DI / 層構造を「レビュー」する | `review-architecture`（SwiftUI 記述レベルは `swiftui-pro` を併用） |
| 変更を「検証」する・コミット前チェック | `verify`（lint → arch-check → テスト → UI 変更時は Preview 描画確認） |
| 「どこに置く？」「何を入れていい？」「なぜこの設計？」 | `architecture-guide` |
| SwiftUI の書き方・API・モダン化・パフォーマンス | `swiftui-pro`（プラグイン） |
