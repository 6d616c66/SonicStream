# VideoToAudio - MVVM 架构与 UI/UX 规划

## 目标
开发一款高品质 iOS 音频提取应用，采用 MVVM 架构，并严格遵循“SonicStream Utility”设计系统，提供现代、专业的工具级用户体验。

## 架构概览
- **Model:** 使用 `AVFoundation` 处理视频转音频逻辑。
- **ViewModel:** 负责状态管理、数据绑定及业务流处理（包括库管理与设置）。
- **View:** 基于 `UITabBarController` 的导航架构，包含转换页、库页与设置页。

## UI/UX 设计规范 (SonicStream Utility)
- **色调:** 采用深色模式，背景为纯黑 (`#000000`)，卡片区域为深板岩色 (`#1C1C1E`)。
- **字体:** 使用 Inter 字体族。
- **排版:** Display (34px/700), Headline (22px/600), Body (17px/400)。
- **间距:** 基于 4px 的流体布局，主要水平间距 20px。
- **形状:** 圆角 (Squircle) 处理，主要卡片圆角 16px。
- **交互:** 高对比度 primary blue (`#007AFF`) 作为主操作颜色。

## 组件系统
1. **FileCardView:** 带缩略图、元数据显示的列表卡片。
2. **ProgressBar:** 带有 primary blue 高亮特效的转换进度条。
3. **PrimaryButton:** Pill-shape 风格的主动作按钮。

## 实施阶段规划
### 阶段一：导航与容器重构
- 建立 `MainTabBarController`，实现“转换”、“音频库”、“设置”三项页面切换。

### 阶段二：核心界面组件化
- 开发符合设计规范的自定义 UI 组件（FileCard, ActionButton, ProgressView）。
- 统一 UI 样式属性，实现设计系统的代码复用。

### 阶段三：功能界面适配
- **转换页:** 优化视频导入流程与转换进度呈现。
- **音频库:** 实现已转换文件的管理、搜索与播放界面。
- **设置:** 提供基础的 App 配置入口。

## 验证与测试
- 像素级 UI 复核（检查间距、字号与色值）。
- 测试各 Tab 下的交互一致性。
- 确保符合 iOS 安全区 (`Safe Area`) 标准。
