#!/bin/sh
# プロジェクトの .agents/skills/ の下にある、gitで管理しているスキルごとに、リモートの更新があるかを調べる。
# git fetch でリモートの情報を取ってくるだけで、手元のファイルは書き換えない。
#
# 出力: 1行に1スキル。タブ区切りで「スキル名 状態 新しいcommitの件数」。
#   状態: latest       リモートと同じ
#         behind       リモートに新しいcommitがある
#         dirty        まだcommitしていない変更がある
#         ahead        pushしていないcommitがある
#         fetch-failed リモートから取得できない（オフライン・認証切れなど）
#         no-upstream  追跡するリモートのブランチが無い
#         not-git      gitで管理していない
# behind の行の下には、新しいcommitの件名を「  - <件名>」で続ける。
# 使い方: sh scripts/check.sh
set -u

# スキルの置き場は、このスクリプトの2つ上のフォルダ（.agents/skills/）
skills_dir=$(cd "$(dirname "$0")/../.." && pwd)

# 認証が要るときに、入力待ちで止まらないようにする
GIT_TERMINAL_PROMPT=0
export GIT_TERMINAL_PROMPT

for dir in "$skills_dir"/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")

  if [ ! -e "$dir.git" ]; then
    printf '%s\tnot-git\t0\n' "$name"
    continue
  fi
  if ! git -C "$dir" fetch --quiet 2>/dev/null; then
    printf '%s\tfetch-failed\t0\n' "$name"
    continue
  fi
  if ! git -C "$dir" rev-parse --abbrev-ref '@{u}' > /dev/null 2>&1; then
    printf '%s\tno-upstream\t0\n' "$name"
    continue
  fi

  behind=$(git -C "$dir" rev-list --count 'HEAD..@{u}')
  ahead=$(git -C "$dir" rev-list --count '@{u}..HEAD')
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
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
    git -C "$dir" log --format='  - %s' 'HEAD..@{u}'
  fi
done
