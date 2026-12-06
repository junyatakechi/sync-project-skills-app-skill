# sync-project-skills-app-skill

プロジェクトのフォルダ内（`.agents/skills/`）にある、gitで管理しているスキルを、リモートの最新に更新するアプリケーションスキル。
指名すると、更新があるスキルをすべて取り込み、新しいcommitの件名を見せる。Claude Code と Codex のどちらでも使える。

## 必要なもの

- `git`
- `sh` と `xargs`（WindowsではGit Bash）
- `SKILL.md` の frontmatter の `metadata.dependencies` に書いてある依存するスキル

## インストール

プロジェクトのフォルダで、Claude Code では `.claude/skills/` に、Codex では `.agents/skills/` にクローンする。

```bash
git clone https://github.com/junyatakechi/sync-project-skills-app-skill.git .claude/skills/sync-project-skills-app-skill
```

Codex では、`.claude/skills/` を `.agents/skills/` に替えてクローンする。

## セットアップ

1. 依存するスキルを、このスキルと同じ `skills/` フォルダに並べて置く。
2. 非公開のリポジトリのスキルを更新するなら、gitの認証を済ませる（例：`gh auth login`）。
3. SKILL.md がリポジトリの下のフォルダにあるスキルは、リポジトリを `.agents/skills/` の外にクローンし、そのフォルダへのリンク（シンボリックリンクかジャンクション）を `.agents/skills/` に置く。リンクで置いたスキルも、更新の対象になる。

## 使い方

スキル名だけを指定して呼ぶ。指名しないと、このスキルは読み込まれない。

```
/sync-project-skills-app-skill
```

いくつかのプロジェクトをまとめて更新するときは、プロジェクトを並べたフォルダを渡す。直下の各プロジェクトの `.agents/skills/` を調べる（`_archived/` は除く）。

```
/sync-project-skills-app-skill ~/workspace
```

スキルごとの fetch と pull は、同時に16件まで並べて行う。件数は、環境変数 `SYNC_SKILLS_JOBS` で変えられる。
