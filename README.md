# bbsyosoku

BB弾の質量と初速から運動エネルギーを計算するコマンドです。測定データを1行ずつ読み取り、運動エネルギーと、設定値の0.97 Jを超えたかどうかを出力します。

## 目次

- [動作環境](#動作環境)
- [インストール](#インストール)
- [使い方](#使い方)
- [エラー処理](#エラー処理)
- [テスト](#テスト)
- [ライセンス](#ライセンス)

## 動作環境

GitHub Actionsのテスト構成は次のとおりです。

- Ubuntu 24.04
- Python 3.10、3.11、3.12、3.13、3.14

計算にはPythonの標準ライブラリだけを使います。リポジトリの取得にはGit、テストにはBashが必要です。

## インストール

行頭の `$` はプロンプトです。入力するときは省いてください。

```console
$ git clone https://github.com/MILKdaruma/robosys2026-2.git
$ cd robosys2026-2
```

## 使い方

標準入力に1行につき1件の測定値を渡します。1列目は質量（g）、2列目は初速（m/s）です。列の間はスペースまたはタブで区切ります。

```console
$ echo '0.2 50' | ./bbsyosoku
0.250 0
```

質量をkgに換算し、初速の2乗を掛けて2で割ります。標準出力には空白区切りで2つの数値が並びます。

| 列 | 内容 |
| --- | --- |
| 1 | 運動エネルギー（J）。小数点以下3桁で表示 |
| 2 | 表示用に丸める前の値が0.97 J以下なら `0`、超えたら `1` |

0.97 Jはこのコマンドの比較用の設定値です。法令への適合性は判定しません。

## 実行例

### BB弾の質量が0.25 g、初速が82 m/sの場合

```console
$ echo "0.25 82" | ./bbsyosoku
0.840 0
```

運動エネルギーは0.8405 Jです。0.97 J以下なので、2列目に `0` が表示されます。

### BB弾の質量が0.2 g、初速が102 m/sの場合

```console
$ echo "0.2 102" | ./bbsyosoku
1.040 1
```

運動エネルギーは1.0404 Jです。0.97 Jを超えているため、2列目に `1` が表示されます。

### 複数行の計算

```console
$ printf '%s\n' '0.2 50' '0.2 100' | ./bbsyosoku
0.250 0
1.000 1
```

### エネルギーだけを取り出す方法

```console
$ printf '%s\n' '0.2 50' '0.2 100' | ./bbsyosoku | cut -d ' ' -f 1
0.250
1.000
```

## エラー処理

質量には正の有限値、初速には0以上の有限値を指定します。全行を処理できた場合の終了ステータスは `0` です。

入力が空の場合や、空行、列数の誤り、不正な値を検出した場合は、標準エラー出力に原因を表示して終了ステータス `1` で停止します。エラーより前の行の結果は標準出力に残ります。

```console
$ echo '0.2 abc' | ./bbsyosoku
bbsyosoku: 1行目: 数値を入力してください
$ echo $?
1
```

## テスト

```console
$ bash test.bash
OK
```

## 参考文献
Pythonの算術演算子（四則演算、べき乗、リスト・文字列の結合など）

https://note.nkmk.me/python-arithmetic-operator/

[5分でマスター]初心者はまずREADMEを書け[テンプレート付き]

https://qiita.com/Canard_engineer_c_cpp/items/81ce4e53881138dbf37f

サバゲーエアガンの初速、弾速、J(ジュール)とは？

https://beforester.net/media/sabage-airgun-velocity-energy-terms

ＢＢ弾初速、重量、Ｊ（ジュ－ル）換算表

https://gunnsougg.dayuh.net/dansoku.html

## ライセンス

[BSD-3-Clause](LICENSE) の条件に従って使用および再配布できます。

コードの一部には、著者の許可を得て、Ryuichi Uedaの[講義資料](https://github.com/ryuichiueda/slides_marp/tree/master/robosys2024)とTaro Suzukiの[講義資料](https://github.com/tarolab-cit/lectures/tree/main/robosys2026)のコードを使用しています。両資料のライセンスはCC BY-SA 4.0です。

© 2026 Teruma Yamamoto
