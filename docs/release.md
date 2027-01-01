# 配布手順

> **現在の方針（2027-01-01）:** 実機への配布はTestFlightに一本化する。次節の方法は、TestFlightでの配布を確かめるまでの暫定とし、確かめたらCIの`archive`ジョブと一緒に廃止する。

## 0. 自分のiPhoneに入れる（無料のApple ID、廃止予定）

CIの`archive`ジョブ（手動実行のみ）が、署名なしのIPAを作る。WindowsのSideloadlyで署名して入れる。実機で動作を確認済み（2027-01-01）。この方法ではHealthKitの権限が付かない。

1. GitHub Actionsの実行結果から`Irohakari-unsigned-ipa`をダウンロードして展開し、`Irohakari.ipa`を取り出す（保存期間14日、GitHubへのログインが必要）。
2. Windowsに[Sideloadly](https://sideloadly.io)を公式サイトから入れる。iTunesが必要な場合は、Microsoft Store版ではなくAppleのサイト版を使う。
3. iPhoneをUSBでつなぎ、iPhone側で「信頼」を選ぶ。iOS 18以上が必要。
4. Sideloadlyに`Irohakari.ipa`を読み込み、Apple IDを入力して開始する。Apple製ではないツールなので、普段とは別のApple IDを勧める。
5. iPhoneの「設定」>「プライバシーとセキュリティ」>「デベロッパモード」を有効にして再起動する。
6. 「設定」>「一般」>「VPNとデバイス管理」で、使ったApple IDを信頼する。

無料のApple IDでは7日で起動できなくなる。同じApple IDで同じIPAを入れ直す（[Sideloadlyの説明](https://sideloadly.io/faq)）。


TestFlightで実機に配り、App Storeに申請するまでの手順。要件は2027-01-01にAppleの公式ページで確認した。申請前に[最新の要件](https://developer.apple.com/news/upcoming-requirements/)を見直す。

## 1. 審査要件の確認結果

| 要件 | 状況 |
|---|---|
| iOS 26 SDK以降でビルド（[要件](https://developer.apple.com/news/upcoming-requirements/)） | 対応済み。CIはXcode 26.6 |
| 2027年4月からiOS 27 SDK以降が必要（[申請案内](https://developer.apple.com/app-store/submitting/)） | 4月以降に申請・更新する場合は、CIのXcodeを27に上げる |
| 健康に関する計算の根拠を明示（[ガイドライン](https://developer.apple.com/app-store/review/guidelines/)1.4.1） | 対応済み。計算式と出典をアプリ内に表示 |
| 医師への相談を促す（同1.4.1） | 対応済み。初回案内と「指標の説明」に記載 |
| アプリ内とApp Store Connectにプライバシーポリシーのリンク（同5.1.1） | アプリ内は対応済み。URLは`https://github.com/fluxrozin/irohakari/blob/main/docs/privacy-policy.md` |
| 独自性と有用性（同4.2、4.3） | 独自のゲージ、2つの基準、体重指標の比較を説明文と画像で示す |
| 不快、配慮に欠ける内容の禁止（同1.1） | アプリ名を改めて対応。次節を参照 |

### アプリ名

「いろはかり」（英語名: Irohakari）とする。旧名「DEBU」には、体型をからかう言葉として審査で不快と判断される懸念があったが、改名でなくなった。説明文と画像には、体型を笑う表現や減量をあおる表現を入れない。

商標は調べていない。App Storeで公開する前に確認する。

## 2. App Store Connectの登録内容（案）

| 項目 | 内容 |
|---|---|
| Bundle ID | `com.irohakari.app`（最初のビルドをアップロードした後は変更できない） |
| App IDの機能 | HealthKit、App Groups（`group.com.irohakari.app`）。変えたときはプロファイルを作り直す |
| カテゴリ | ヘルスケア／フィットネス |
| 価格 | 無料 |
| プライバシー | データの収集なし |
| 暗号化 | 使用しない（Info.plistに設定済み） |
| 年齢制限 | 質問票に回答する。医療・健康の話題に関する質問がある |
| 医療機器の申告 | 欧州経済領域、英国、米国で配る場合に[必要](https://developer.apple.com/help/app-store-connect/manage-app-information/declare-regulated-medical-device-status/)。診断や治療を目的としないため「いいえ」を想定するが、申告者が判断する |
| EUの事業者情報 | EUで配る場合に[申告](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)する |
| サポートURL | `https://github.com/fluxrozin/irohakari/issues` |
| 画像 | CIの`layout-large`（iPhone 17 Pro Max）から選ぶ |

## 3. TestFlightまでの手順

1. App Group、App ID、App Store Connect用のプロファイル、アプリのレコードを登録する（2027-01-01完了）。
2. リポジトリ名を`irohakari`に変える（2027-01-01完了）。
3. 次のSecretsをGitHubに登録する。値をリポジトリやチャットに書かない。

   | Secret | 内容 |
   |---|---|
   | `APP_PROFILE_BASE64` | `com.irohakari.app`のApp Store Connect用プロファイル（`.mobileprovision`）のBase64 |
   | `DIST_P12_BASE64`、`DIST_P12_PASSWORD` | 配布用証明書（`.p12`）のBase64と、そのパスワード |
   | `ASC_KEY_P8`、`ASC_KEY_ID`、`ASC_ISSUER_ID` | App Store ConnectのAPIキー（`.p8`）の中身、Key ID、Issuer ID |

4. GitHubのActionsで[TestFlight](../.github/workflows/testflight.yml)を実行する。`upload`をオフにすると、署名と検査だけを行う。オンにすると、CIが成功した`main`のコミットだけを送信する。ビルド番号は実行番号と試行回数（`3.1`など）になる。
5. App Store ConnectのTestFlightで処理が終わるのを待ち、「内部テスト」のグループに自分とビルドを加える。
6. iPhoneのTestFlightアプリから入れ、次節を確認する。

TestFlightのビルドは[90日間](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)使える。証明書とプロファイルには期限があり、App IDの機能を変えたときもプロファイルの作り直しと再登録が要る。

## 4. 実機で確認すること

- VoiceOverの読み上げの内容と順序。
- 「視差効果を減らす」を有効にすると、針がすぐに切り替わること。
- 針の動きの滑らかさ、キーボードの操作感。
- ホーム画面でのアイコンの見え方（ライト、ダーク、色合い調整）。
- [テスト計画](test-plan.md)5章の受入条件。

## 5. アイコン

`scripts/icon.py`で3種類の画像を作る。色や形を変えるときはスクリプトを直して再実行する。

```bash
python3 scripts/icon.py App/Resources/Assets.xcassets/AppIcon.appiconset
```
