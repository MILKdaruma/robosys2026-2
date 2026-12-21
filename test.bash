#!/bin/bash -xv
# SPDX-FileCopyrightText: 2026 Teruma Yamamoto <TRyamamototeruma@gmail.com>
# SPDX-License-Identifier: BSD-3-Clause

set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

check() {
    local status=0
    printf '%s' "$1" | ./bbsyosoku >"$tmp/out" 2>"$tmp/err" || status=$?
    printf '%s' "$2" >"$tmp/expected"
    diff -u "$tmp/expected" "$tmp/out"
    if [[ $status != "$3" ]]; then
        echo "入力 $1 の終了ステータスは $status (期待値 $3)" >&2
        exit 1
    fi
    if [[ $status == 0 ]]; then
        test ! -s "$tmp/err"
    else
        grep -q "^bbsyosoku: $4" "$tmp/err"
    fi
}

check $'0.2 50\n0.2 100\n' $'0.250 0\n1.000 1\n' 0
check $'0.25 80\n0.25 100' $'0.800 0\n1.250 1\n' 0
check $'0.28\t80\n 0.28   120 ' $'0.896 0\n2.016 1\n' 0
check '0.2 0' $'0.000 0\n' 0

# 表示が同じでも丸める前の値で比較する
check $'0.194 100\n0.19401 100' $'0.970 0\n0.970 1\n' 0
check '' '' 1 '入力がありません'

for input in ' ' 'a 50' '0.2 x' '0.2' '0.2 50 1' '0.2\50' '0 50' '-1 50' '0.2 -1' 'NaN 50' '0.2 inf'; do
    check "$input" '' 1 '1行目'
done

check $'0.2 50\ninvalid\n0.2 100' $'0.250 0\n' 1 '2行目'

echo OK
