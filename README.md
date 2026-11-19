# project-skills-update-app-skill

プロジェクトのフォルダ内（`.agents/skills/`）にある、gitで管理しているスキルを、リモートの最新に更新するアプリケーションスキル。
更新があるスキルと新しいcommitの件名を見せ、選んだスキルだけを取り込む。Claude Code と Codex のどちらでも使える。

## 必要なもの

- `git`
- `sh`（WindowsではGit Bash）

## インストール

プロジェクトのフォルダで、`.agents/skills/` にクローンする。

```bash
git clone https://github.com/junyatakechi/project-skills-update-app-skill.git .agents/skills/project-skills-update-app-skill
```

## セットアップ

1. 非公開のリポジトリのスキルを更新するなら、gitの認証を済ませる（例：`gh auth login`）。
2. SKILL.md がリポジトリの下のフォルダにあるスキルは、リポジトリを `.agents/skills/` の外にクローンし、そのフォルダへのリンク（シンボリックリンクかジャンクション）を `.agents/skills/` に置く。リンクで置いたスキルも、更新の対象になる。

## 使い方

スキル名だけを指定して呼ぶ。指名しないと、このスキルは読み込まれない。

```
/project-skills-update-app-skill
```
