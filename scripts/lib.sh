# check.sh と pull.sh が読み込む共通の関数。単独では実行しない。
# 読み込む前に skills_dir（.agents/skills/ の絶対パス）を決めておく。

# スキルのフォルダを管理しているgitリポジトリのフォルダを返す。
#   - フォルダの直下に .git があれば、そのフォルダ。
#   - フォルダがリンク（シンボリックリンク・ジャンクション）で、置き場の外にある
#     gitリポジトリの中を指していれば、そのリポジトリのルート。
#     SKILL.md がリポジトリの下のフォルダにあるスキルを、リンクで置けるようにするため。
#   - どちらでもなければ、何も返さない。
#     置き場の中の普通のフォルダや、プロジェクト自身のリポジトリの中を指すリンクは、
#     プロジェクトごと pull してしまわないように、gitで管理していないものとして扱う。
repo_of() {
  if [ -e "$1/.git" ]; then
    echo "$1"
    return
  fi
  real=$(cd "$1" 2>/dev/null && pwd -P) || return
  skills_real=$(cd "$skills_dir" && pwd -P)
  case "$real/" in
    "$skills_real"/*) return ;;
  esac
  top=$(git -C "$real" rev-parse --show-toplevel 2>/dev/null) || return
  project_top=$(git -C "$skills_real" rev-parse --show-toplevel 2>/dev/null)
  if [ -n "$project_top" ] && [ "$top" = "$project_top" ]; then
    return
  fi
  echo "$top"
}
