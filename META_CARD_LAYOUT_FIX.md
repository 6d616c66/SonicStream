# 元数据卡片布局修复

## 问题描述

转换页面底部的元数据卡片中，采样率、比特率、目标格式等文字出现重叠现象。

## 问题原因

### 1. 约束冲突
```swift
// ❌ 问题代码
titleLabel.snp.makeConstraints { make in
    make.leading.top.equalToSuperview()
    make.bottom.equalToSuperview().offset(isLast ? 0 : -16)
}

valueLabel.snp.makeConstraints { make in
    make.trailing.centerY.equalTo(titleLabel)
    // 缺少与 titleLabel 的水平间距约束
}
```

**问题分析**：
- `titleLabel` 没有设置 `trailing` 约束，可能无限延伸
- `valueLabel` 没有设置 `leading` 约束，可能与 `titleLabel` 重叠
- 缺少两个 label 之间的最小间距约束
- 没有设置内容压缩和拉伸优先级

### 2. 间距不一致
```swift
// ❌ 问题代码
if let previous = previousView {
    make.top.equalTo(previous.snp.bottom)
} else {
    make.top.equalToSuperview().offset(16) // 第一个 row 有额外间距
}
if index == rows.count - 1 {
    make.bottom.equalToSuperview().offset(-16) // 最后一个 row 有额外间距
}
```

### 3. 缺少行高控制
- 没有明确的上下内边距
- 行高完全依赖文字高度，可能导致不一致

## 修复方案

### 1. 完善约束系统

```swift
// ✅ 修复后的代码
titleLabel.snp.makeConstraints { make in
    make.leading.equalToSuperview()
    make.top.equalToSuperview().offset(12)
    make.bottom.equalToSuperview().offset(-12)
    make.trailing.lessThanOrEqualTo(valueLabel.snp.leading).offset(-16) // 确保不重叠
}

valueLabel.snp.makeConstraints { make in
    make.trailing.equalToSuperview()
    make.centerY.equalTo(titleLabel)
    make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(16) // 最小间距16pt
}
```

**改进点**：
- ✅ `titleLabel` 添加了 `trailing` 约束，限制最大宽度
- ✅ `valueLabel` 添加了 `leading` 约束，确保最小间距
- ✅ 使用 `lessThanOrEqualTo` 和 `greaterThanOrEqualTo` 防止重叠
- ✅ 明确的上下内边距（12pt）

### 2. 设置内容优先级

```swift
// ✅ 设置压缩和拉伸优先级
titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
valueLabel.setContentHuggingPriority(.required, for: .horizontal)
```

**优先级说明**：
- `titleLabel` 低优先级：当空间不足时，标题会被压缩
- `valueLabel` 高优先级：值始终完整显示，不会被压缩
- 这确保了数值（如 "48 kHz"）始终完整可见

### 3. 统一间距管理

```swift
// ✅ 修复后的代码
for (index, row) in rows.enumerated() {
    let rowContainer = createMetaRow(title: row.0, value: row.1, isLast: index == rows.count - 1)
    metaCard.addSubview(rowContainer)
    
    rowContainer.snp.makeConstraints { make in
        make.leading.trailing.equalToSuperview().inset(16)
        if let previous = previousView {
            make.top.equalTo(previous.snp.bottom)
        } else {
            make.top.equalToSuperview() // 移除额外的 offset
        }
        if index == rows.count - 1 {
            make.bottom.equalToSuperview() // 移除额外的 offset
        }
    }
    
    previousView = rowContainer
}
```

**改进点**：
- ✅ 移除了 `setupMetaCard` 中的额外 offset
- ✅ 内边距统一在 `createMetaRow` 中管理（12pt）
- ✅ 所有行的间距一致

### 4. 添加行数限制

```swift
// ✅ 防止文字换行导致布局问题
titleLabel.numberOfLines = 1
valueLabel.numberOfLines = 1
```

## 修复后的布局结构

