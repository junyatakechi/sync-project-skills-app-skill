---
sources:
  S1:
    name: "Git Credential Manager: Credential stores"
    url: "https://github.com/git-ecosystem/git-credential-manager/blob/main/docs/credstores.md"
    checked: "2026-12-15"
---

# リモートの更新の取り込みの理由

[判断ファイル](../references/pull-state.md)

## 答え方の理由

### 0. 判断全体

- （根拠）作成者が、`agent-operation-jayt-core-logic-skill` への依存をなくすため、このスキルへ移すと決めた。元は `git-github.md` で、取り込みの答え方だけを移した。（決定日：2026-12-16）

### 1. `behind` のリポジトリは、指示者に選ばせずにすべて取り込む

1. （根拠）作成者が、プロジェクトのスキルの更新を指名したら、選ばせずに、取り込んで最新にするところまで行うよう指示した。（決定日：2026-12-01）
2. （根拠）作成者が、スキルの状態ごとの扱いはgitの状態の扱いと同じだとして、gitとGitHubの判断と合わせて考えるよう指示した。（決定日：2026-12-04）

### 2. 取り込むときは、リポジトリの状態ごとに、決まった伝え方をする

1. 答え方1の理由2と同じ。
2. （原因）SSHでつないだセッションでスキルを更新したら、11個のうち、非公開のリポジトリの2個だけが取得に失敗した。`gh auth status` は2つのアカウントとも「トークンが無効」と返し、ログイン切れが疑われた。（発生日：2026-12-15）
3. （知見）「Windows Credential Manager」の節は、SSHなどのネットワークのセッションでは、Windowsの資格情報マネージャーに資格情報を保存できないとしている。（出典：S1）

## 判断定数の理由

なし
