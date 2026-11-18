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
# 置き場の外のリポジトリの中を指すリンクのスキルは、そのリポジトリで調べる（lib.sh の repo_of）。
# behind の行の下には、新しいcommitの件名を「  - <件名>」で続ける。
# 使い方: sh scripts/check.sh
set -u

# スキルの置き場は、このスクリプトの2つ上のフォルダ（.agents/skills/）
skills_dir=$(cd "$(dirname "$0")/../.." && pwd)

# 認証が要るときに、入力待ちで止まらないようにする
GIT_TERMINAL_PROMPT=0
export GIT_TERMINAL_PROMPT

. "$(dirname "$0")/lib.sh"

for dir in "$skills_dir"/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")

  repo=$(repo_of "${dir%/}")
  if [ -z "$repo" ]; then
    printf '%s\tnot-git\t0\n' "$name"
    continue
  fi
  if ! git -C "$repo" fetch --quiet 2>/dev/null; then
    printf '%s\tfetch-failed\t0\n' "$name"
    continue
  fi
  if ! git -C "$repo" rev-parse --abbrev-ref '@{u}' > /dev/null 2>&1; then
    printf '%s\tno-upstream\t0\n' "$name"
    continue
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
done
