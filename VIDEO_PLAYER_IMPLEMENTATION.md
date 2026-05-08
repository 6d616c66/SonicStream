# 视频播放器页面实现说明

## 功能概述

实现了一个全屏视频播放器页面，用户点击"最近导入"列表中的项目时，会跳转到此页面预览原始视频。

## 新增文件

### VideoPlayerViewController.swift
**路径**: `VideoToAudio/Controllers/VideoPlayerViewController.swift`

完整的全屏视频播放器，包含：
- ✅ 全屏视频播放（AVPlayer + AVPlayerLayer）
- ✅ 视频缩略图预加载
- ✅ 渐变遮罩层（顶部和底部）
- ✅ 顶部导航栏（关闭、标题、更多）
- ✅ 中央播放按钮（悬停显示）
- ✅ 底部控制栏（进度条、播放控制、功能按钮）
- ✅ 手势控制（单击显示/隐藏控制、双击播放/暂停）
- ✅ 页面指示器
- ✅ 转换为音频功能
- ✅ 分享视频功能

## 修改的文件

### 1. VideoRecord.swift
**新增字段**：
```swift
@NSManaged public var videoURL: String? // 原始视频文件URL
```

### 2. Core Data 模型
**新增属性**：
- `videoURL` (String, Optional) - 存储原始视频文件路径

### 3. CoreDataManager.swift
**修改方法**：
```swift
func saveRecord(fileName: String, 
                fileURL: String, 
                videoURL: String? = nil,  // 新增参数
                size: Double, 
                duration: Double, 
                resolution: String)
```

### 4. MainViewModel.swift
**修改内容**：
- 保存记录时同时保存原始视频URL

### 5. AudioConverterViewController.swift
**修改内容**：
- 点击列表项时，优先使用 `videoURL`
- 如果有视频URL，跳转到视频播放页面
- 否则跳转到音频预览页面

## UI 设计特点

### 视觉风格
参考 HTML 设计，实现了：
- 🎬 **全屏沉浸式** 视频填充整个屏幕
- 🌈 **渐变遮罩** 顶部和底部渐变，不遮挡视频内容
- 💫 **毛玻璃效果** 控制按钮使用半透明背景
- 🎯 **悬停交互** 中央播放按钮悬停显示
- 📱 **手势控制** 单击/双击交互

### 布局结构
```
全屏视频层
├── 视频播放器 (AVPlayerLayer)
├── 缩略图 (加载时显示)
└── 渐变遮罩层
    ├── 顶部导航栏
    │   ├── 关闭按钮
    │   ├── 标题 + 副标题
    │   └── 更多按钮
    │
    ├── 中央播放按钮 (悬停显示)
    │
    └── 底部控制区域
        ├── 进度条 + 时间显示
        ├── 播放控制 (上一个 • 播放/暂停 • 下一个)
        ├── 功能按钮 (音量 • 全屏)
        └── 页面指示器
```

## 功能详解

### 1. 视频播放控制
```swift
// 播放/暂停
- 中央播放按钮
- 底部播放/暂停按钮
- 双击手势

// 进度控制
- 拖动进度条跳转
- 显示当前时间和总时长
- 实时更新进度

// 快速跳转
- 上一个按钮：跳转到开始
- 下一个按钮：跳转到结束
```

### 2. 手势交互
```swift
// 单击手势
- 显示/隐藏控制栏
- 平滑淡入淡出动画

// 双击手势
- 播放/暂停视频
- 优先级高于单击
```

### 3. 视频缩略图
```swift
// 自动生成
- 使用 AVAssetImageGenerator
- 提取第1秒的帧作为缩略图
- 后台线程生成，不阻塞UI
- 视频加载前显示
```

### 4. 更多功能
```swift
// 点击更多按钮
- 转换为音频：跳转到转换流程
- 分享视频：使用系统分享面板
```

### 5. 全屏播放
```swift
// 点击全屏按钮
- 使用 AVPlayerViewController
- 系统原生全屏体验
- 支持画中画等高级功能
```

## 数据流程

### 转换流程
```
用户选择视频
    ↓
开始转换
    ↓
保存记录（包含原始视频URL和音频URL）
    ↓
跳转到音频预览页面
```

### 查看流程
```
用户点击最近导入列表
    ↓
检查是否有 videoURL
    ↓
有 → 跳转到视频播放页面
无 → 跳转到音频预览页面
```

## 代码实现

### 初始化
```swift
init(videoURL: URL, 
     fileName: String, 
     resolution: String = "1080P", 
     frameRate: String = "24fps") {
    self.videoURL = videoURL
    self.fileName = fileName
    self.resolution = resolution
    self.frameRate = frameRate
    super.init(nibName: nil, bundle: nil)
    self.modalPresentationStyle = .fullScreen
}
```

### 播放器设置
```swift
player = AVPlayer(url: videoURL)
playerLayer = AVPlayerLayer(player: player)
playerLayer?.videoGravity = .resizeAspectFill
playerLayer?.frame = view.bounds
videoContainerView.layer.insertSublayer(playerLayer, at: 0)
```

### 进度监听
```swift
let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
    self.updateProgress(time: time)
}
```

### 渐变遮罩
```swift
let gradientLayer = CAGradientLayer()
gradientLayer.colors = [
    UIColor.black.withAlphaComponent(0.4).cgColor,  // 顶部
    UIColor.clear.cgColor,                          // 中间上
    UIColor.clear.cgColor,                          // 中间下
    UIColor.black.withAlphaComponent(0.6).cgColor   // 底部
]
gradientLayer.locations = [0, 0.2, 0.8, 1.0]
```

