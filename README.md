# my-claude-rules

Kazuma の汎用的な Claude Code 標準を1箇所に集約し、複数環境と @claude に配布するリポジトリ。

## 構成

```
my-claude-rules/
├── CLAUDE.md                     このリポジトリを編集/レビューする指針(@claude が読む統治基準)
├── README.md
├── install.sh                    personal/ を ~/.claude/ に配る(symlink 既定 / --copy でコピー)
├── personal/
│   └── CLAUDE.md                 常時効く個人規約(~/.claude/CLAUDE.md に symlink)
├── plugins/kazuma-cc/            配布プラグイン
│   ├── hooks/hooks.json          #6 CI 偽装ガード(--passWithNoTests をブロック)
│   ├── scripts/block-fake-ci.sh
│   └── skills/commit/SKILL.md    #5 git 衛生コミット手続き(/kazuma-cc:commit)
└── .github/workflows/claude.yml  @claude を issue/PR で動かす(self-hosted runner)
```

## 3つの配布先と更新経路

| 対象 | 何が届く | 更新方法 |
|---|---|---|
| ローカル(全マシン・全 org) | `personal/CLAUDE.md` → `~/.claude/CLAUDE.md` | `git pull`(symlink 時)。`--copy` 時のみ `install.sh` 再実行 |
| Claude Code プラグイン | skill + hook | `/plugin` の更新 |
| @claude(クラウド/CI) | repo にコミットされた設定 | 各リポジトリに committed で入れる。ここの `~/.claude` 側は届かない |

## セットアップ

ローカル(各マシン初回):

```
git clone git@github.com:AkaKaz/my-claude-rules.git ~/my-claude-rules
~/my-claude-rules/install.sh
```

プラグイン(Claude Code 内で一度):

```
/plugin marketplace add AkaKaz/my-claude-rules
/plugin install kazuma-cc@my-claude-rules
```

@claude(このリポジトリで issue ベース運用する場合):
`.github/workflows/claude.yml` を有効化し、GitHub App と secret、self-hosted runner を用意する(下記)。

## @claude の運用

issue / PR で `@claude` とメンションすると、self-hosted runner 上で応答する。
新しいルールを提案する issue を立て、`@claude` でレビューを依頼すると、`CLAUDE.md` の統治基準
(汎用か固有か / どの層に置くか / 最小か)に沿って判定が返る。

### 必要な準備(手動)
- GitHub App のインストール(`/install-github-app` が簡単)。
- secret を登録: `ANTHROPIC_API_KEY`(従量) もしくは `CLAUDE_CODE_OAUTH_TOKEN`(Max サブスク、`claude setup-token` で発行)。
- self-hosted runner を登録し、ラベルを workflow の `runs-on` に合わせる。runner には git / node / bun / gh と、api.anthropic.com への egress が必要。

## 運用ルール
- 秘密情報はコミットしない。
- スクリプトの実行ビットは追跡する。
- コミットは関心ごとに分割。件名は concern を述べる。

