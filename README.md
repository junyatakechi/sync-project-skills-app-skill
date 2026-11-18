# update-project-skills-skill

プロジェクトのフォルダ内（`.agents/skills/`）にあるスキルを、リモートの最新に更新するスキル。
AIに頼むと、更新があるスキルと新しいcommitの件名を見せ、あなたが選んだスキルだけを取り込む。

Claude Code と Codex のどちらでも使える。

## 必要なもの

- `git`
- `sh`（WindowsではGit Bash）
- 非公開のリポジトリのスキルを更新するときは、gitの認証（例: `gh auth login`）

## インストール

プロジェクトのフォルダで、`.agents/skills/` にクローンする。

```bash
git clone https://github.com/junyatakechi/update-project-skills-skill.git .agents/skills/update-project-skills-skill
```

## 使い方

AIに普段の言葉で頼む。

| 頼み方 | AIがすること |
|---|---|
| 「スキルに更新があるか見て」 | 更新があるスキルと新しいcommitの件名を見せる |
| 「スキルを更新して」 | 上のあと、どれを取り込むかを聞き、選んだスキルだけを取り込む |

次のスキルは取り込まず、そのことを伝える。

| スキルの状態 | 理由 |
|---|---|
| まだcommitしていない変更がある | 手元の変更を守るため |
| pushしていないcommitがある | リモートとの食い違いを、あなたが解くため |
| リモートから取得できない | オフラインか、gitの認証が切れているため |

SKILL.md がリポジトリの下のフォルダにあるスキルは、リポジトリを `.agents/skills/` の外にクローンし、そのフォルダへのリンク（シンボリックリンクかジャンクション）を `.agents/skills/` に置けば、更新の対象になる。

取り込んだスキルの名前（SKILL.md の `name`）が変わっていれば、フォルダ名も新しい名前に変える。プロジェクトの中に古い名前を書いているところがあれば、AIがその場所を見せ、直すかを聞く。

会話の中ですでに読み込んでいたスキルは、取り込んだあとにAIが読み込み直すので、その会話でも新しい本文が効く。ただし古い本文も会話に残るので、確実に効くのは新しいセッションである。

## スクリプト

プロジェクトのフォルダで実行する。

| スクリプト | すること |
|---|---|
| `sh .agents/skills/update-project-skills-skill/scripts/check.sh` | スキルごとに `git fetch` し、状態を一覧にする。手元のファイルは書き換えない |
| `sh .agents/skills/update-project-skills-skill/scripts/pull.sh <スキル名>...` | 指定したスキルだけを `git pull --ff-only` で取り込む。名前が変わっていれば、フォルダ名も変える |

出力の形と状態の一覧は [SKILL.md](SKILL.md) にある。
