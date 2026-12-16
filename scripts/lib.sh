# check.sh・check-one.sh・pull.sh・pull-one.sh が読み込む共通の関数。単独では実行しない。
# repo_of を呼ぶ前に skills_dir（.agents/skills/ の絶対パス）を決めておく。

# 同時に動かす git の数。環境変数 SYNC_SKILLS_JOBS で変えられる。
jobs=${SYNC_SKILLS_JOBS:-16}

# 渡されたフォルダから、スキルの置き場（.agents/skills/ の絶対パス）を1行に1つ返す。
#   - フォルダの直下に .agents/skills/ があれば、そのプロジェクトだけ。
#   - 無ければ、直下のフォルダのうち .agents/skills/ を持つものを、すべてプロジェクトとして返す。
#     _archived と、. で始まるフォルダは見ない。
#   - フォルダが無ければ、終了コード1を返す。
skills_dirs_of() {
  base=$(cd "$1" 2>/dev/null && pwd) || return 1
  if [ -d "$base/.agents/skills" ]; then
    echo "$base/.agents/skills"
    return
  fi
  for p in "$base"/*/; do
    p=${p%/}
    case "$(basename "$p")" in
      _archived|.*) continue ;;
    esac
    if [ -d "$p/.agents/skills" ]; then
      echo "$p/.agents/skills"
    fi
  done
}

# 調べる・取り込むスキルを、「番号・置き場・スキル名」の組で列に足す。$1: 列を置くフォルダ、$2〜$4: その組。
#   同じリポジトリのスキルが2つ目からは、別の列（rest）に足す。1つのリポジトリで git を同時に動かすと、失敗するため。
queued="|"
queue() {
  skills_dir=$3
  repo=$(repo_of "$3/$4")
  list=list
  if [ -n "$repo" ]; then
    repo=$(cd "$repo" && pwd -P)
    case "$queued" in
      *"|$repo|"*) list=rest ;;
    esac
    queued="$queued$repo|"
  fi
  printf '%s\0%s\0%s\0' "$2" "$3" "$4" >> "$1/$list"
}

# queue で足したスキルごとに、スクリプトを動かす。list は並べて行い、終わってから rest を1件ずつ行う。$1: 列を置いたフォルダ、$2: スクリプト
run_queue() {
  if [ -s "$1/list" ]; then
    xargs -0 -n 3 -P "$jobs" sh "$2" < "$1/list"
  fi
  if [ -s "$1/rest" ]; then
    xargs -0 -n 3 sh "$2" < "$1/rest"
  fi
}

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
