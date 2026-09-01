# PORTING — 開発ツール一式を新しい案件に流用する手順

対象: Claude Code 設定（`CLAUDE.md` / `.claude/`）+ アーキ機械検査（`.swiftlint.yml` / `scripts/`）。
前提: 新案件も同じ層レイアウト（`App / Core / Features / Infrastructure / Support`、詳細は `README.md`）を使うこと。
**機械検査の契約は「層ディレクトリ名」であり、プロジェクト名には依存しない**。レイアウトが同じなら検査はほぼ無修正で動く。

## 1. コピーするもの

| ファイル | 移植時の修正 |
|---|---|
| `.claude/settings.json` | **なし**（hook は `$CLAUDE_PROJECT_DIR` ベースで固有名ゼロ。swiftui-pro プラグイン設定ごと持っていく） |
| `.claude/skills/`（add-feature / architecture-guide / review-architecture / verify） | **なし**（固有名ゼロ。scheme 等は CLAUDE.md 参照の作り）。例示の読み替えのみ（§3） |
| `.swiftlint.yml` | 1点だけ（§3） |
| `scripts/arch-check.sh` | `APP` 変数1つ（§3） |
| `.github/workflows/ci.yml` | scheme / destination の2か所（§3）。ジョブ構成（Linux で arch-check → macOS で lint + test）はそのまま |
| `CLAUDE.md` | 固有なのは**ヘッダのプロジェクト説明とビルドコマンドの scheme / destination だけ**。恒常ルール・機械検査・スキルカタログの節はそのまま流用（§3） |

コピーしないもの: `README.md`（このリポジトリのアーキ解説。新案件では層レイアウトの節を参考に書き直す）、
`SwiftArchitectureSample/`（サンプル実装そのもの）。

## 2. 前提ツール

- `swiftlint` と `jq`（PostToolUse hook が使う。無い環境では hook は静かにスキップされる）
- swiftui-pro プラグイン（`settings.json` の marketplace 設定で自動解決）

## 3. 差し替えチェックリスト

- [ ] `CLAUDE.md`: プロジェクト説明・ビルドコマンド（scheme / destination / プロジェクトの場所）を新案件の値に
- [ ] `.swiftlint.yml`: `no_infra_in_features` の具象名 regex を作り直す（新案件の Infrastructure 実装名を列挙。以後、Infra 実装を追加するたびに足す運用）
- [ ] `scripts/arch-check.sh`: 先頭の `APP=` を新案件のアプリターゲットパスに
- [ ] `.github/workflows/ci.yml`: `-scheme` / `-destination` を新案件の値に（scheme は `xcshareddata/xcschemes/` に共有しておく。共有していないと CI で解決できない）
- [ ] （任意）スキル内の例示を新案件のドメインに書き換え（「入力→読み取り→分類結果UI」の Preview 物語、`SeverityPolicy`、`VisionOCRService` 等の「例:」表記）。**例示のままでも手順は機能する**ので後回しでよい

## 4. 移植後の動作確認

```bash
swiftlint lint --strict --quiet && scripts/arch-check.sh   # green になること
```

さらに、Core のファイルにわざと `import SwiftUI` を書いて保存し、PostToolUse hook がエラーを返すこと（書いたら戻す）。

## 5. Claude に任せる場合

新案件のリポジトリにファイル一式をコピーした後、Claude Code で:

> PORTING.md に従ってこのプロジェクトに適応して

と指示すれば §3〜4 を代行できる。
