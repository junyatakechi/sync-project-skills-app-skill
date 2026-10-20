#!/bin/sh
# 指定したスキルだけを、git pull --ff-only でリモートの最新にする。
# 手元に変更があるスキルは取り込まずに飛ばす。
# 出力: 1行に1スキル。「スキル名: 結果」。1つでも取り込めなければ、終了コード1を返す。
# 使い方: sh scripts/pull.sh <スキル名> [<スキル名>...]
set -u

if [ $# -eq 0 ]; then
  echo "使い方: sh scripts/pull.sh <スキル名> [<スキル名>...]" >&2
  exit 2
fi

# スキルの置き場は、このスクリプトの2つ上のフォルダ（.agents/skills/）
skills_dir=$(cd "$(dirname "$0")/../.." && pwd)

# 認証が要るときに、入力待ちで止まらないようにする
GIT_TERMINAL_PROMPT=0
export GIT_TERMINAL_PROMPT

status=0
for name in "$@"; do
  dir="$skills_dir/$name"

  case "$name" in
    ""|.*|*/*)
      echo "$name: 使えないスキル名です"
      status=1
      continue
      ;;
  esac
  if [ ! -e "$dir/.git" ]; then
    echo "$name: gitで管理しているスキルではありません"
    status=1
    continue
  fi
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "$name: 手元に変更があるので取り込みません"
    status=1
    continue
  fi

  if out=$(git -C "$dir" pull --ff-only --quiet 2>&1); then
    echo "$name: 取り込みました"
  else
    echo "$name: 取り込めませんでした: $out"
    status=1
  fi
done

exit $status
