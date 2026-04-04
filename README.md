# AirDropTransferEffect

一个基于 iOS 17 `SwiftUI + Metal Shader` 的 AirDrop 接收动画 Demo。

效果参考这个 gist，并在工程里做了可运行接入与性能收敛：

- 原始参考: [dkun7944/airdrop gist](https://gist.github.com/dkun7944/2f793643e469029fb4e7d700f0645ffc)
- 技术栈: `SwiftUI`, `Metal`, `layerEffect`, `TimelineView`
- 平台: `iOS 17+`

## 功能

- AirDrop 接收动画播放
- Metal shader 驱动的形变、发光、波纹效果
- 支持从系统相册选择背景图
- 空闲状态不持续渲染，降低功耗和卡顿

## 性能优化

当前版本针对移动端做了基础优化：

- shader 只在播放动画时启用
- `TimelineView` 降为较稳妥的刷新频率
- `maxSampleOffset` 收紧，减少额外采样区域
- 模糊重采样次数从高负载配置降到可用范围

如果你要继续压榨性能，优先调这几个点：

- `AirDropShaderDemo/airdrop.metal` 里的 `directions`
- `AirDropShaderDemo/airdrop.metal` 里的 `quality`
- `AirDropShaderDemo/ContentView.swift` 里的 `maxSampleOffset`
- `AirDropShaderDemo/ContentView.swift` 里的 `TimelineView` 刷新频率

## 项目结构

```text
AirDropShaderDemo/
├── App.swift
├── ContentView.swift
├── airdrop.metal
└── Assets.xcassets
```

## 本地运行

### 模拟器

```bash
xcodebuild \
  -project AirDropShaderDemo.xcodeproj \
  -scheme AirDropShaderDemo \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,id=9BA6FF89-735C-4B8F-904B-308E27B80337' \
  -derivedDataPath ./.DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  build
```

### 真机

真机运行前需要：

- 在 Xcode 登录 Apple ID
- 配置可用的 `Development Team`
- 为当前 `Bundle Identifier` 生成开发签名

如果自动签名报错，一般是这两类问题：

- Xcode 当前没有登录有效开发者账号
- Team 没有对应的 provisioning profile

## 相册背景图

App 内已提供“选择背景图”入口。

使用方式：

1. 打开 App
2. 点击“选择背景图”
3. 从系统相册选择一张图片
4. 再点击“播放动画”

## 说明

- 当前仓库里的承载画面是本地 SwiftUI 生成/相册导入方案，不依赖外部图片资源
- 核心动画仍由 `airdrop.metal` 驱动
- 如果你有原始素材图，可以直接替换当前背景层，不需要重写 shader
