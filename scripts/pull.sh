#!/bin/sh
# 指定したスキルだけを、git pull --ff-only でリモートの最新にする。
# 手元に変更があるスキルは取り込まずに飛ばす。
# 置き場の外のリポジトリの中を指すリンクのスキルは、そのリポジトリを pull する（lib.sh の repo_of）。
# 取り込んだあと、SKILL.md の name がフォルダ名と違えば、フォルダ名を name に変える。
# 出力: 1行に1スキル。「スキル名: 結果」。
#   1つでも取り込めないか、フォルダ名を変えられなければ、終了コード1を返す。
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

. "$(dirname "$0")/lib.sh"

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
  repo=$(repo_of "$dir")
  if [ -z "$repo" ]; then
    echo "$name: gitで管理しているスキルではありません"
    status=1
    continue
  fi
  if [ -n "$(git -C "$repo" status --porcelain)" ]; then
    echo "$name: 手元に変更があるので取り込みません"
    status=1
    continue
  fi

  if ! out=$(git -C "$repo" pull --ff-only --quiet 2>&1); then
    echo "$name: 取り込めませんでした: $out"
    status=1
    continue
  fi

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
    .*|*/*|*\\*)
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
