#!/bin/sh
# pull.sh が並べて呼ぶ、1スキル分の pull。単独では実行しない。
# 結果は、pull.sh が決めたフォルダ（環境変数 PULL_OUT）の <番号> のファイルに書く。
#   取り込めたら「ok」、取り込めなければ、その理由の文。
# 使い方: sh scripts/pull-one.sh <番号> <スキルの置き場> <スキル名>
set -u

idx=$1
skills_dir=$2
name=$3

. "$(dirname "$0")/lib.sh"

exec > "$PULL_OUT/$idx"

case "$name" in
  ""|.*|*/*)
    echo "使えないスキル名です"
    exit 0
    ;;
esac
repo=$(repo_of "$skills_dir/$name")
if [ -z "$repo" ]; then
  echo "gitで管理しているスキルではありません"
  exit 0
fi
if [ -n "$(git -C "$repo" status --porcelain)" ]; then
  echo "手元に変更があるので取り込みません"
  exit 0
fi
if ! out=$(git -C "$repo" pull --ff-only --quiet 2>&1); then
  echo "取り込めませんでした: $out"
  exit 0
fi
echo ok
