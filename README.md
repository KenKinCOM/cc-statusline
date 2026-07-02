# cc-statusline

Claude Code 自定义状态栏配置备份。展示 **当前 5 小时时段 / 每周额度的剩余量**、上下文占用、模型、git 分支、会话花费。

主用方案是基于 [ohugonnot/claude-code-statusline](https://github.com/ohugonnot/claude-code-statusline)（MIT，见 `UPSTREAM_LICENSE`）二次修改的 bash 脚本；另附一份等价的 [ccstatusline](https://github.com/sirmalloc/ccstatusline) 配置作为备选。

## 效果

```
🌿 main │ Opus 4.8 │ 上下 ▓▓▓░░░ 42% │ 时段 ▓▓▓▓░░ 58% ↻ 2h30m │ 本周 82% ↻ 二 14h │ $12.34 ⏱ 30m
```

| 段 | 含义 |
|----|------|
| `🌿 main` | git 分支（`★` = 有未提交改动） |
| `Opus 4.8` | 当前模型 |
| `上下 ▓▓▓░░░ 42%` | 上下文窗口占用 |
| `时段 ▓▓▓▓░░ 58% ↻ 2h30m` | 当前 5 小时滚动块**剩余** 58%，2h30m 后重置 |
| `本周 82% ↻ 二 14h` | 每周额度**剩余** 82%，周二 14 点重置 |
| `$12.34 ⏱ 30m` | 会话花费 + 时长 |

## 文件

| 路径 | 部署目标 | 说明 |
|------|---------|------|
| `hooks/statusline.sh` | `~/.claude/hooks/statusline.sh` | 主状态栏脚本（已二次修改） |
| `claude-settings.statusLine.json` | 合并进 `~/.claude/settings.json` | statusLine 配置片段 |
| `ccstatusline/settings.json` | `~/.config/ccstatusline/settings.json` | 备选方案 ccstatusline 的配置 |
| `UPSTREAM_LICENSE` | — | 上游脚本的 MIT 许可证 |

## 相对上游 statusline.sh 的改动

1. **显示剩余而非已用**：`render_quota` 与每周额度组装处，把百分比由「已用 %」翻转为「剩余 %」（`100 - used`）。
2. **两字描述标签**：去掉状态色块（🟢🟡🔴）与图标（⏳📅），改为固定描述词 —— `上下` / `时段` / `本周`；数据陈旧时「时段」显示为「时段(过期)」。
3. 配合 `SHOW_WEEKLY=1` 开启每周额度显示。

> 依赖：`bash`、`jq`、`curl`。5 小时时段数据走 Claude Code ≥2.1.x 的原生 stdin（Pro/Max，零网络）；开启每周额度后会每 `REFRESH_INTERVAL`（默认 300s）调用一次 Anthropic 官方 `api.anthropic.com/api/oauth/usage`（用本机 OAuth token 取 Sonnet 分项）。

## 安装 / 还原

```bash
bash install.sh          # 部署到 ~/.claude 与 ~/.config
bash install.sh --restore  # 从自动备份还原（.bak 后缀）
```

安装脚本会：把 `hooks/statusline.sh` 拷到 `~/.claude/hooks/`、把 statusLine 片段合并进 `~/.claude/settings.json`（用 jq，保留其它键，原文件备份为 `.bak`）、拷贝 ccstatusline 配置。改完 **重启 Claude Code 会话** 生效。
