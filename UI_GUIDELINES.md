# SonicStream Utility UI 组件规范

本规范基于 `DESIGN.md`，用于指导本项目内自定义 UI 组件的开发与样式的统一。

## 1. 核心视觉属性
- **背景色**: 纯黑 `#000000` (Level 0)。
- **容器色 (Cards)**: 暗板岩色 `#1C1C1E` (Level 1)。
- **Primary Color**: 电光蓝 `#007AFF` (用于主操作按钮)。
- **圆角 (Squircle)**:
  - 容器 (Cards): `16px` (1rem)
  - 按钮 (Buttons): `8px` (0.5rem) 或 Pill-shape (`full`)

## 2. 字体规范 (Inter)
| 类型 | 字号 (px) | 字重 | 行高 (px) |
| :--- | :--- | :--- | :--- |
| **Display** | 34 | 700 (Bold) | 41 |
| **Headline** | 22 | 600 (Semibold) | 28 |
| **Subhead** | 17 | 600 (Semibold) | 22 |
| **Body-LG** | 17 | 400 (Regular) | 24 |
| **Body-SM** | 15 | 400 (Regular) | 20 |
| **Label-Caps**| 12 | 600 (Semibold) | 16 |
| **Mono-Data** | 13 | 500 (Medium) | 18 |

## 3. 通用组件规范

### 3.1 容器 (Cards)
- **外观**: 使用 `surface-container` (`#1C1C1E`) 或 `surface-container-high` (`#2A2A2C`) 作为背景色。
- **边框**: 使用 `0.5pt` 的内部描边 (`#FFFFFF` with 10% alpha)，而非阴影。
- **圆角**: `16px`。

### 3.2 按钮 (Buttons)
- **Primary Action (Convert/Add)**:
  - 样式: Pill-shape 风格，Primary Blue (`#007AFF`) 背景，白色文字。
  - 交互: 点击时保持轻微的 `scale` 缩放反馈。
- **Secondary Action (Preview/Play)**:
  - 样式: 极简风格，使用 SF Symbols 图标。

### 3.3 间距 (Fluid Grid)
- **Base Unit**: `4px`。
- **Margin Main**: `20px` (页面左右边距)。
- **Stacking**: 
  - 相关组件 (如标题+元数据): `8px`
  - 主要段落间距: `16px` 或 `24px`

## 4. 开发指南
- 始终使用 `SnapKit` 进行布局，确保符合 `Safe Area` 限制。
- 颜色应通过 `UIColor` 或 Asset Catalog 定义，并引用规范中提供的十六进制值。
- UI 组件应以模块化方式存放于 `Views/` 目录，并支持 `configure` 方法进行数据注入。
