# WeTypeX Next Arch Linux 打包验证

[![AUR verification](https://github.com/Loong-OvO/WeTypeX-Next/actions/workflows/aur-watch.yml/badge.svg)](https://github.com/Loong-OvO/WeTypeX-Next/actions/workflows/aur-watch.yml) | [最近通过的版本](reports/latest.md) | [JSON](reports/latest.json) | [上游项目](https://github.com/FengYing1314/WeTypeX-Next)

两个包提供同一个输入法，二选一。正式版发布后，每 6 小时检查一次更新，分别在 x86_64 和 aarch64 上验证后推送。官方运行时需要另行安装，见安装提示。

| 版本 | 安装命令 | 验证记录 |
| --- | --- | --- |
| [源码编译](https://aur.archlinux.org/packages/fcitx5-wetypex-next) | `paru -S fcitx5-wetypex-next` | [源码包](reports/source.md) |
| [上游预编译](https://aur.archlinux.org/packages/fcitx5-wetypex-next-bin) | `paru -S fcitx5-wetypex-next-bin` | [二进制包](reports/latest.md) |

源码包使用正式版源码归档，校验 SHA256，运行 CTest、Python 测试和两种包的往返切换。两端的配方必须一致，另用独立容器重新生成 `.SRCINFO` 核对。源码包的发布开关为 `AUR_SOURCE_PUBLISH`，二进制包为 `AUR_PUBLISH`，设为 `disabled` 可单独暂停。两条流水线都不会替换原版 AUR 仓库。

### 二进制包验证

在 Actions 的 `AUR WeTypeX Next` 中选 Run workflow 即可重跑，成功后可下载包含 `PKGBUILD`、`.SRCINFO` 和安装脚本的压缩包（保留 14 天）。

- 每 6 小时查询正式版和上游 main。版本或上游提交变化时重新验证；没有变化也每周跑一次。失败不覆盖上一次成功报告。
- 两台原生 Runner 使用同一个上游提交的 `prepare_distribution.py` 和 `packaging/aur/test.sh`。校验发行文件，在一次性 Arch 环境构建、切换安装并检查依赖。两个架构的发布文件必须完全一致。
- 不自动合并上游工作流。试装只有只读权限；发布前按本仓库审核过的模板和正式版资产摘要重新核对三个文件，模板变化时停止发布。只有 `aur-release` 环境的推送步骤读取 SSH 密钥，核对 AUR master 后才更新报告。将 `AUR_PUBLISH` 设为 `disabled` 可暂停推送。报告任务不执行上游代码或下载的制品。

---

以下为上游说明。

<!-- markdownlint-disable MD041 MD028 -->
<p align="center">
  <img src="data/icons/hicolor/256x256/apps/fcitx5-wetypex.png" width="112" alt="WeTypeX 图标">
</p>

<h1 align="center">WeTypeX-Next</h1>

<p align="center">
  在 Linux 上通过 Fcitx5 使用微信输入法。基于 WeTypeX，由社区独立维护。
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Linux-x86--64%20%7C%20ARM64-FCC624?style=flat-square&logo=linux&logoColor=black" alt="Linux x86-64 与 ARM64">
  <img src="https://img.shields.io/badge/Input-Fcitx5-27A7E7?style=flat-square" alt="Fcitx5">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT 许可证"></a>
</p>

<p align="center">
  <a href="docs/installation.md#从源码构建">源码构建</a> |
  <a href="docs/README.md">使用文档</a> |
  <a href="https://github.com/FengYing1314/WeTypeX-Next/releases">版本发布</a> |
  <a href="https://github.com/FengYing1314/WeTypeX-Next/issues">问题反馈</a> |
  <a href="https://github.com/FengYing1314/WeTypeX-Next/discussions">社区讨论</a>
</p>

> [!NOTE]
> 从原项目或其他维护分支迁移时，请先手动安装一次 [WeTypeX-Next 正式版](https://github.com/FengYing1314/WeTypeX-Next/releases/latest)，再重启 Fcitx5。已有配置和用户词库可继续使用，升级与回退见[运行时更新指南](docs/runtime-updates.md)。

## 项目来源与维护

[panxuc](https://github.com/panxuc) 创建了 [WeTypeX](https://github.com/panxuc/fcitx5-wetypex)，让 Linux 用户可以在 Fcitx5 中使用微信输入法的原版核心。原项目于 2026 年 12 月 14 日宣布停止开发和维护。感谢 panxuc 和每一位贡献者，也感谢帮助[恢复提交历史](https://github.com/FengYing1314/fcitx5-wetypex/pull/2)的社区成员。

我们从原项目停更前的[最后一次提交](https://github.com/FengYing1314/WeTypeX-Next/commit/4fa35324affddfacb7ea13fa92b34a927056d80c)继续开发，保留原始提交、作者署名和 [MIT 许可](LICENSE)。我们会改进日常输入体验，适配不同的 Linux 桌面和新版输入核心，并维护安装包与更新渠道。欢迎其他维护分支的开发者一起讨论问题、分享修复。

WeTypeX-Next 由社区独立维护和发布，与原作者及腾讯均无隶属关系。为兼容已有安装，软件包名仍为 `fcitx5-wetypex`，Fcitx5 中的输入法名称仍为 **WeTypeX**，配置和用户数据目录保持不变。

> [!IMPORTANT]
> 本项目只分发开源适配层。使用前请阅读并遵守微信输入法的许可协议。原版运行时由用户从腾讯官方渠道获取，联网服务可能包含遥测。各功能的验证情况和限制见[功能状态](docs/feature-status.md)。

## 功能概览

| 能力 | Linux 集成方式 |
| --- | --- |
| 全拼、双拼、五笔 | 原版输入核心与词典生成候选 |
| 智能拼写与云候选 | 原版本地候选与云候选合并，云端新增候选带 ☁ 标记 |
| 微信表情 | 在可识别的微信客户端中推荐，候选显示用户本机提取的原图；普通 emoji 照常可用 |
| Fcitx5 输入体验 | 原生输入法插件、内嵌预编辑、分页与选词 |
| 账户与设备 | 官方六位匹配码、确认配对、设备组和功能开关 |
| 跨设备剪贴板 | 文字与原始 PNG 图片双向同步 |
| 个人词库与常用语 | 原版词库与常用语支持设备组同步，另可导入[仅在本机使用的扩展词库](docs/configuration.md#本地扩展词库) |
| 语音输入 | PipeWire/PulseAudio 流式采集；默认原版在线识别，可按需下载腾讯、X-ASR、Qwen3-ASR、FireRedASR2 或 Fun-ASR-Nano 模型用于本地离线识别 |
| 问 AI | `=` 打开本地预览，编辑确认后发送问题并在独立窗口显示回答 |
| 隔空传送 | 官方传输码与二维码，原版 Flurry 局域网与 WXP2P 直连/中继通道 |
| V 模式 | 计算、剪贴板、常用语和符号快捷栏 |

每项功能的验证程度见[功能状态](docs/feature-status.md)。日常桌面验证主要在 Arch Linux、KDE Plasma 和 Wayland 上进行；CI 另在多个发行版容器中安装软件包并运行真实原版核心检查。

## 工作方式

WeTypeX-Next 将开源适配层与原版运行时分开安装。

- **适配层**：本仓库构建的开源软件包，包括 Fcitx5 插件、ABI 兼容宿主、设置界面和辅助命令。由包管理器或 Nix 安装。
- **原版运行时**：首次设置时从微信输入法官方下载服务获取的专有组件，校验 SHA-256 后保存在用户目录。WeTypeX-Next 的源码包和软件包都不含这些二进制文件或资源。

当前默认原版输入核心为 3.0.4.702；隔空传送模块、语音 VAD 和界面资源继续取自经过验证的 2.2.3.657 安装包。可选离线语音另行下载官方识别模型。设置中的“原版输入核心”版本只表示核心，适配层版本独立显示。

```text
应用程序
   │ Fcitx5 input context
   ▼
WeTypeX 插件 ────────── 候选、预编辑、快捷键、剪贴板
   │ 私有管道
   ▼
受限引擎宿主 ───────── 原版输入核心、词典与 Flurry/WXP2P 文件通道
   │                    │
   │ Linux ABI 适配      └─ 用户词库 / 常用语
   ▼
原版业务服务 ────────── 云候选、配对、同步、语音、AI
```

输入宿主和账户命令运行在受限子进程中：原生包使用 Bubblewrap，Flatpak 扩展使用 Flatpak 子沙箱。密码输入框不会进入原版核心、剪贴板记录或 AI。详见[架构说明](docs/architecture.md)。

## 安装

- **从源码构建**可按[安装指南](docs/installation.md#从源码构建)准备依赖。NixOS 用户请使用[本仓库的 flake](docs/installation.md#nixos)。
- **测试构建**见 [GitHub Actions](https://github.com/FengYing1314/WeTypeX-Next/actions/workflows/build.yml)。使用 Flatpak 版 Fcitx5 时，请参阅[扩展安装说明](docs/flatpak.md)。
- **正式安装包**以[本仓库的 Releases](https://github.com/FengYing1314/WeTypeX-Next/releases) 为准。也可添加[项目签名软件源](https://fengying1314.github.io/WeTypeX-Next/)，使用 Pacman、APT、DNF 或 Flatpak 安装和更新。

下列命令仅演示各格式的安装方法。请先取得对应软件包，再将示例中的文件名替换为实际文件名。

### Arch Linux

```bash
sudo pacman -U ./fcitx5-wetypex-3.0.4.702-2-x86_64.pkg.tar.zst   # ARM64: ...-aarch64.pkg.tar.zst
```

### Debian 与 Ubuntu

标准包支持 Ubuntu 22.04 及更新版本、Debian 12/13。

```bash
sudo apt install ./fcitx5-wetypex_3.0.4.702-2_amd64.deb          # ARM64: ..._arm64.deb
```

### Ubuntu 20.04

需先安装稳定版 Fcitx5 框架，见[安装指南](docs/installation.md#ubuntu-2004-legacy-deb)。

```bash
sudo apt install ./fcitx5-wetypex-legacy_3.0.4.702-2_amd64.deb   # ARM64: ..._arm64.deb
```

### Fedora 及兼容的 RPM 发行版

```bash
sudo dnf install ./fcitx5-wetypex-3.0.4.702-2.x86_64.rpm          # ARM64: ...aarch64.rpm
```

### 便携归档

```bash
sudo tar --zstd -C / -xf ./fcitx5-wetypex-3.0.4.702-2-linux-x86_64.tar.zst   # ARM64: ...-linux-aarch64.tar.zst
```

NixOS flake、源码构建、各格式的构建基线与依赖说明见[安装指南](docs/installation.md)。ARM64 的 CPU 要求和旧 CPU 兼容方式见 [ARM64 支持](docs/arm64.md)。

## 首次设置

1. 阅读并接受微信输入法的上游许可后，下载并准备默认原版运行时：

   ```bash
   fcitx5-wetypex-setup --download --accept-upstream-license
   ```

   离线环境可先导入官方 ZIP，步骤见[离线准备](docs/runtime-updates.md#离线准备)。

2. 检查运行时和本地传输通道：

   ```bash
   fcitx5-wetypex-setup --check --transport
   ```

   命令以状态 0 退出，输出中 `core_ready` 为 `true`、`missing_runtime` 和 `missing_ui` 为空即表示准备完成。

3. 重启 Fcitx5，让它加载新安装的插件：
   - KDE Plasma Wayland：在“系统设置 → 键盘 → 虚拟键盘”中先选择“无”并应用，再选择“Fcitx 5”并应用；也可以注销后重新登录。
   - X11 会话或非 KWin 托管的 Fcitx5：运行 `fcitx5 -r -d`。

   原因和验证方法见[重启 Fcitx5](docs/installation.md#重启-fcitx5)。软件包安装完成时，终端也会打印这些步骤。

4. 打开 `fcitx5-configtool`，把 **WeTypeX** 添加到当前输入法列表。

配置、原版运行时、配对身份、词库和同步状态都保存在用户目录，与 `/usr` 下的适配层分离。升级适配层不会重建账户。

## 日常使用

| 按键 | 作用 |
| --- | --- |
| `Shift` | 单独按下并松开时切换中英文 |
| `Ctrl + .` | 在当前输入框临时切换中英文标点；默认标点在设置“输入”页中选择 |
| `-` / `=`、`[` / `]` | 组合输入时上下翻页 |
| `=` | 普通输入框没有组合时，预览光标前文本，确认后提问 |
| `v` 后按空格 | 中文全拼下打开 V 快捷栏；`v1+1` 等算式直接计算 |
| `Ctrl + Win + Shift` | 启动或结束语音输入 |
| `Ctrl + Win` | 按住说话，松开结束 |

全部快捷键、输入方式、外观和同步开关可在 `fcitx5-wetypex-settings` 或 Fcitx5 自带的输入法配置页中修改，说明见[配置参考](docs/configuration.md)和[按键与输入模式](docs/input-handling.md)。Hyprland 用户请参阅 [Hyprland 兼容](docs/hyprland.md)。

常用命令：

```bash
fcitx5-wetypex-settings                  # 打开完整设置窗口
fcitx5-wetypex-setup --status            # 查看当前、默认和待应用的原版运行时
fcitx5-wetypex-setup --check --transport # 检查运行时，并测试本地 TLS 传输通道
fcitx5-wetypex-account network-info      # 检查网络组件与 ARM64 执行方式，不联网
fcitx5-wetypex-account group-info        # 查看设备组和同步功能位
fcitx5-wetypex-account pairing-code      # 生成新的六位匹配码
fcitx5-wetypex-account sync-now          # 请求同步个人词库与常用语
```

## 更新

旧版 WeTypeX 和其他维护分支的更新器仍使用各自的更新源。切换到 WeTypeX-Next 需要先手动安装本仓库构建的适配层。

- **适配层**由包管理器管理。开启“有新版本时自动更新”后，WeTypeX-Next 默认每天检查一次[本仓库的正式版本](https://github.com/FengYing1314/WeTypeX-Next/releases)，下载并校验对应软件包，再通过系统授权界面安装。Nix 用户通过 Nix 配置更新适配层。
- **原版运行时**在用户目录中更新，无需管理员授权。WeTypeX 只准备适配层兼容清单中列出的版本，并在输入、语音和请求结束后切换。

首次升级到支持运行时热更新的适配层后，需要按上文方法重启一次 Fcitx5。手动更新、回退、清理和离线导入见[运行时更新、回退与清理](docs/runtime-updates.md)。

## 数据目录

| 内容 | 默认位置 |
| --- | --- |
| 当前原版运行时（指向当前版本代） | `~/.local/share/fcitx5-wetypex/runtime` |
| 运行时版本代、数据快照与迁移前的原目录 | `~/.local/share/fcitx5-wetypex/runtime-generations` |
| 账户身份与原版业务状态 | `~/.local/share/fcitx5-wetypex/account` |
| 用户词库、常用语、语音与同步状态 | `~/.local/share/fcitx5-wetypex/state` |
| 原版界面资源 | `~/.local/share/fcitx5-wetypex/ui` |
| 官方 ZIP 与共享只读文件缓存 | `~/.cache/fcitx5-wetypex/archives` |
| 已下载的适配层更新包 | `~/.cache/fcitx5-wetypex/updates` |
| WeTypeX 配置 | `~/.config/fcitx5/wetypex.json` |

卸载软件包会保留这些用户数据。需要重新配对时，按[故障排查](docs/troubleshooting.md#重新配对)先备份再操作。

## 故障排查

```bash
fcitx5-wetypex-setup --check
fcitx5-diagnose | less
```

| 现象 | 处理 |
| --- | --- |
| 输入法列表中没有 WeTypeX | 重启 Fcitx5，再用 `fcitx5-diagnose` 检查插件搜索路径 |
| 提示核心不可用 | 运行 `fcitx5-wetypex-setup --status` 和 `--check`，按输出重新准备运行时 |
| 没有云候选 | 确认单机模式关闭，并用 `fcitx5-wetypex-account group-info` 检查设备身份 |
| 语音没有结果 | 确认默认输入设备可用，再运行 `fcitx5-wetypex-voice status`；VAD 模型缺失时按[修复语音资源](docs/voice-input.md#修复语音资源)恢复 |
| 界面缺少图标 | 运行 `fcitx5-wetypex-setup --icons-only --download --accept-upstream-license` |

更多情形见[故障排查](docs/troubleshooting.md)。

## 文档

完整目录见[文档索引](docs/README.md)。

## 参与开发

- [报告问题或提交具体功能建议](https://github.com/FengYing1314/WeTypeX-Next/issues/new/choose)时，请附上安装来源、版本或提交号、系统环境及复现步骤。请先移除日志中的账户、设备码、剪贴板和输入内容。
- 使用疑问、桌面配置和维护方向欢迎在 [Discussions](https://github.com/FengYing1314/WeTypeX-Next/discussions) 交流。
- 提交代码或文档前请阅读[贡献指南](CONTRIBUTING.md)。安全问题请按[安全策略](SECURITY.md)私密报告。

## 许可与声明

WeTypeX-Next 沿用原项目的 [MIT License](LICENSE)。libkqueue 等第三方组件保留各自的上游许可。原版程序、词典、模型、界面资源、服务和商标归各自权利人所有，不受本项目许可证覆盖；详见 [NOTICE](NOTICE)。

本项目未经腾讯或其关联公司授权或背书。项目调用官方服务完成账户、同步和联网功能，不提供绕过账户验证、伪造同步状态或替代官方服务的实现。上游协议、接口和服务可能随时变化。

如对本仓库的内容有权利方面的疑问，请[联系 WeTypeX-Next 维护者](https://github.com/FengYing1314/WeTypeX-Next/issues)。请勿在公开页面提交个人资料或敏感文件。
