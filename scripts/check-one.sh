#!/bin/sh
# check.sh が並べて呼ぶ、1スキル分の調べ。単独では実行しない。
# 結果は、check.sh が決めたフォルダ（環境変数 CHECK_OUT）の <番号> のファイルに、check.sh の出力と同じ形で書く。
# 使い方: sh scripts/check-one.sh <番号> <スキルの置き場> <スキル名>
set -u

idx=$1
skills_dir=$2
name=$3

. "$(dirname "$0")/lib.sh"

exec > "$CHECK_OUT/$idx"

repo=$(repo_of "$skills_dir/$name")
if [ -z "$repo" ]; then
  printf '%s\tnot-git\t0\n' "$name"
  exit 0
fi
if ! git -C "$repo" fetch --quiet 2>/dev/null; then
  printf '%s\tfetch-failed\t0\n' "$name"
  exit 0
fi
if ! git -C "$repo" rev-parse --abbrev-ref '@{u}' > /dev/null 2>&1; then
  printf '%s\tno-upstream\t0\n' "$name"
  exit 0
fi

behind=$(git -C "$repo" rev-list --count 'HEAD..@{u}')
ahead=$(git -C "$repo" rev-list --count '@{u}..HEAD')
if [ -n "$(git -C "$repo" status --porcelain)" ]; then
  state=dirty
elif [ "$ahead" -gt 0 ]; then
  state=ahead
elif [ "$behind" -gt 0 ]; then
  state=behind
else
  state=latest
fi

printf '%s\t%s\t%s\n' "$name" "$state" "$behind"
if [ "$state" = behind ]; then
  git -C "$repo" log --format='  - %s' 'HEAD..@{u}'
fi
