# AuraGlow ✨

> AI 个人色彩与气场分析师 - 发现属于你的季节色彩

![平台](https://img.shields.io/badge/平台-iOS%2016%2B-blue)
![Swift](https://img.shields.io/badge/swift-5.0%2B-orange)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-green)
![许可证](https://img.shields.io/badge/许可证-MIT-lightgrey)

## 📱 关于项目

AuraGlow 是一款 AI 驱动的个人造型师应用，通过分析用户自拍来确定其**季节色彩类型**（春、夏、秋、冬）和**Aura气场**。专为追求风格建议和"氛围感"的 Gen Z 和千禧一代打造。

## ✨ 核心功能

- 📸 **智能相机** - 实时人脸检测和光线分析
- 🎨 **色彩分析** - RGB 到 LAB 色彩空间转换，精准肤色检测
- 🌸 **四季分类** - 春、夏、秋、冬色板匹配
- 💫 **高级UI** - 暗黑模式、霓虹渐变、玻璃拟态效果
- 💎 **免费增值模式** - 免费基础结果 + 高级订阅解锁完整功能

## 🛠 技术栈

| 技术 | 用途 |
|------|------|
| Swift 5+ | 编程语言 |
| SwiftUI | UI 框架 |
| MVVM | 架构模式 |
| AVFoundation | 相机功能 |
| Vision | 人脸检测 |
| StoreKit 2 | 应用内购买 |

## 📁 项目结构

```
AuraGlow/
├── App/                    # 应用入口和导航
├── Models/                 # 数据模型
├── ViewModels/             # 业务逻辑 (MVVM)
├── Views/                  # UI 组件
│   ├── Onboarding/         # 引导页
│   ├── Camera/             # 相机界面
│   ├── Analysis/           # 分析动画
│   ├── Results/            # 结果展示
│   ├── Paywall/            # 付费墙
│   └── Components/         # 通用组件
├── Services/               # 核心服务
│   ├── ColorAnalyzerService.swift  # 色彩分析引擎
│   └── PurchaseService.swift       # 订阅服务
└── Utils/                  # 工具类和常量
    ├── Extensions/         # Swift 扩展
    └── Constants.swift     # 全局常量
```

## 🚀 快速开始

### 环境要求

- Xcode 15+
- iOS 16.0+
- Swift 5.0+

### 安装步骤

1. 克隆仓库
```bash
git clone https://github.com/YOUR_USERNAME/AuraGlow.git
```

2. 在 Xcode 中打开
```bash
cd AuraGlow
open AuraGlow.xcodeproj
```

3. 在 `Info.plist` 中添加相机权限
```xml
<key>NSCameraUsageDescription</key>
<string>AuraGlow 需要相机权限来分析您的独特色彩档案</string>
```

4. 编译运行
```
Cmd + R
```

## 🎨 色彩分析算法

```
自拍照 → 人脸检测 → 肤色采样（脸颊/额头）
    → RGB 转 LAB → 色调分析
    → 对比度判定 → 季节分类
```

| 色调 | 对比度 | 季节 |
|------|--------|------|
| 暖色调 | 高/中 | 🍂 秋季型 |
| 暖色调 | 低 | 🌸 春季型 |
| 冷色调 | 高/中 | ❄️ 冬季型 |
| 冷色调 | 低 | ☀️ 夏季型 |

## 💰 商业模式

- **免费版**: 基础季节结果 + 3个最佳颜色
- **高级版** ($6.99/周): 完整色板、避免颜色、虚拟试穿、无限扫描

## 📋 开发阶段

| 阶段 | 内容 | 状态 |
|------|------|------|
| Phase 1 | 项目结构 + MVVM架构 | ✅ 完成 |
| Phase 2 | 智能相机 + 人脸检测 | ✅ 完成 |
| Phase 3 | 色彩分析引擎 | ✅ 完成 |
| Phase 4 | 高级UI设计 | ✅ 完成 |
| Phase 5 | StoreKit 订阅集成 | ✅ 完成 |

## 📄 许可证

本项目采用 MIT 许可证。

## 🤝 贡献

欢迎贡献代码！请随时提交 Pull Request。

---

Made with 💜 by AuraGlow Team
 # 1. 进入项目目录
  cd "E:\独立开发\dream\AuraGlow"

  # 2. 登录 GitHub CLI（如果还没登录）
  gh auth login

  # 3. 初始化 Git 并创建仓库
  git init
  git add .
  git commit -m "feat: AuraGlow MVP 完成 - AI个人色彩分析应用"

  # 4. 创建 GitHub 仓库并推送
  gh repo create AuraGlow --private --source=. --push