<div align="center">

# opencode-termux

**手机版 opencode · opencode termux · 白嫖模型 · 免费模型**

没钱用模型？在手机 Termux 里跑 opencode，免费模型自动标 `FREE/可白嫖`，开源免费。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Termux%20arm64-green.svg)]()
[![Upstream](https://img.shields.io/badge/upstream-opencode%20v2.7.0-blue.svg)](https://github.com/sst/opencode)

[落地页](https://plank-bbbl.github.io/opencode-termux/) · [下载 Release](https://github.com/plank-bbbl/opencode-termux/releases) · [上游 opencode](https://github.com/sst/opencode)

</div>

## 这是什么

[opencode](https://github.com/sst/opencode) 是开源 AI 编程 agent，但官方只发 Linux/macOS/Windows 二进制，手机 Termux 直接跑不了：官方 `linux-arm64-musl` 二进制要 `/lib/ld-musl-aarch64.so.1` 和 `libstdc++.so.6`，Android 上都没有。

本仓库做 **opencode termux 适配**，让它成为真正的**手机版 opencode**：

- ✅ **Termux 适配**：proot 把打包的 musl loader / libstdc++ 绑到 `/lib`、`/usr/lib`，官方二进制原样运行（不 patchelf，Bun 二进制 patchelf 会崩）
- ✅ **对话模式** `opencode-chat`：纯文本 REPL，手机键盘友好，不用 TUI、不用鼠标，多轮对话自动续上下文
- ✅ **白嫖模型自动标注**：模型列表里免费的自动标 `FREE/可白嫖`（按 models.dev 价格为 0 的清单 + 名字带 free 判断），没钱用模型就选这些
- ✅ **开源**：脚本 MIT，产物放 GitHub Releases，arm64 直接装，不用编译

关键词：白嫖模型 / opencode termux / 手机版opencode / 免费模型 / 没钱用模型 / 开源

## 安装（Termux，arm64）

> ⚠️ 产物约 **122MB**（官方二进制本体就这么大），流量有限先想好。装完占约 260MB。

```bash
pkg install -y proot git ripgrep curl tar
# 从 Releases 下载 opencode-termux-*-arm64.tar.gz 后：
tar xzf opencode-termux-*-arm64.tar.gz
cd opencode-termux-*
bash install.sh
```

或者一条命令（脚本会自动从 Release 下载）：

```bash
curl -fsSL https://raw.githubusercontent.com/plank-bbbl/opencode-termux/main/install.sh | bash
```

## 用法

```bash
opencode-chat --free     # 对话模式，自动选免费模型（可白嫖）
opencode-chat            # 对话模式
opencode                 # 原版 TUI
opencode auth            # 登录 / 填 API key（用免费模型可先不填）
opencode models          # 原版模型列表
```

对话模式里：

| 输入 | 作用 |
|---|---|
| 直接打字 | 发给模型，多轮自动续上下文 |
| `/free` | 只看免费模型（标 FREE/可白嫖） |
| `/models` | 全部模型，免费的自动标注 |
| `/model <id>` | 切模型，如 `/model opencode/deepseek-v4-flash-free` |
| `/new` | 开新对话，清上下文 |
| `/exit` | 退出 |

## 白嫖模型 / 免费模型说明

- `share/free-models.txt` 是从 [models.dev](https://models.dev) 拉的「输入价=0 且输出价=0」模型清单（519 个，2027-01-01 生成），`/models`、`/free` 按它 + 名字带 `free` 自动标 `FREE/可白嫖`。
- 免费模型是各服务商提供的免费额度，限速/下线由服务商决定，本仓库只做标注，不保证一直免费。
- 没钱用模型优先选 `opencode/*-free` 这类，`opencode-chat --free` 会自动挑第一个。

## Termux 适配点

| 问题 | 处理 |
|---|---|
| 没有 `/lib/ld-musl-aarch64.so.1` | proot 绑定打包的 musl loader |
| 没有 `libstdc++.so.6` / `libgcc_s.so.1` | proot 绑定 Alpine 版 |
| patchelf 改 interpreter | ❌ Bun 编译二进制 patchelf 后段错误，不用 |
| 直接用 loader 启动 | ❌ opencode 会用自身路径 spawn `serve` 子进程，loader 启动时子进程变 `ld-musl serve` 直接挂；proot 下自身路径正确，子进程正常 |
| DNS / CA 证书路径 | 绑定 `$PREFIX/etc/resolv.conf`、`$PREFIX/etc/tls/cert.pem` 到 `/etc/...` |
| shebang `#!/usr/bin/env` 不存在 | 安装时改成 `#!$PREFIX/bin/bash` |
| TMPDIR / SHELL | 默认 `$PREFIX/tmp`、`$PREFIX/bin/bash` |
| 依赖 | `pkg install proot git ripgrep` |

## 已知限制

- 只支持 arm64（aarch64）手机；x86 手机/模拟器不行。
- 产物 122MB 下载、约 260MB 安装空间，opencode 本体大小，瘦不了。
- proot 有性能损耗，TUI 能跑但对话模式更适合手机。
- 真机验证状态见 Release 说明；没测过的路径不吹。

## 自己打包

```bash
bash scripts/package.sh   # 下载官方 arm64-musl + Alpine 库，打 dist/*.tar.gz
```

## 致谢 / 许可

- opencode © 2025 opencode，MIT；musl MIT；libstdc++/libgcc GPLv3+运行时例外。见 [NOTICE](NOTICE)。
- 本仓库脚本 MIT © 2026 鈴木，见 [LICENSE](LICENSE)。开源，欢迎 PR。
