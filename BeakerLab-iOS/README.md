# BeakerLab · 化学烧杯（原生 iOS SwiftUI 工程）

这是一个面向 **Apple App Store** 设计的标准原生 iOS 工程（Swift 5.9 + SwiftUI + CoreMotion + UIKit Haptics），零第三方依赖，采用数据驱动与模块化架构，便于后续持续扩展试剂库、反应引擎与实验工具。

## 目录结构

```text
BeakerLab-iOS/
├── project.yml                         # XcodeGen 工程配置（一键生成 .xcodeproj）
├── README.md
└── BeakerLab/
    ├── App/
    │   └── BeakerLabApp.swift          # App 入口、全局深色主题
    ├── Models/
    │   ├── ChemicalSubstance.swift     # 可扩展化学物质模型（含黏度、密度、试剂瓶外观、化学计量规则）
    │   └── ChemistryCatalog.swift      # A-Z 试剂库与 42+ 反应矩阵（后续可平滑迁移至 JSON）
    ├── Engine/
    │   └── FluidSimulationEngine.swift # 60fps 流体波动（含不同液体黏度/密度）、手指拨动、固液计量消耗、加热丝、火柴
    ├── Services/
    │   ├── MotionService.swift         # 原生 CoreMotion 60Hz 重力倾斜与摇晃传感器
    │   └── FeedbackService.swift       # iPhone Taptic Engine 触觉反馈（可扩展 AVFoundation 音效）
    ├── Views/
    │   ├── ContentView.swift           # 全屏纯黑烧杯主界面、顶部方程式浮窗、点哪看哪、底部滑出加热丝、新手引导
    │   ├── BeakerCanvasView.swift      # SwiftUI Canvas 60fps 高性能渲染与手势处理
    │   └── ReagentPickerSheet.swift    # A-Z 试剂面板（棕色避光瓶、胶塞碱液瓶、微雾酸瓶、3D 金属圆粒簇）
    └── Resources/
        └── Info.plist                  # App Store 标准配置（竖屏锁定、体感权限说明）
```

## 在 Mac / Xcode 上生成并运行

### 方式一：使用 XcodeGen（推荐，10 秒生成工程）
```bash
brew install xcodegen
cd BeakerLab-iOS
xcodegen generate
open BeakerLab.xcodeproj
```

### 方式二：在 Xcode 手动新建 App 工程
1. 打开 Xcode → `File` → `New` → `Project` → 选择 **iOS App**（Interface: `SwiftUI`，Language: `Swift`）。
2. 将 `BeakerLab/` 下的 `App`、`Models`、`Engine`、`Services`、`Views` 拖入工程。
3. 在 `Signing & Capabilities` 中选择你的 Apple Developer 团队，并将 `Info.plist` 中的 `NSMotionUsageDescription` 与竖屏设置同步。

## 后续扩展指南（面向 App Store 迭代）
1. **扩充化学物质库**：在 `ChemistryCatalog.swift` 新增 `SolutionSubstance` / `MetalSubstance`（或改为读取 Bundle 内 `reactions.json`），支持酸碱指示剂（酚酞、石蕊）、氧化物、沉淀盐、气体等。
2. **接入真实音效**：在 `Resources/Sounds/` 放入 `.caf` 音频（倒水、冒泡、爆鸣、火柴划燃），在 `FeedbackService.swift` 中使用 `AVAudioPlayer` 播放。
3. **升级流体渲染**：当前 1D 弹簧波浪 + 黏度/密度耦合已支持 60fps 流畅运行；后续可替换为 Metal Shader / 2D SPH 流体粒子系统，接口与 `FluidSimulationEngine` 解耦。

## 上架 App Store 检查清单
- [ ] 在 Xcode 配置唯一 `Bundle Identifier`（如 `com.yourname.beakerlab`）并绑定付费 Apple Developer 账号。
- [ ] 添加 `Assets.xcassets` 中的 `AppIcon`（1024×1024）与纯黑启动页。
- [ ] 在 App Store Connect 填写隐私政策 URL（本应用离线运行、不收集用户数据，可在 App 隐私中声明「不收集数据」）。
- [ ] 真机测试 CoreMotion 倾斜/摇晃、手指滑水、加热丝与火柴交互后，`Product → Archive` 上传至 TestFlight 与 App Store 审核。
