# SwiftArchitectureSample

小規模 iOS 案件向けの **クリーン3層アーキテクチャ + swift-dependencies による DI** のサンプル実装。

**主題はアーキテクチャで、機能は最小限です。** 全体で 42 ファイル / 1348 行、依存は4点、UseCase は3本しかありません。
「過剰にならない構成」を示すことが目的なので、意図的に足していないものは[最後の節](#意図的に入れていないもの次の一歩)に列挙しています。

| 見せたいこと | どこを見れば分かるか |
|---|---|
| **依存の向きが内側だけを向く**（DIP） | `Core/` は Foundation 以外を import しない。Features は protocol にしか触らず、Infrastructure がそれを実装する |
| **「分類」と「対応の実行」を分けている** | `Core/Policy/SeverityPolicy.swift`（純粋・同期・依存ゼロ）と `Features/Analysis/UseCase/HandleAssessmentUseCase.swift`（副作用の実行） |
| **DI が live / preview / test の3値** | `App/DI/DependencyValues+*.swift`（4ファイル）。Preview は自動で安全実装、テストは差し替え忘れを即検知 |
| **規約を機械で強制している**（レビュー頼みにしない） | `.swiftlint.yml` の custom_rules 6本 + `scripts/arch-check.sh`。層違反・注入点違反・DI 登録漏れで CI が落ちる |

- 言語/環境: Swift 6（strict concurrency）/ iOS 18 / Xcode 26
- DI: [swift-dependencies](https://github.com/pointfreeco/swift-dependencies)（`@Dependency` + `DependencyValues`）
- 設計の選定資料: [docs/architecture-di-selection.html](docs/architecture-di-selection.html)（`open docs/architecture-di-selection.html`）
- CI: [.github/workflows/ci.yml](.github/workflows/ci.yml)（アーキ検査 → SwiftLint → Unit + UI テスト）

```bash
xcodebuild build -scheme SwiftArchitectureSample -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4'
xcodebuild test  -scheme SwiftArchitectureSample -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4'
```

クローンしてそのまま上のコマンドが通る（scheme は共有済み・外部依存は SwiftPM が解決）。
動作確認: Xcode 26.4.1 / iPhone 16（iOS 18.4）シミュレータで **Unit 22本 + UI 3本すべて green**。

---

## 題材と、実際に動くこと

**オンデバイス画像解析**。入力1枚の文字を読み、Policy が重大度を分類し、UseCase が対応（送信 → 記録）を実行します。

```
入力フレーム ──▶ OCR ──▶ SeverityPolicy（分類）──▶ HandleAssessmentUseCase（対応の実行）
```

シミュレータで起動し「解析する」を押すと、実際に次が起きます（**スタブでの見せかけではありません**）。

1. `SyntheticFrameSource` が「CONFIDENTIAL」と書かれた画像を合成し JPEG にエンコード
2. `VisionOCRService` が Vision で文字を**実際に読む**
3. `SeverityPolicy` が「制限語を含む」と判断して **high** に分類
4. `HandleAssessmentUseCase` が対応を実行 — 送信先が未設定なので送信は失敗 →
   **失敗を握って `.pendingUpload` で記録を保存**（記録は落とさない）
5. 画面に分類結果と記録一覧が出る

| 起動直後 | 「解析する」を2回押した後 |
|---|---|
| <img src="docs/screenshots/01-initial.png" width="300"> | <img src="docs/screenshots/02-analyzed.png" width="300"> |

右の画面が上の1〜5をそのまま映している: `CONFIDENTIAL 1.00`（Vision が実際に読んだ文字と確度）→ 重大度 **高** →
記録は `未送信（送信待ち）`。この流れは UI テスト（`testAnalyzeOnceProducesRecord`）でも固定している。

送信先（`Support/Constants/Const.swift` の `uploadEndpoint`）は**意図的に未設定**です。
未設定のままでも「送信は失敗する。それでも記録は残す」という失敗経路がそのまま動き、それがテストで固定されているところまでがサンプルの範囲です。

---

## コードを読む順（15分で一周できます）

上から順に読むと、**外側（純粋）から外側（実装）へ、最後に画面**という順で一周します。

| # | ファイル | ここで分かること |
|---|---|---|
| 1 | `Core/Entities/` (4ファイル) | 語彙。`CapturedFrame` / `RecognizedText` / `Assessment`(+`Severity`) / `AnalysisRecord`。Foundation しか import していない |
| 2 | `Core/Policy/SeverityPolicy.swift` + `SeverityRules.swift` | **判断のすべて**。入力 → 重大度。依存ゼロ・同期・副作用なしなので、ここだけ読めば分類の全分岐が分かる |
| 3 | `Core/Services/` (3) + `Core/Repositories/` (1) | 外の世界との**契約4本**（入力 / OCR / 送信 / 記録）。実装は書かれていない |
| 4 | `Infrastructure/` (4ファイル) | 契約4本の**実装**。Vision / CoreGraphics / URLSession / メモリ。Core を import しているのではなく Core の protocol に適合しているだけ |
| 5 | `App/DI/DependencyValues+*.swift` (4) | **protocol と実装が出会う唯一の場所**。1依存1ファイル、live / preview / test の3値 |
| 6 | `Features/Analysis/UseCase/AnalyzeFrameUseCase.swift` | 順番だけを持つ層。「取得 → 読み取り → 分類 → 対応」。`@Dependency` が出てくるのは UseCase だけ |
| 7 | `Features/Analysis/UseCase/HandleAssessmentUseCase.swift` | **対応方針と失敗の扱い**。送信失敗は握る／記録の保存失敗は握らない、をコメントと実装で対応させている |
| 8 | `Features/Analysis/State/AnalysisState.swift` | `@MainActor @Observable` の UI 状態。生の依存を持たず UseCase だけを持つ。`init()` は引数ゼロ |
| 9 | `Features/Analysis/View/AnalysisView.swift` | 表示のみ。依存を一切知らない |
| 10 | `App/RootView.swift` + `AppState.swift` | 起動と横断状態。**依存は何も渡していない**（配っているのは観測状態だけ） |

---

## アーキテクチャ

3層 + 合成点(App)。**依存は常に「内側（純粋）」に向く**（依存性逆転 / DIP）。

| 層 | 役割 / 中身 |
|---|---|
| **App**（合成点） | protocol と実装を `DependencyValues` に登録して注入する。protocol と具象が出会う唯一の場所 |
| **Features/Analysis** | `View → State → UseCase`。Core の **protocol にのみ依存**（具象を知らない） |
| **Core**（純粋・Foundation のみ） | Foundation 以外 import しない中心。Entities / Policy / Services(protocol) / Repositories(protocol) |
| **Infrastructure** | Core の protocol を **実装**：Imaging / Vision / Network / Persistence |

**依存の向き:** `Features ──▶ Core ◀── Infrastructure`
Features は Core の protocol に依存し、Infrastructure は Core の protocol を実装する。**両者とも Core（内側・純粋）に向かう＝依存性逆転(DIP)**。App だけが両者を結びつける。

### 責務分割（重要な設計判断）

| 層 | 役割 | 例 |
|---|---|---|
| `Core/Policy` | 入力 → **重大度の「分類」だけ**（純粋・同期・副作用なし・最も手厚くテストする） | `SeverityPolicy.assess(texts:) -> Assessment` |
| `Features/UseCase` | 分類結果 → **「対応」の実行** | `HandleAssessmentUseCase`（送信〔失敗しても握る〕→ 保存〔失敗は throw〕） |
| `Features/State` | `@MainActor @Observable` の **UI 状態**。UseCase を呼ぶだけ | `AnalysisState` |
| `Features/View` | 表示のみ | `AnalysisView` |

「**分類**(Policy)」と「**対応の実行**(UseCase)」を分けるのが肝。Policy は "high かどうか" を返すだけで、"high だから送信する" は持たない。
これにより、判断のテストは依存ゼロの純粋関数テストで済み（22本のうち11本がここ）、副作用のテストだけが差し替えを必要とします。

ViewModel は置いていません。画面状態は `@Observable` な State が持ち、操作は UseCase に委譲します。

### ディレクトリ構成

```
SwiftArchitectureSample/
├─ App/
│  ├─ SwiftArchitectureSampleApp.swift / RootView.swift / AppState.swift
│  └─ DI/DependencyValues+<依存名>.swift       … 依存の登録（依存ごとに1ファイル・DI の中心）
├─ Core/                        … 純粋ドメイン（依存ゼロ・Foundation のみ）
│  ├─ Entities/  Policy/  Services/(protocol)  Repositories/(protocol)
├─ Features/Analysis/           … View / State / UseCase
├─ Infrastructure/              … 実装（Imaging / Vision / Network / Persistence）
└─ Support/                     … Mocks(Stub/Unimplemented) / Theme / Constants / Extensions
```

---

## DI 設計（swift-dependencies）

**レジストリに登録し、UseCase が `@Dependency` で自前取得する。** View も親も依存を触らない（結線コードが不要）。

依存を持てる層のルール:
- **UseCase** … 生のサービス/リポジトリを `@Dependency` で取得する**唯一の場所**
- **State** … 生の依存は持たない。**UseCase 経由のみ**
- **View / Root** … 依存を一切知らない

### 1. 登録：1キーに live / preview / test の3値

依存ごとに `App/DI/DependencyValues+<依存名>.swift` を1ファイルずつ置き（1概念1ファイル）、
各ファイルは「その依存の Key + アクセサ」だけを持つ。

```swift
private enum OCRServiceKey: DependencyKey {
    static let liveValue:    any OCRService = VisionOCRService()          // 本番
    static let previewValue: any OCRService = StubOCRService()            // Preview 安全
    static let testValue:    any OCRService = UnimplementedOCRService()   // 差し替え忘れ検知
}
extension DependencyValues {
    var ocr: any OCRService {
        get { self[OCRServiceKey.self] } set { self[OCRServiceKey.self] = newValue }
    }
}
```

登録済みの依存は**4点だけ**:

| キー | protocol | live 実装 | 役割 |
|---|---|---|---|
| `frameSource` | `FrameSource` | `SyntheticFrameSource` | 入力（実運用ではカメラ実装に差し替え＝**この1行だけ**） |
| `ocr` | `OCRService` | `VisionOCRService` | 文字の読み取り（Vision） |
| `media` | `MediaUploader` | `RemoteMediaUploader` | メディアの送信（未設定なので必ず失敗する） |
| `records` | `AnalysisRecordRepository` | `InMemoryAnalysisRecordRepository` | 記録の保存・取得 |

### 2. 取得：UseCase だけが直接読む（State は UseCase 経由・View はノータッチ）

```swift
// UseCase — 生のサービス/リポジトリを @Dependency で取得する唯一の場所（Sendable な struct）
struct HandleAssessmentUseCase: Sendable {
    @Dependency(\.media)   private var media
    @Dependency(\.records) private var records
    // …
}

// State — 生の依存は持たず、UseCase だけを持つ。init は引数ゼロ
@MainActor @Observable
final class AnalysisState {
    private let analyze = AnalyzeFrameUseCase()
    private let loadRecords = LoadRecordsUseCase()
    init() {}
}

// View / Root は依存を一切知らない。Root が所有・配布するのは横断の観測状態（AppState）だけ＝依存ではない
struct AnalysisView: View { @State private var state = AnalysisState() /* … */ }
struct RootView: View {
    @State private var appState = AppState()
    var body: some View {
        Group {
            switch appState.phase {
            case .launching: ProgressView()
            case .ready: AnalysisView()
            }
        }
        .environment(appState)               // 状態の配布（依存は渡していない）
        .task { await appState.bootstrap() }
    }
}
```

### 3. context 自動判定：Preview / テストは黙って安全実装に切り替わる

`@Dependency` は実行文脈(context)を自動判定し、登録した3値のどれを返すか切り替える。

| 実行文脈 | 解決される値 | 備考 |
|---|---|---|
| アプリ実行 | `liveValue` | 本番実装 |
| Xcode Preview | `previewValue` | `XCODE_RUNNING_FOR_PREVIEWS` を自動検知。`withDependencies` 不要で安全実装が入る |
| テスト | `testValue` | 未実装(`Unimplemented`)＝**差し替え忘れたら即発火**して気づける安全網 |

`liveValue` だけはテストも Preview も踏まないため、静的検査（`arch-check.sh` の (4)）と
`LiveDependenciesSmokeTests`（全 liveValue を解決して型を確認）の2枚で守っている。

### 4. テスト：`withDependencies` で必要な依存だけ差し替える

```swift
try await withDependencies {
    $0.media   = FailingMediaUploader()      // 送信は必ず失敗する
    $0.records = records                     // 保存内容を検証する Spy
} operation: {
    try await HandleAssessmentUseCase()(assessment, frame: frame)   // ← このスコープ内で生成する
}
```

> **注意**: `@Dependency` は「その値を持つ型を生成した時点」の context を捕捉する。
> テストでは対象(UseCase/State)を **`withDependencies { } operation:` の中で生成**すること。
> 差し替えなかった依存は `testValue`(Unimplemented) となり、呼ばれた瞬間に落ちて「差し替え漏れ」を教えてくれる
> （「この経路では送信しない」ことの証明にもこれを使っている）。

### なぜ swift-dependencies を使うか

- 依存点が増えても **結線コードが要らない**（親→子へ手渡しするボイラープレートが消える）。
- `withDependencies` で **テスト差し替えが局所的で楽**。`previewValue` / `testValue` が **Preview の安全性と差し替え漏れ検知を型で担保**。
- トレードオフ: 依存の流れが暗黙（レジストリ経由）になる／登録に get/set のボイラープレートが要る（`@Entry` 相当の短縮はない）／外部依存が増える。
- 撤退コスト: **構造（Core の protocol）は無傷**で、書き換えが必要なのは「登録ファイル + 全 UseCase の取得部 + 全テスト」。

---

## テスト方針

| 対象 | やり方 |
|---|---|
| `Core/Policy`（`SeverityPolicy`） | 依存ゼロの純粋関数 → **そのまま単体テスト**（語彙2段の分類、確度の境界0.5、基準の差し替え）。22本中11本がここ |
| `UseCase` | `withDependencies` で Spy/Failing/Unimplemented に差し替えて検証（送信回数・保存内容・失敗時の分岐・呼ばれないことの証明） |
| 失敗経路 | 送信失敗 → `.pendingUpload` で記録は残す / 記録の保存失敗 → throw、の2本を明示的にテスト |
| live 登録 | `LiveDependenciesSmokeTests` が全 liveValue を解決し、本番実装が入っていることを固定 |
| live 実装の通し | `LivePipelineIntegrationTests` が DI を介さず実物（合成 → Vision → Policy）を走らせる。**README の説明が嘘になったら落ちる**位置づけ |
| 画面込みの通し | UI テストが実アプリで「解析する」を押し、分類結果と `未送信（送信待ち）` の記録が出ることを確認 |

---

## 規約の機械検査

README の規約（依存の向き・注入点・Policy の純粋性など）は、レビュー頼みではなく**機械検査で強制**している。
規約の原本は `CLAUDE.md` の「恒常ルール」5か条（Claude Code が毎セッション読み込む）。

| 検査 | 見ているもの | 実行タイミング |
|---|---|---|
| SwiftLint custom rules（6本・スタイルルールは無効） | 恒常ルール1〜4: Core の純粋性 / `@Dependency` と `import Dependencies` の位置 / Policy の純粋性 / Features→Infra 具象参照 | Claude Code での Swift 編集ごと（PostToolUse hook）+ レビュー・検証時に全体 + CI |
| `scripts/arch-check.sh` | 恒常ルール5: DI 3値の揃い / 1依存1ファイル / Core protocol の登録漏れ / liveValue が本番実装であること | レビュー・検証時（ファイル横断の完全性検査のため、作業途中に鳴らさない設計）+ CI |

```bash
# repo ルートで。この2つで機械検査の全量（exit 0 以外 = 違反あり）
swiftlint lint --strict --quiet && scripts/arch-check.sh
```

CI（[.github/workflows/ci.yml](.github/workflows/ci.yml)）は push / PR ごとに同じ2つ＋テストを回す。
`arch-check.sh` は bash と grep だけで動くので Linux ランナーに置き（層違反を安いジョブで先に落とす）、
SwiftLint とシミュレータテストは macOS ランナーで実行する。

- 機械で見えない意味論（previewValue の整合・コメントと実装の一致など）は `.claude/skills/review-architecture` のレビュー手順が受け持つ
- 検査は regex ベースでありコンパイラ保証ではない（`no_infra_in_features` は具象名リストに依存する）
- 変更後の一気通貫の検証手順（lint → arch-check → テスト → Preview 描画確認）は `.claude/skills/verify`
- 他案件への流用は `PORTING.md`

---

## Claude Code での開発ワークフロー（スキル）

このリポジトリは Claude Code での開発を前提に、定型作業を**スキル**（`.claude/skills/`）として整備している。
該当する話題を依頼すると自動で発火する（対応表は `CLAUDE.md` のスキルカタログ）。明示的に呼ぶ場合は `/スキル名`。

| スキル | 依頼の例 | やること |
|---|---|---|
| `add-feature` | 「◯◯機能を追加して」「新しい依存を登録したい」 | ① Core protocol → ② Infra 実装 → ③ DI 3値 → ④ UseCase → ⑤ State → ⑥ View → ⑦ テスト の定型手順。完了前チェックリスト付き |
| `review-architecture` | 「レビューして」「層違反ないか見て」 | 機械検査 → 意味論チェック → SwiftUI 記述レビュー → 重大度順の報告 |
| `verify` | 「検証して」「コミット前に確認」 | lint → arch-check → テスト →（UI 変更時）Preview 描画確認の一気通貫 |
| `architecture-guide` | 「◯◯はどこに置く？」「なぜこの設計？」 | 設計規約の Q&A リファレンス |

SwiftUI の記述レベルのレビューは `swiftui-pro` プラグインが担う（`.claude/settings.json` の設定で自動解決）。

---

## 意図的に入れていないもの（次の一歩）

サンプルの範囲を「アーキテクチャと DI が読めること」に絞っているため、次は未実装です。
**足さないことを選んだ結果が 42 ファイル / 1348 行** という規模です。

- **常駐処理(Worker)**: 入力を購読し続けてパイプラインを回す層。UseCase（一発呼び切り）とは別概念として、
  `Features/<機能>/Worker/` に `Sendable struct` + `callAsFunction() async` で置き、
  寿命の持ち主（セッション寿命なら `AppState` のフロー / 画面寿命なら View の `.task`）が `Task {}` で保持する想定。
  いまは `AnalyzeFrameUseCase` が「1周分」だけを担っている。
- **永続化の実体**: `records` の live は `InMemoryAnalysisRecordRepository`（プロセス終了で消える）。DB を選定したら差し替える。
  永続データが真実の源になる段で、複数画面への変更通知（Repository が `AsyncStream` を流す形）も同時に決める。
- **退避と再送**: 送信に失敗した記録は `.pendingUpload` のまま。ローカル退避(outbox)と再送は Worker と一緒に設計する。
- **エラーの型分類**: 通信 / API / デコードの分類と置き場（Core に入れるか）が未設計。いまは各 Infrastructure 実装が自分のエラー型を持つ。
- **横断関心**: ロギング・監査・触覚フィードバックなどは入れていない（UseCase から手で呼ぶ形が増えるだけで、構造の説明にならないため）。
- **String Catalog**: ユーザー向け文字列がコード直書き。
- **Preview の状態バリエーション**: `previewValue` は依存ごとに1状態しか持てない（`records` だけ見本データを積んでいる）。
