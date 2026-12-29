[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Wiki](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/wiki)

# FancySS ARM Lite 3.7.1 · RT-AC1900P 用互換性修正パッチ R1

**ノードの応答時間は測れるのに、起動時に「代理通道连通性检测失败」と表示され、プラグインが停止する。** 今回調べたルーターでは、SOCKS5 を指定しても、ファームウェア付属の curl が接続先に直接アクセスしていました。インストーラーが機能一覧の `HTTPS-proxy` という表記をもとに、この curl を選んでいたためです。

R1 では、FancySS 専用に静的リンク版の curl を同梱しました。ファームウェア付属の curl には手を加えず、TLS 証明書の検証と起動時の接続チェックも有効のままです。

## 適用前の確認

実機で動作を確認できたのは **ASUS RT-AC1900P（KoolCenter 版 Merlin 386.2_0、Linux 2.6.36.4brcmarm、armv7l）1 台**です。他機種や別のファームウェアでの動作、長期運用時の安定性は未確認です。HND、ARM64、Merlin 380 系にはインストールしないでください。

FancySS を停止し、SSH でルーターに接続して、まず次のコマンドのうち最初の 2 行を実行します。2 行目でポート 23456 が待ち受け中と表示された場合は、ここで中断してください。何も表示されなければ、3 行目を実行します。通信はルーター内で完結します。

```sh
ls -l /koolshare/bin/curl-fancyss
netstat -lnt | grep ':23456 '
env -i /usr/sbin/curl -q -v --socks5-hostname 127.0.0.1:23456 --noproxy '' --connect-timeout 3 --max-time 5 -I https://127.0.0.1:2/
```

**最初の `Trying` 行のポート番号**を確認してください。どちらの場合も「接続拒否」と表示されることがあります。

| ポート | 判定 |
|---|---|
| 2 | 接続先に直接アクセスしています。1 行目のリンク先が `/usr/sbin/curl` なら、今回の症状と一致します。 |
| 23456 | 指定したプロキシへの接続を試みています。今回の症状は再現していません。パッチを適用する前に、ノードの設定や起動ログを確認してください。 |

## ダウンロードとファイルの確認

1. GitHub にログインし、[Build R1](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/actions/workflows/build.yml) を開きます。緑のチェックが付いた実行履歴を選び、**Artifacts** 欄の **R1** をダウンロードします。
2. 外側の ZIP だけを展開します。中の **`fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz`** は展開せずに使います。保存期間が過ぎている場合は、下記の手順でパッケージを作成できます。
3. **tar.gz** の SHA-256 を確認します。Windows では、ファイルを保存したフォルダーで PowerShell を開き、`Get-FileHash .\fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz -Algorithm SHA256` を実行します。次の値と一致しない場合はインストールを中止してください。

```text
986eb80051561a1341c737d77de8c53f8abf4985792f0b7e872c44ee66e11acc
```

## インストールと動作確認

1. FancySS の設定をエクスポートし、手元に保管します。復元用に[元の ARM Lite 3.7.1](https://raw.githubusercontent.com/hq450/fancyss/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2/packages/fancyss_arm_lite.tar.gz) をダウンロードし、JFFS の空き容量も確認します。
2. FancySS を停止します。管理画面の「软件中心」→「离线安装」で R1 の tar.gz を選び、上書きインストールします。事前チェックに失敗した場合は作業を中断し、エラー内容を控えてください。
3. 画面を再読み込みし、FancySS を起動します。バージョン表示は **3.7.1** のままです。起動ログで `[AC1900P R1]` の行を探します。`curl=0` で HTTP ステータスが 2xx または 3xx なら、接続チェックは成功です。プロキシ経由と直接接続の両方で、設定どおりにアクセスできるか確認してください。

### 元に戻すには

FancySS を停止し、「离线安装」から元のパッケージを上書きインストールします。必要に応じて設定を復元してください。元の症状が再発する場合があります。また、オンライン更新で R1 の変更が上書きされることがあります。

## パッケージを自分で作成する

Bash、GNU tar、gzip、xz、patch、curl、awk、coreutils が使える Linux 環境で、リポジトリのルートディレクトリから実行します。

```sh
bash build.sh
```

スクリプトは[指定のコミットに含まれる FancySS](https://github.com/hq450/fancyss/tree/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2) と [static-curl 8.24.0 linux-armv5-musl](https://github.com/stunnel/static-curl/releases/tag/8.24.0) のアーカイブおよび curl の実行ファイルを検証します。パッチ適用後にファイル一覧と完成したパッケージの SHA-256 を照合します。Xray は上流のビルド済みバイナリをそのまま使用します。

QEMU のユーザーモードで Cortex-A9（VFP・NEON 無効）と ARM926 をエミュレートし、ローカルの SOCKS5 経由でホスト名を渡し、HTTPS で 204 応答を受け取れることを確認しました。実機のカーネルやファームウェアの挙動をすべて再現できるわけではありません。

[不具合の報告](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/issues)には、機種名、ファームウェアとプラグインのバージョン、エラーコードを添えてください。パスワード、購読用 URL、UUID、設定ファイルは公開しないでください。パッチとビルドスクリプトのライセンスは GPL-3.0 です。各同梱ソフトウェアにはそれぞれのライセンスが適用されます。

[FancySS](https://github.com/hq450/fancyss) · [#33587](https://github.com/hq450/fancyss/issues/33587) · [#34019](https://github.com/hq450/fancyss/issues/34019) · [R1 patch](r1.patch) · [GPL-3.0](LICENSE)
