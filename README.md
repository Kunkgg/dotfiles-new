# Dotfiles

使用 GNU Stow 管理的个人配置。每个顶层目录对应一个配置包，可以按需部署。终端环境由 Zsh、Starship、WezTerm 和 Herdr 组成，另外包含 Neovim、Yazi 和 macOS 桌面工具的配置。

## 快速开始

先安装 GNU Stow 和要使用的应用。Stow 负责把配置链接到家目录，应用本身和可选工具由各自的安装方式管理。

用 Zsh 和 Starship 举例。在仓库根目录先预览，再创建链接。

```sh
cd ~/Dotfiles
stow --no-folding -n -v -t "$HOME" zsh starship
stow --no-folding -v -t "$HOME" zsh starship
```

`-n` 只预览。若出现冲突，检查提示中的目标文件，先备份或合并已有设置，再重新预览。已有的 `~/.zshrc` 和 `~/.zprofile` 如果包含需要保留的设置，请按 [Zsh 文档](zsh/.config/zsh/README.md) 迁入实际读取的配置。

部署后新开 Zsh，运行 `printf '%s\n' "$ZDOTDIR"`，默认应显示 `~/.config/zsh` 的绝对路径。Starship 主题独立部署到 `~/.config/starship.toml`。如果旧的 `STARSHIP_CONFIG` 仍指向 `~/.config/zsh/starship.toml`，清除该变量后再启动新会话。

## 配置包

平台列标明工具在 macOS、Linux 和 Windows 上的上游支持情况。Stow 目标按 macOS 和 Linux 的默认路径列出，平台差异根据仓库配置和官方文档核对。

| 包 | 用途 | 工具支持平台 | Stow 目标 | 配置差异 |
| --- | --- | --- | --- | --- |
| `zsh` | Shell 启动、补全、历史、快捷键和插件 | macOS、Linux、Windows（通过 WSL 或 Cygwin） | `~/.zshenv`、`~/.config/zsh/` | Homebrew 初始化和 `pmset` 命令用于 macOS，`stream` 别名依赖 Linux 的 V4L2 设备路径。 [Zsh 平台说明](https://zsh.sourceforge.io/Guide/zshguide01.html) |
| `starship` | 跨 Shell 的提示符主题 | macOS、Linux、Windows | `~/.config/starship.toml` | 在所用的 Shell 中初始化 Starship，必要时用 `STARSHIP_CONFIG` 指定主题路径。 [安装指南](https://starship.rs/guide/) · [配置文件](https://starship.rs/config/) |
| `wezterm` | 终端字体、配色和窗口设置 | macOS、Linux、Windows | `~/.config/wezterm/` | 包含针对 macOS Option 键的设置。Windows 可将配置放在 `%USERPROFILE%\.wezterm.lua`。 [下载](https://wezterm.org/installation.html) · [配置文件](https://wezterm.org/config/files.html) |
| `herdr` | 终端会话、标签页和分屏 | macOS、Linux、Windows | `~/.config/herdr/` | Windows 默认读取 `%APPDATA%\herdr\config.toml`，部分功能有平台限制。 [安装指南](https://herdr.dev/tui/docs/install/) · [配置路径](https://herdr.dev/tui/docs/configuration/) · [Windows 支持](https://herdr.dev/tui/docs/windows-beta/) |
| `lazyvim` | 基于 LazyVim 的 Neovim 配置 | macOS、Linux、Windows | `~/.config/nvim/` | Windows 默认使用 `%LOCALAPPDATA%\nvim\`。 [LazyVim 安装指南](https://www.lazyvim.org/installation) |
| `yazi` | 终端文件管理器的按键、主题和插件配置 | macOS、Linux、Windows | `~/.config/yazi/` | Windows 默认使用 `%APPDATA%\yazi\config\`，仓库的 Windows 快捷键依赖 `pwsh` 和 `D:\Downloads`。MacZip 打开规则仅用于 macOS。 [安装指南](https://yazi-rs.github.io/docs/installation/) · [配置路径](https://yazi-rs.github.io/docs/configuration/overview/) |
| `aerospace` | 平铺窗口管理和快捷键 | 仅 macOS | `~/.config/aerospace/` | [AeroSpace 项目](https://github.com/nikitabobko/AeroSpace) |
| `hammerspoon` | 桌面自动化和快捷键 | 仅 macOS | `~/.hammerspoon/` | [Hammerspoon 官网](https://www.hammerspoon.org/) |
| `karabiner` | 键盘重映射 | 仅 macOS | `~/.config/karabiner/` | [Karabiner-Elements 安装指南](https://karabiner-elements.pqrs.org/docs/getting-started/installation/) |
| `antigravity` | Antigravity CLI 设置 | macOS、Linux、Windows | `~/.gemini/antigravity-cli/settings.json` | 仓库中的状态栏脚本和受信任工作区包含 macOS 绝对路径，换机器后需按实际路径调整。 [安装指南](https://antigravity.google/docs/cli-getting-started?app=antigravity) |

在 Windows 上，WSL 内的工具按 Linux 路径部署到 WSL 的家目录。原生 Windows 应用按各自的配置路径放置文件。

WezTerm 和 Herdr 可以分别部署。一起使用时，WezTerm 提供终端界面，Herdr 管理分屏、会话和标签页。WezTerm 配置使用 JetBrainsMono Nerd Font Mono。

Zsh 的可选工具缺失时会在交互式启动中提示。联网后可运行 `zplugin-install` 安装插件。Bash 和 Zsh 可以通过 `~/.config/shell/env.sh` 共享环境变量，具体接入方式见 [Zsh 文档](zsh/.config/zsh/README.md#shared-environment-with-bash)。Neovim 的入口和上游安装说明见 [LazyVim 文档](lazyvim/.config/nvim/README.md)。

## 更新与撤销

拉取配置更新后，若包内新增、移动或删除了文件，对相关包重新执行 Stow。撤销部署时，Stow 会移除自己管理的链接，仓库中的源文件仍保留。以下以 `zsh` 为例。

```sh
# 重新部署
stow --no-folding -n -v -R -t "$HOME" zsh
stow --no-folding -v -R -t "$HOME" zsh

# 撤销部署
stow --no-folding -n -v -D -t "$HOME" zsh
stow --no-folding -v -D -t "$HOME" zsh
```