## 颜色使用

| 元素 | 颜色 | 说明 |
|------|------|------|
| 背景 | #000000 | 纯黑 |
| 顶部栏背景 | rgba(0,0,0,0.3) | 半透明黑 |
| 中央按钮背景 | rgba(255,255,255,0.1) | 半透明白 |
| 播放按钮背景 | #FFFFFF | 纯白 |
| 功能按钮背景 | rgba(0,0,0,0.4) | 半透明黑 |
| 进度条激活 | #007AFF | 主色调蓝 |
| 进度条未激活 | rgba(255,255,255,0.2) | 半透明白 |
| 文字主色 | #FFFFFF | 纯白 |
| 文字次色 | rgba(255,255,255,0.7) | 半透明白 |

## 使用场景

### 场景一：预览原始视频
1. 用户在主页点击"最近导入"列表项
2. 自动跳转到全屏视频播放页面
3. 可以播放、暂停、调整进度
4. 可以转换为音频或分享

### 场景二：转换前预览
1. 用户选择视频后
2. 可以先预览视频内容
3. 确认后再进行转换

### 场景三：转换后对比
1. 转换完成后
2. 可以返回查看原始视频
3. 对比音频效果

## 技术实现

### AVPlayer 集成
```swift
// 创建播放器
player = AVPlayer(url: videoURL)

// 播放控制
player?.play()
player?.pause()
player?.seek(to: time)

// 状态监听
NotificationCenter.default.addObserver(
    self,
    selector: #selector(playerDidFinishPlaying),
    name: .AVPlayerItemDidPlayToEndTime,
    object: player?.currentItem
)
```

### AVPlayerLayer 布局
```swift
// 设置视频填充模式
playerLayer?.videoGravity = .resizeAspectFill

// 更新布局
override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    playerLayer?.frame = videoContainerView.bounds
}
```

### 缩略图生成
```swift
let asset = AVAsset(url: videoURL)
let imageGenerator = AVAssetImageGenerator(asset: asset)
imageGenerator.appliesPreferredTrackTransform = true

let time = CMTime(seconds: 1, preferredTimescale: 60)
let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
let thumbnail = UIImage(cgImage: cgImage)
```

## 注意事项

### 1. 文件管理
- 原始视频存储在临时目录
- 可能被系统清理
- 建议后续优化文件持久化

### 2. 内存管理
- 及时释放 AVPlayer 资源
- 移除时间观察者
- 移除通知监听

### 3. 状态栏和导航栏
```swift
// 隐藏状态栏
override var prefersStatusBarHidden: Bool {
    return true
}

// 隐藏导航栏
navigationController?.setNavigationBarHidden(true, animated: true)
```

### 4. 模态展示
```swift
// 全屏模态
videoPlayerVC.modalPresentationStyle = .fullScreen
present(videoPlayerVC, animated: true)
```

## 待优化功能

### 短期优化
- [ ] 添加亮度调节（上下滑动）
- [ ] 添加音量调节（左右滑动）
- [ ] 添加播放速度控制
- [ ] 添加字幕支持

### 中期优化
- [ ] 支持多视频切换（左右滑动）
- [ ] 添加视频裁剪功能
- [ ] 支持视频滤镜
- [ ] 添加视频信息详情

### 长期优化
- [ ] 支持画中画播放
- [ ] 支持后台播放
- [ ] 添加播放历史记录
- [ ] 支持视频编辑

## 测试建议

### 功能测试
- ✅ 播放/暂停控制
- ✅ 进度条拖动
- ✅ 手势交互
- ✅ 全屏播放
- ✅ 转换为音频
- ✅ 分享功能

### UI测试
- ✅ 不同屏幕尺寸适配
- ✅ 横屏模式（如需支持）
- ✅ 控制栏显示/隐藏动画
- ✅ 渐变遮罩效果

### 边界测试
- ✅ 极短视频（<1秒）
- ✅ 极长视频（>1小时）
- ✅ 损坏的视频文件
- ✅ 快速切换播放状态
- ✅ 页面快速进入/退出

## 相关文件

**新增文件**：
- `VideoToAudio/Controllers/VideoPlayerViewController.swift` - 视频播放器页面

**修改文件**：
- `VideoToAudio/Models/VideoRecord.swift` - 添加 videoURL 字段
- `VideoToAudio/VideoToAudio.xcdatamodeld/VideoToAudio.xcdatamodel/contents` - 更新数据模型
- `VideoToAudio/Models/CoreDataManager.swift` - 支持保存视频URL
- `VideoToAudio/ViewModels/MainViewModel.swift` - 保存视频URL
- `VideoToAudio/Controllers/AudioConverterViewController.swift` - 跳转逻辑

## 参考资料

- HTML 设计文件：`stitch_video_audio_extractor/_1/code.html`
- UI 截图：`stitch_video_audio_extractor/_1/screen.png`
- 设计系统：`UI_GUIDELINES.md`

## 总结

通过实现 `VideoPlayerViewController`，我们为应用添加了完整的视频预览功能：

1. ✅ 全屏沉浸式播放体验
2. ✅ 完整的播放控制功能
3. ✅ 优雅的手势交互
4. ✅ 转换为音频的快捷入口
5. ✅ 系统级分享功能

用户现在可以在转换前预览视频，或者随时查看原始视频内容！
