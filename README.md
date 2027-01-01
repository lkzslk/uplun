# 脆皮捏捏乐

一个解压捏捏乐小游戏：透明捏捏袋里装着食物捏捏乐，手指按住拖动挤压，脆皮开裂成碎片、流心/奶油内馅被挤得摊开，松手也不会完全回弹。共 24 款食物，分脆皮 / 奶糯 / 果香 / 混搭四类，捏过一款图鉴里就打一个勾，进度保存在手机里。带合成脆皮声和震动，声音、震动都能关。

游戏本体是单个 HTML 文件（`game/index.html`，无外链资源），iOS App 只是一个 SwiftUI + WKWebView 壳，把这个文件打包进 App 里离线运行。

## 怎么拿到 IPA

这个仓库用 GitHub Actions 在 macOS 上打包**未签名** IPA：

1. 把代码推到 GitHub 仓库的 `main` 分支，或者在仓库的 Actions 页面手动运行 **Build unsigned IPA**。
2. 等构建跑完，在那次运行的页面底部下载 artifact：`Nienie-unsigned-ipa`。
3. 解压下载的 zip，里面就是 `Nienie-unsigned.ipa`。

未签名 IPA 不能直接点开安装，必须用你自己的 Apple ID 签名，这一步在 AltStore 里完成。

## 用 AltStore 签名安装

前提：iPhone 上已经装好 AltStore，电脑上装好 AltServer（Windows / Mac 都行），手机和电脑连同一个 Wi-Fi。AltStore 的安装方法看官网 altstore.io。

1. 把 `Nienie-unsigned.ipa` 传到 iPhone 上（隔空投送、微信文件、iCloud 云盘都可以），或者放在电脑上待会儿选。
2. 打开 AltStore，底部切到 **My Apps**。
3. 点左上角 **+**，选择 `Nienie-unsigned.ipa`。
4. AltStore 会用你登录的 Apple ID 给它签名并安装，过程中可能要输 Apple ID 密码（这是 AltStore 自己的流程，只在你手机和电脑之间走）。
5. 装好后桌面会出现「脆皮捏捏乐」。第一次打开如果提示不受信任的开发者，去 iPhone 的 **设置 → 通用 → VPN与设备管理**，点你的 Apple ID，选「信任」。

签名时 AltStore 会自动改 bundle id，所以工程里写的 `com.naiwa.nienie` 不用管。

## 免费签名 7 天过期

用免费 Apple ID 签的 App 只有 **7 天**有效期，过期后点开会闪退/打不开，游戏存档（图鉴进度）不会丢。

续签方法：手机和电脑连同一个 Wi-Fi、电脑上 AltServer 开着，打开 AltStore → My Apps → 点「脆皮捏捏乐」旁边的续签按钮（或下拉刷新全部）。续一次又管 7 天。AltStore 一般会在后台自动续，但前提是它能连上 AltServer，所以隔几天让手机和电脑在同一个 Wi-Fi 下待一会儿最稳。

免费 Apple ID 同时最多只能签 3 个自签 App（AltStore 本身占一个），装不下时先删掉不用的。

## 工程结构

```
game/index.html                 游戏本体（单文件，Canvas + WebAudio）
Sources/NienieApp.swift         SwiftUI 入口
Sources/ContentView.swift       WKWebView 壳 + 原生震动接收
Assets.xcassets/                App 图标
project.yml                     XcodeGen 工程定义（生成 Nienie.xcodeproj）
.github/workflows/build-ipa.yml GitHub Actions 未签名打包
```

本地有 Mac 的话也可以自己构建：`brew install xcodegen && xcodegen generate`，然后用 Xcode 打开 `Nienie.xcodeproj`。

## 说明

- 全部素材和代码都是自己画、自己写的，没有用任何原作素材。
- 游戏离线可玩，不联网、不收集数据，图鉴进度只存在本机。
- 要求 iOS 15 或更高，竖屏。
