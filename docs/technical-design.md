# 技術設計

## 1. 方針

Swift、SwiftUIを採用する。サーバー、ログイン、外部ライブラリはM1では使わない。

計算部分はUIに依存しないSwift Packageに分ける。iOS SDKが不要なので、Linuxでも単体テストできる。最低対応はiOS 18。

```text
App/                    SwiftUIアプリ（要macOS・Xcode）
  Dashboard/            メイン画面、ゲージ、比較、分類一覧
  Settings/             設定、説明
  Resources/            String Catalog、色、PrivacyInfo.xcprivacy
AppTests/               アプリの単体テスト
AppUITests/             画面操作のテスト
DEBU.xcodeproj/         App/とAppTests/のファイルは自動で取り込まれる
scripts/                CI用スクリプト
Packages/BodyMetrics/   計算パッケージ（Foundationのみ）
  Sources/BodyMetrics/
  Tests/BodyMetricsTests/
```

依存は App → BodyMetrics の一方向とする。

| 用途 | 技術 |
|---|---|
| ゲージ | SwiftUIのShape、Path、Canvas |
| アイコン | SF Symbols |
| 多言語化 | String Catalog |
| 設定の保存 | UserDefaults |
| CI | GitHub Actions（macOS、Xcode） |
| 履歴・グラフ（M2） | SwiftData、Swift Charts |
| ヘルスケア連携（M2） | HealthKit |
| 課金（M3候補） | StoreKit 2 |

## 2. 構成要素

| 型 | 責務 |
|---|---|
| `BodyMeasurement` | 正規化した身長cm・体重kgを`Decimal`で保持 |
| `InputValidator` | 文字列を解析し、空・不正・範囲外・有効を返す |
| `UnitConverter` | cm/ft・in、kg/lbの換算 |
| `BMIEngine` | BMIの計算と分類 |
| `ClassificationStandard` | JASSO・WHOの区分表 |
| `WeightReferenceCatalog` | 参照BMIと医学的／非医学的の区分を一元管理 |
| `SpecCalculator` | スペの計算 |
| `GaugeScale` | BMIからゲージ角度への変換、範囲外の判定 |
| `DisplayFormatter` | 丸め、桁数、ロケール |
| `SettingsStore` | 設定と前回入力の保存 |
| `DashboardModel` | 入力を受け取り、画面全体の結果を1つの値として公開 |

`DashboardModel`は入力や設定が変わるたびに全結果をまとめて作り直す。ゲージや各カードは同じ結果を参照するため、表示がずれない。

計算パッケージは区分や指標のIDだけを返し、表示名はアプリ側で翻訳する。

## 3. 計算規則

### 3.1 数値型

身長、体重、境界値、換算係数はすべて`Decimal`とし、文字列または整数から生成する。`Double`は角度など描画だけに使う。

### 3.2 BMIと分類

```text
BMI = weightKg × 10000 / heightCm²
下限以上の判定: weightKg × 10000 >= 境界値 × heightCm²
```

表示用BMIは除算で求める。分類は除算を避けた比較式で判定し、割り切れない値の影響を受けないようにする。

| ID | 下限（含む） | 上限（含まない） | JASSO | WHO |
|---|---:|---:|---|---|
| B0 | なし | 16.0 | 低体重 | 重度の低体重 |
| B1 | 16.0 | 17.0 | 低体重 | 中等度の低体重 |
| B2 | 17.0 | 18.5 | 低体重 | 軽度の低体重 |
| B3 | 18.5 | 25.0 | 普通体重 | 普通体重 |
| B4 | 25.0 | 30.0 | 肥満1度 | 過体重 |
| B5 | 30.0 | 35.0 | 肥満2度 | 肥満1度 |
| B6 | 35.0 | 40.0 | 肥満3度 | 肥満2度 |
| B7 | 40.0 | なし | 肥満4度 | 肥満3度 |

JASSOではB0〜B2を1区分として一覧とゲージに表示する。

### 3.3 表示の丸め

- 小数1桁の四捨五入。書式化APIの既定値に頼らず、丸め方式を明示する。
- BMIを1桁に丸めた値が別の帯（B0〜B7）に入る場合は、小数2桁で切り捨てる。例: 24.96 → 24.96、24.996 → 24.99。
- 判定には選択中の基準ではなくB0〜B7を使い、基準の切替で桁数が変わらないようにする。

### 3.4 参考体重とスペ

```text
参考体重kg = 参照BMI × heightCm² / 10000
スペ = truncateTowardZero(heightCm - weightKg)
```

スペは負数でもゼロ方向に切り捨て、`-0`は`0`と表示する。

### 3.5 単位

- 1 in = 2.54 cm、1 ft = 12 in、1 lb = 0.45359237 kg。
- 正規化値は、ユーザーが値を編集したときだけ更新する。単位の切替、フォーカスの移動、再描画では更新しない。
- ftは整数、inは0以上12未満で小数1桁。表示の丸めで12.0inになる場合は1ft繰り上げる。

## 4. 入力状態

| 状態 | 条件 | 結果表示 |
|---|---|---|
| 空 | 身長または体重が未入力 | `—`。入力を促す |
| 不正 | 数値として解釈できない | `—`。該当欄にエラー |
| 範囲外 | D-03の範囲外（ゼロ・負数を含む） | `—`。編集終了後に有効範囲を表示 |
| 有効 | 両方が範囲内 | 全結果を表示 |

入力途中の値でエラーを点滅させないよう、範囲外の文言は編集終了後に出す。範囲は換算後のcm・kgで判定する。小数点はロケールに従い、日本語入力の全角数字も受け付ける。

## 5. 保存

| 項目 | 初期値 |
|---|---|
| 最後の有効な身長・体重 | なし |
| 身長・体重の単位 | 端末の地域設定に従う |
| 自分のベスト体重（kg） | なし |
| 分類基準 | 日本語ならJASSO、それ以外はWHO |
| 外観 | システム |
| 美容関連指標の表示 | 表示 |
| 対象範囲の案内を確認済みか | 未確認 |

保存先は`UserDefaults`。`Decimal`はロケールに依存しない文字列で保存する。リセットは身長・体重だけを消し、自分のベスト体重と設定は残す。

言語はiOSのアプリ別言語設定を使い、設定画面から誘導する。独自の言語切替は実装しない。

## 6. プライバシー

- M1の身長・体重は端末内だけで処理し、外部送信、解析SDK、広告SDKは入れない。
- ログに身長・体重を出力しない。
- `UserDefaults`の使用理由をプライバシーマニフェストに記載する。
- 端末のバックアップには設定と前回入力が含まれうる。プライバシーポリシーに明記する。

## 7. M2以降への備え

- 履歴の読み書きは`HistoryRepository`、HealthKitの権限と入出力は`HealthKitService`にまとめる。
- 履歴はSwiftDataに保存し、前回入力とは別に管理する。試算を自動で履歴に加えない。
- HealthKit由来のデータをiCloudに保存しない前提とし、着手時にAppleの最新規定を確認する。
- M1には履歴やHealthKitの空実装を置かない。
