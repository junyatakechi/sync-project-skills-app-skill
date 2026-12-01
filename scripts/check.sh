#!/bin/sh
# プロジェクトの .agents/skills/ の下にある、gitで管理しているスキルごとに、リモートの更新があるかを調べる。
# git fetch でリモートの情報を取ってくるだけで、手元のファイルは書き換えない。
# スキルごとの fetch は、同時に【SYNC_SKILLS_JOBS（既定16）】件まで並べて行う（check-one.sh）。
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
# フォルダを渡したときは、プロジェクトごとに「# <プロジェクトのフォルダ>」の行を置き、その下に同じ形で続ける。
#   フォルダの直下に .agents/skills/ があればそのプロジェクトだけ、無ければ直下の各プロジェクトを調べる（lib.sh の skills_dirs_of）。
# 使い方: sh scripts/check.sh [<フォルダ>]
set -u

script_dir=$(cd "$(dirname "$0")" && pwd)

# 認証が要るときに、入力待ちで止まらないようにする
GIT_TERMINAL_PROMPT=0
export GIT_TERMINAL_PROMPT

. "$script_dir/lib.sh"

if [ $# -eq 0 ]; then
  # スキルの置き場は、このスクリプトの2つ上のフォルダ（.agents/skills/）
  dirs=$(cd "$script_dir/../.." && pwd)
  headers=0
else
  if ! dirs=$(skills_dirs_of "$1"); then
    echo "フォルダがありません: $1" >&2
    exit 2
  fi
  if [ -z "$dirs" ]; then
    echo ".agents/skills/ を持つプロジェクトがありません: $1" >&2
    exit 2
  fi
  headers=1
fi

CHECK_OUT=$(mktemp -d)
export CHECK_OUT
trap 'rm -rf "$CHECK_OUT"' EXIT

# 調べるスキルを「番号・置き場・スキル名」の組で並べ、並べて調べる
i=0
printf '%s\n' "$dirs" | while IFS= read -r sd; do
  for dir in "$sd"/*/; do
    [ -d "$dir" ] || continue
    i=$((i + 1))
    printf '%s\0%s\0%s\0' "$i" "$sd" "$(basename "$dir")"
  done
done > "$CHECK_OUT/list"
if [ -s "$CHECK_OUT/list" ]; then
  xargs -0 -n 3 -P "$jobs" sh "$script_dir/check-one.sh" < "$CHECK_OUT/list"
fi

# 調べた順に出力する
i=0
printf '%s\n' "$dirs" | while IFS= read -r sd; do
  if [ "$headers" -eq 1 ]; then
    printf '# %s\n' "${sd%/.agents/skills}"
  fi
  for dir in "$sd"/*/; do
    [ -d "$dir" ] || continue
    i=$((i + 1))
    cat "$CHECK_OUT/$i" 2>/dev/null
  done
done
