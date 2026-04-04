# AirDropShaderDemo

基于这个 gist 重建的 iOS 17 SwiftUI + Metal demo：

- Gist: https://gist.github.com/dkun7944/2f793643e469029fb4e7d700f0645ffc
- Shader 逻辑沿用原始 `airdrop.metal`
- 展示层改为纯 SwiftUI 组合，不依赖外部图片资源

运行：

```bash
xcodebuild -project AirDropShaderDemo.xcodeproj -scheme AirDropShaderDemo -destination 'platform=iOS Simulator,name=iPhone 16' build
```
