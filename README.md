# 原生 iOS 版（苹果系统原生弹窗）

这个版本用的是**系统原生 `UIAlertController` 弹窗**——就是 iOS 自带那种毛玻璃背景、圆角卡片的对话框，带原生密码输入框，不再是网页自己画的假弹窗。视频用 `AVPlayerLayer` 全屏铺在底层循环播放。

**本次更新（全屏强化）：**
- ✅ 全屏沉浸：**隐藏状态栏**（时间/信号/电量全部不显示）
- ✅ 全屏沉浸：**隐藏底部小横条**（Home Indicator）
- ✅ 原生弹窗**无法退出**：没有取消按钮、背景触摸被拦截、切后台再回来会自动重弹、系统 dismiss 也会被拦截重弹

> 纯娱乐恶作剧应用，不联网、不读隐私、不真的锁机。解锁密码：`114514`。

## 为什么不能直接给你一个 .ipa 文件？

`.ipa` 是 iOS 原生二进制安装包，**必须在 macOS + Xcode 上编译**。当前执行环境是 Linux 沙箱，没有 Swift 编译器、没有 Xcode、没有 iOS SDK，物理上无法产出 `.ipa`。这是 Apple 封闭工具链的限制。

所以我给你的是**完整原生工程 + 一键云构建配置**：把工程推到 GitHub，云端 macOS 机器会自动编译并产出真正的 `.ipa`，你下载后侧载到 iPhone 即可。全过程不需要你自己有 Mac。

## 3 步拿到 IPA

**第 1 步：新建 GitHub 仓库并上传工程**

- 打开 <https://github.com/new>，新建一个仓库（建议设为 Private）。
- 把本目录 `virus-prank-ios` 里的**全部文件**（含隐藏的 `.github` 目录）上传到仓库根目录。
  - 网页上传：直接把文件夹拖进上传区。
  - 或命令行：
    ```bash
    cd virus-prank-ios
    git init
    git add -A
    git commit -m "init"
    git remote add origin https://github.com/你的用户名/你的仓库名.git
    git branch -M main
    git push -u origin main
    ```

**第 2 步：等云端自动编译**

- 进入仓库 → `Actions` 标签页。
- 会看到一个叫「构建原生 IPA（苹果原生弹窗版）」的工作流正在运行（push 后自动触发；没触发就点右侧 `Run workflow`）。
- 等它跑完（绿色对勾，约 3–6 分钟）。

**第 3 步：下载 IPA**

- 点进这次运行记录 → 页面底部 `Artifacts` 区域 → 下载 `VirusPrank-原生弹窗-IPA`（是个 zip）。
- 解压得到 `VirusPrank.ipa`。

> 免费 GitHub 账号即可用 Actions（每月有免费时长，这点编译绰绰有余）。

## 安装到 iPhone（侧载）

得到 IPA 后用任一工具安装（无需越狱）：

| 工具 | 平台 | 说明 |
|------|------|------|
| **爱思助手** | Win/Mac | 最简单，连数据线一键安装 |
| **Sideloadly** | Win/Mac | 免费，用 Apple ID 签名，7 天有效 |
| **AltStore** | Win/Mac | 免费，需装 AltServer |
| **牛学长 / 兔兔助手** | Win/Mac | 国内常用企业签 |

首次打开若提示"未受信任的企业级开发者"，去 `设置 → 通用 → VPN与设备管理` 里信任一下即可。

## 效果流程

1. 打开 → 「我的世界启动器」下载界面，进度条走到 100%。
2. 自动切到全屏病毒视频背景，随后弹出**系统原生对话框**："你的手机已被锁定，请输入正确密码以解锁"。
3. 背景触摸被完全拦截，弹窗没有取消按钮，只能输入密码并点"解锁"。
4. 输错 → 原生提示"密码错误"并抖动；输入 `114514` → 解锁成功。

## 自定义

- 改密码：`VirusPrank/ViewController.swift` 顶部的 `correctPassword`。
- 改弹窗文案：同文件里 `presentLockAlert()` 的 `title` / `message`。
- 换背景视频：替换 `VirusPrank/virus-bg.mp4`（H.264 编码，建议竖屏 9:16）。
- 改 App 名称：`project.yml` 里的 `CFBundleDisplayName`。

## 免责声明

仅用于个人娱乐与恶作剧，请勿用于骚扰、欺诈或任何违法用途。因使用不当造成的后果由使用者自行承担。
