#!/bin/sh
# 指定したスキルだけを、git pull --ff-only でリモートの最新にする。
# 手元に変更があるスキルは取り込まずに飛ばす。
# 置き場の外のリポジトリの中を指すリンクのスキルは、そのリポジトリを pull する（lib.sh の repo_of）。
# pull は、同時に【SYNC_SKILLS_JOBS（既定16）】件まで並べて行う（pull-one.sh）。
# 取り込んだあと、SKILL.md の name がフォルダ名と違えば、フォルダ名を name に変える。フォルダ名の変更は、1件ずつ順に行う。
# -C でプロジェクトのフォルダを渡すと、そのプロジェクトの .agents/skills/ のスキルを取り込む。渡さなければ、このスクリプトのある置き場。
# 出力: 1行に1スキル。「スキル名: 結果」。
#   1つでも取り込めないか、フォルダ名を変えられなければ、終了コード1を返す。
# 使い方: sh scripts/pull.sh [-C <プロジェクトのフォルダ>] <スキル名> [<スキル名>...]
set -u

usage="使い方: sh scripts/pull.sh [-C <プロジェクトのフォルダ>] <スキル名> [<スキル名>...]"
script_dir=$(cd "$(dirname "$0")" && pwd)

if [ "${1:-}" = "-C" ]; then
  if [ $# -lt 2 ]; then
    echo "$usage" >&2
    exit 2
  fi
  if [ ! -d "$2/.agents/skills" ]; then
    echo ".agents/skills/ がありません: $2" >&2
    exit 2
  fi
  skills_dir=$(cd "$2/.agents/skills" && pwd)
  shift 2
else
  # スキルの置き場は、このスクリプトの2つ上のフォルダ（.agents/skills/）
  skills_dir=$(cd "$script_dir/../.." && pwd)
fi

if [ $# -eq 0 ]; then
  echo "$usage" >&2
  exit 2
fi

# 認証が要るときに、入力待ちで止まらないようにする
GIT_TERMINAL_PROMPT=0
export GIT_TERMINAL_PROMPT

. "$script_dir/lib.sh"

PULL_OUT=$(mktemp -d)
export PULL_OUT
trap 'rm -rf "$PULL_OUT"' EXIT

# 取り込むスキルを「番号・置き場・スキル名」の組で並べ、並べて pull する
i=0
for name in "$@"; do
  i=$((i + 1))
  printf '%s\0%s\0%s\0' "$i" "$skills_dir" "$name"
done > "$PULL_OUT/list"
xargs -0 -n 3 -P "$jobs" sh "$script_dir/pull-one.sh" < "$PULL_OUT/list"

# 指定した順に結果を出し、名前が変わったスキルのフォルダ名を変える
status=0
i=0
for name in "$@"; do
  i=$((i + 1))
  result=$(cat "$PULL_OUT/$i" 2>/dev/null)
  if [ "$result" != ok ]; then
    echo "$name: ${result:-取り込めませんでした}"
    status=1
    continue
  fi
  dir="$skills_dir/$name"

  # SKILL.md の frontmatter から name を読む
  new_name=$(awk '
    NR == 1 { if ($0 !~ /^---/) exit; next }
    /^---/ { exit }
    /^name:/ { sub(/^name:[ \t]*/, ""); gsub(/["\047\r]/, ""); sub(/[ \t]+$/, ""); print; exit }
  ' "$dir/SKILL.md" 2>/dev/null)

  if [ -z "$new_name" ] || [ "$new_name" = "$name" ]; then
    echo "$name: 取り込みました"
    continue
  fi
  case "$new_name" in
    .*|*/*|*\*)
      echo "$name: 取り込みました。ただし、新しい名前 $new_name はフォルダ名に使えないので、フォルダ名は変えていません"
      status=1
      continue
      ;;
  esac
  if [ -e "$skills_dir/$new_name" ]; then
    echo "$name: 取り込みました。ただし、名前が $new_name に変わりましたが、同じ名前のフォルダがすでにあるので、フォルダ名は変えていません"
    status=1
    continue
  fi
  if err=$(mv "$dir" "$skills_dir/$new_name" 2>&1); then
    echo "$name: 取り込みました。名前が変わったので、フォルダ名を $new_name に変えました"
  else
    echo "$name: 取り込みました。ただし、フォルダ名を $new_name に変えられませんでした: $err"
    status=1
  fi
done

exit $status
