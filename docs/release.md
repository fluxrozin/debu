# 配布手順

TestFlightで実機に配り、App Storeに申請するまでの手順。要件は2027-01-01にAppleの公式ページで確認した。申請前に[最新の要件](https://developer.apple.com/news/upcoming-requirements/)を見直す。

## 1. 審査要件の確認結果

| 要件 | 状況 |
|---|---|
| iOS 26 SDK以降でビルド。2027年4月からはiOS 27 SDK以降（[要件](https://developer.apple.com/news/upcoming-requirements/)、[申請案内](https://developer.apple.com/app-store/submitting/)） | 対応済み。CIはXcode 27.2。対応するiOSは18以降のまま |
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
| 画像 | CIの`layout-large`（iPhone 18 Pro Max）から選ぶ |

## 3. TestFlightまでの手順

1. App Group、App ID、App Store Connect用のプロファイル、アプリのレコードを登録する（2027-01-01完了）。
2. リポジトリ名を`irohakari`に変える（2027-01-01完了）。
3. 次のSecretsをGitHubに登録する。値をリポジトリやチャットに書かない。

   | Secret | 内容 |
   |---|---|
   | `APP_PROFILE_BASE64` | `com.irohakari.app`のApp Store Connect用プロファイル（`.mobileprovision`）のBase64 |
   | `DIST_P12_BASE64`、`DIST_P12_PASSWORD` | 配布用証明書（`.p12`）のBase64と、そのパスワード |
   | `ASC_KEY_P8`、`ASC_KEY_ID`、`ASC_ISSUER_ID` | App Store ConnectのAPIキー（`.p8`）の中身、Key ID、Issuer ID |

4. GitHubのActionsで[TestFlight](../.github/workflows/testflight.yml)を新規に実行する。Checkに合格後、`upload`をオフにすると署名と検査まで行う。オンの場合は、`main`で同じコミットの「CI」が成功していることを署名前に確認する。「Check」だけの成功では送信できない。ビルド番号は実行番号（`5`など）で、署名だけでも1つ進む。「Re-run jobs」では番号が変わらないため、送信がオンの再実行は署名前に止まる。
5. App Store ConnectのTestFlightで処理が終わるのを待ち、「内部テスト」のグループに自分とビルドを加える。
6. iPhoneのTestFlightアプリから入れ、次節を確認する。

送信後はActionsの[TestFlight status](../.github/workflows/testflight-status.yml)を`main`で手動実行し、ビルド番号（旧形式の`2.1`も可）を指定できる。プロジェクトの現在の版に絞り、Apple側の処理状況、内部テストの状態、内部グループへの割り当てを照会する。送信用のAPIキーを使って読み取りだけを行い、テスター情報は扱わない。

最初のビルド0.1.0（2.1）を送信し、実機で起動できることを確かめた（2027-01-02）。iOS 27 SDKでビルドした0.1.0（4.2）も、同日に実機で問題なく動いた。次節の各項目は未記録。

TestFlightのビルドは[90日間](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)使える。証明書とプロファイルには期限があり、App IDの機能を変えたときもプロファイルの作り直しと再登録が要る。

## 4. 実機で確認すること

- VoiceOverの読み上げの内容と順序。
- 「視差効果を減らす」を有効にすると、針がすぐに切り替わること。
- 針の動きの滑らかさ、キーボードの操作感。
- ホーム画面でのアイコンの見え方（ライト、ダーク、色合い調整）。
- [テスト計画](test-plan.md)5章の受入条件。

## 5. アイコン

「彩りの弧」は、6色の半円に針と金色のひし形を重ねた切り絵のアイコン。`App/Resources/Assets.xcassets/AppIcon.appiconset` の3枚のPNGを正本とする。ビルド前の生成作業は不要。

差し替えるときは、[Appleのアセットカタログの手引き](https://developer.apple.com/documentation/xcode/configuring-your-app-icon)に沿って、角を丸めず、すべて1024×1024ピクセルで書き出す。

- `light.png`（標準）は生成りの背景に藍色の針。透過なし。
- `dark.png`（ダーク）は背景を透過し、針を生成りにする。
- `tinted.png`（色合い調整用）はダーク版を黒い背景に重ねてグレースケールに変換する。
