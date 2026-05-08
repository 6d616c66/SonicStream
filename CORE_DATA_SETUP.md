# Core Data 设置说明

## 问题原因
应用崩溃是因为缺少 Core Data 模型文件（.xcdatamodeld），导致 `VideoRecord` 实体无法被正确创建。

## 已完成的修复

### 1. 创建了 Core Data 模型文件
- 路径：`VideoToAudio/VideoToAudio.xcdatamodeld/VideoToAudio.xcdatamodel/contents`
- 定义了 `VideoRecord` 实体及其所有属性

### 2. 优化了 CoreDataManager
- ✅ 添加了详细的日志输出
- ✅ 改进了错误处理
- ✅ 添加了 `deleteRecord` 方法
- ✅ 限制查询结果为最近20条记录

### 3. 优化了 MainViewModel
- ✅ 添加了实际的文件大小计算
- ✅ 添加了视频时长获取
- ✅ 添加了智能分辨率识别（4K/2K/1080P/720P等）
- ✅ 改进了错误处理

### 4. 优化了 AudioConverterViewController
- ✅ 添加了转换状态的UI反馈
- ✅ 显示"转换中"提示
- ✅ 显示成功/失败提示
- ✅ 转换完成后自动刷新统计数据

## ⚠️ 重要：在 Xcode 中添加模型文件

由于 Core Data 模型文件需要在 Xcode 项目中正确注册，请按以下步骤操作：

### 方法一：在 Xcode 中手动添加（推荐）

1. 在 Xcode 中打开项目
2. 右键点击 `VideoToAudio` 文件夹
3. 选择 `New File...`
4. 选择 `Data Model`（在 Core Data 分类下）
5. 命名为 `VideoToAudio`（不要加扩展名）
6. 点击 Create

7. 在打开的模型编辑器中：
   - 点击底部的 `Add Entity` 按钮
   - 将实体命名为 `VideoRecord`
   - 在 `Class` 字段填写：`VideoRecord`
   - 勾选 `Manual/None` 代码生成选项

8. 添加以下属性（点击 `+` 按钮）：
   | 属性名 | 类型 | 可选 |
   |--------|------|------|
   | id | UUID | ✓ |
   | fileName | String | ✓ |
   | fileURL | String | ✓ |
   | fileSize | Double | ✓ |
   | duration | Double | ✓ |
   | resolution | String | ✓ |
   | importDate | Date | ✓ |

### 方法二：添加已创建的文件到项目

1. 在 Finder 中找到 `VideoToAudio/VideoToAudio.xcdatamodeld` 文件夹
2. 将整个文件夹拖入 Xcode 的 `VideoToAudio` 组中
3. 确保勾选 `Copy items if needed`
4. 确保 Target 选择了 `VideoToAudio`

## 验证设置

1. 清理项目：`Product` → `Clean Build Folder` (⇧⌘K)
2. 重新编译项目：`Product` → `Build` (⌘B)
3. 运行应用并尝试从相册选择视频
4. 检查 Xcode 控制台的日志输出：
   - 应该看到 `✅ Core Data store loaded`
   - 转换成功后应该看到 `✅ Record saved`

## 测试功能

转换完成后，应用会：
1. 显示"转换中"提示框
2. 自动计算文件大小（MB）
3. 自动获取视频时长
4. 自动识别视频分辨率
5. 保存到 Core Data
6. 显示成功提示
7. 刷新统计数据和列表

## 故障排除

如果仍然崩溃：
1. 确认模型文件已添加到项目 Target
2. 确认模型文件名为 `VideoToAudio.xcdatamodeld`
3. 确认实体名为 `VideoRecord`
4. 清理 Derived Data：`Xcode` → `Preferences` → `Locations` → 点击 Derived Data 路径旁的箭头 → 删除项目文件夹
5. 重启 Xcode 和模拟器

## 新增功能

### 智能分辨率识别
```swift
4K:    2160P 及以上
2K:    1440P - 2159P
1080P: 1080P - 1439P
720P:  720P - 1079P
480P:  480P - 719P
其他:  显示实际像素值
```

### 文件大小计算
- 自动获取转换后的音频文件实际大小
- 统计数据以 GB 为单位显示

### 视频时长
- 使用 AVAsset 获取准确的视频时长
- 保存到数据库供后续使用
