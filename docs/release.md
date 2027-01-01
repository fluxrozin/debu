# 配布手順

> **現在の方針（2027-01-01）:** Apple Developer Programには登録しない。そのためTestFlightとApp Storeでは配布しない。自分のiPhoneには、次節の方法で入れる。2節以降の登録と申請の内容は、方針を変えるときのために残す。

## 0. 自分のiPhoneに入れる（無料のApple ID）

CIの`archive`ジョブ（手動実行のみ）が、署名なしのIPAを作る。WindowsのSideloadlyで署名して入れる。実機で動作を確認済み（2027-01-01）。この方法ではHealthKitの権限が付かない。

1. GitHub Actionsの実行結果から`DEBU-unsigned-ipa`をダウンロードして展開し、`DEBU.ipa`を取り出す（保存期間14日、GitHubへのログインが必要）。
2. Windowsに[Sideloadly](https://sideloadly.io)を公式サイトから入れる。iTunesが必要な場合は、Microsoft Store版ではなくAppleのサイト版を使う。
3. iPhoneをUSBでつなぎ、iPhone側で「信頼」を選ぶ。iOS 18以上が必要。
4. Sideloadlyに`DEBU.ipa`を読み込み、Apple IDを入力して開始する。Apple製ではないツールなので、普段とは別のApple IDを勧める。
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
| アプリ内とApp Store Connectにプライバシーポリシーのリンク（同5.1.1） | アプリ内は対応済み。URLは`https://github.com/fluxrozin/debu/blob/main/docs/privacy-policy.md` |
| 独自性と有用性（同4.2、4.3） | 独自のゲージ、2つの基準、体重指標の比較を説明文と画像で示す |
| 不快、配慮に欠ける内容の禁止（同1.1） | **懸念あり。** 次節を参照 |

### アプリ名「DEBU」

体型をからかう言葉なので、審査で不快と判断されるおそれがある。体型への言及を名指しで禁じる条文はなく、結果は審査担当者の判断による。そのまま申請する場合は次のようにする。

- 説明文と画像に、体型を笑う表現や減量をあおる表現を入れない。
- 審査メモに、利用者を評価する意図がないことと、分類の出典を書く。
- 却下に備えて代わりの名前を用意する。ホーム画面の名前は`CFBundleDisplayName`で変えられる。

同じ名前が使われていないかは、App Store Connectでの登録時に分かる。

## 2. App Store Connectの登録内容（案）

| 項目 | 内容 |
|---|---|
| Bundle ID | `io.github.fluxrozin.debu`（最初のビルドをアップロードした後は変更できない） |
| カテゴリ | ヘルスケア／フィットネス |
| 価格 | 無料 |
| プライバシー | データの収集なし |
| 暗号化 | 使用しない（Info.plistに設定済み） |
| 年齢制限 | 質問票に回答する。医療・健康の話題に関する質問がある |
| 医療機器の申告 | 欧州経済領域、英国、米国で配る場合に[必要](https://developer.apple.com/help/app-store-connect/manage-app-information/declare-regulated-medical-device-status/)。診断や治療を目的としないため「いいえ」を想定するが、申告者が判断する |
| EUの事業者情報 | EUで配る場合に[申告](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)する |
| サポートURL | `https://github.com/fluxrozin/debu/issues` |
| 画像 | CIの`layout-large`（iPhone 17 Pro Max）から選ぶ |

## 3. TestFlightまでの手順

1. Apple Developer Programに登録する（有料、本人の手続きが必要）。
2. App Store ConnectでBundle IDを登録し、アプリを作成する。
3. App Store ConnectのAPIキーを発行し、GitHubのSecretsに登録する。鍵はリポジトリやチャットに書かない。
4. 署名とアップロードを行うCIを追加する。Macが手元にないため、CIから行う。
5. TestFlightで自分のiPhoneに入れ、次節を確認する。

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
