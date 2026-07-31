<p align="center">
  <img src="Design/OneStep-AppIcon-Retro.png" width="180" alt="OneStep app icon">
</p>

<h1 align="center">OneStep</h1>

<p align="center">
  一步创建项目目录。<br>
  一款用模板快速生成规范文件夹结构的原生 macOS 应用。
</p>

## 功能

- 根据模板一键创建完整的多层项目目录
- 记住上次使用的保存位置和模板
- 创建、重命名、删除和编辑目录模板
- 拖拽调整文件夹的层级关系
- 使用 JSON 导入和导出模板
- 创建完成后自动在 Finder 中定位项目
- 支持浅色与深色外观
- 所有模板和设置均保存在本机

## 安装

前往 [Releases](https://github.com/Chokamin/OneStep/releases) 下载最新版本：

- `OneStep-1.0-macOS-universal.dmg`：推荐安装方式
- `OneStep-1.0-macOS-universal.zip`：解压后直接使用

当前 `v1.0.0` 为预发布版本。应用已经 Developer ID 签名，但尚未完成 Apple 公证；如果 macOS 阻止首次启动，可右键点击应用并选择“打开”。

## 使用方法

1. 输入项目名称。
2. 选择项目保存位置。
3. 选择目录模板并点击“生成文件夹结构”。

OneStep 会创建完整目录，并在 Finder 中自动定位新项目。

## 模板管理

模板编辑器支持：

- 新建和删除模板
- 修改模板名称
- 添加、重命名和删除文件夹节点
- 拖拽调整目录层级
- 导入或导出 JSON 模板
- 恢复内置默认模板

## 本地数据

OneStep 不依赖服务器。模板、最近使用的模板、保存路径和安全作用域书签均保存在 macOS 本地 `UserDefaults` 中。

## 开发

要求：

- macOS 26.1 或更高版本
- Xcode 26 或更高版本

使用 Xcode 打开：

```bash
open OneStep.xcodeproj
```

命令行构建：

```bash
xcodebuild \
  -project OneStep.xcodeproj \
  -scheme OneStep \
  -configuration Debug \
  -derivedDataPath /tmp/OneStepDerivedData \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## 技术栈

- Swift
- SwiftUI
- AppKit
- UserDefaults + Codable