```
┌─────────────────────────────────────────┐
│  metaCard (玻璃卡片)                     │
│  ┌───────────────────────────────────┐  │
│  │ ↕ 12pt                            │  │
│  │ 当前采样率 ←→ (≥16pt) ←→ 48 kHz   │  │
│  │ ↕ 12pt                            │  │
│  ├───────────────────────────────────┤  │ 分隔线
│  │ ↕ 12pt                            │  │
│  │ 比特率 (CBR) ←→ (≥16pt) ←→ 320... │  │
│  │ ↕ 12pt                            │  │
│  ├───────────────────────────────────┤  │ 分隔线
│  │ ↕ 12pt                            │  │
│  │ 目标格式 ←→ (≥16pt) ←→ M4A (AAC)  │  │
│  │ ↕ 12pt                            │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

**尺寸说明**：
- 行高：24pt（12pt 上边距 + 12pt 下边距）
- 最小水平间距：16pt
- 卡片左右内边距：16pt
- 分隔线高度：0.5pt

## 约束优先级详解

### Content Compression Resistance（抗压缩优先级）
控制当空间不足时，哪个视图会被压缩。

```swift
titleLabel: .defaultLow (250)    // 优先被压缩
valueLabel: .required (1000)     // 不会被压缩
```

**效果**：
- 当标题和值的总宽度超过可用空间时
- 标题会被压缩（可能显示省略号）
- 值始终完整显示

### Content Hugging Priority（抗拉伸优先级）
控制当空间充足时，哪个视图会被拉伸。

```swift
titleLabel: .defaultLow (250)    // 会被拉伸
valueLabel: .required (1000)     // 不会被拉伸
```

**效果**：
- 当标题和值的总宽度小于可用空间时
- 标题会占据剩余空间
- 值保持其固有宽度

## 测试场景

### 1. 正常显示
```
当前采样率                    48 kHz
比特率 (CBR)                320 kbps
目标格式                  M4A (AAC)
```
✅ 文字不重叠，间距合理

### 2. 长标题
```
非常长的标题名称...          48 kHz
比特率 (CBR)                320 kbps
目标格式                  M4A (AAC)
```
✅ 标题被截断，值完整显示

### 3. 长值
```
当前采样率              192000 Hz
比特率 (CBR)            320 kbps
目标格式              M4A (AAC)
```
✅ 值完整显示，标题自动调整

### 4. 小屏幕设备（iPhone SE）
```
当前采样...              48 kHz
比特率...              320 kbps
目标格式            M4A (AAC)
```
✅ 自动适配，保持可读性

## 代码对比

### 修复前
```swift
// ❌ 问题代码
titleLabel.snp.makeConstraints { make in
    make.leading.top.equalToSuperview()
    make.bottom.equalToSuperview().offset(isLast ? 0 : -16)
}

valueLabel.snp.makeConstraints { make in
    make.trailing.centerY.equalTo(titleLabel)
}
```

**问题**：
- 没有水平间距约束
- 可能重叠
- 间距不一致

### 修复后
```swift
// ✅ 修复代码
titleLabel.snp.makeConstraints { make in
    make.leading.equalToSuperview()
    make.top.equalToSuperview().offset(12)
    make.bottom.equalToSuperview().offset(-12)
    make.trailing.lessThanOrEqualTo(valueLabel.snp.leading).offset(-16)
}

valueLabel.snp.makeConstraints { make in
    make.trailing.equalToSuperview()
    make.centerY.equalTo(titleLabel)
    make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(16)
}

// 设置优先级
titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
valueLabel.setContentHuggingPriority(.required, for: .horizontal)
```

**改进**：
- ✅ 完整的约束系统
- ✅ 防止重叠
- ✅ 统一间距
- ✅ 优先级控制

## 相关文件

**修改的文件**：
- `VideoToAudio/Controllers/ConversionViewController.swift`
  - `createMetaRow` 方法：完善约束和优先级
  - `setupMetaCard` 方法：统一间距管理

## Auto Layout 最佳实践

### 1. 完整的约束系统
每个视图都应该有明确的：
- 水平位置（leading/trailing 或 centerX）
- 垂直位置（top/bottom 或 centerY）
- 尺寸（width/height 或 intrinsic content size）

### 2. 防止重叠
使用不等式约束：
```swift
make.trailing.lessThanOrEqualTo(otherView.snp.leading).offset(-spacing)
make.leading.greaterThanOrEqualTo(otherView.snp.trailing).offset(spacing)
```

### 3. 优先级管理
当约束可能冲突时，使用优先级：
- `.required` (1000): 必须满足
- `.defaultHigh` (750): 高优先级
- `.defaultLow` (250): 低优先级

### 4. 内容优先级
- `setContentCompressionResistancePriority`: 抗压缩
- `setContentHuggingPriority`: 抗拉伸

## 总结

通过以下修复，解决了元数据卡片中文字重叠的问题：

1. ✅ 完善了约束系统，添加了水平间距约束
2. ✅ 设置了内容压缩和拉伸优先级
3. ✅ 统一了间距管理（12pt 上下内边距）
4. ✅ 添加了行数限制，防止换行
5. ✅ 使用不等式约束防止重叠

现在元数据卡片的布局清晰、整齐，在各种屏幕尺寸下都能正确显示！
