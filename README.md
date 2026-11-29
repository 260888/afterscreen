# Afterscreen


## Afterscreen 中文社区版

把旧 iMac 当作 Apple Silicon Mac 的扩展屏。**社区改版维护者 [260888](https://github.com/260888)**。项目基于 [lakystars/afterscreen](https://github.com/lakystars/afterscreen)，保留上游贡献者署名和 [MIT 许可证](LICENSE)。

### 下载与安装

按设备选择对应的 ZIP 安装包。

| 安装到 | 下载文件 | 系统要求 |
| --- | --- | --- |
| Apple Silicon MacBook 等发送设备 | [下载 Afterscreen-MacBook-Pro-Sender.zip](https://raw.githubusercontent.com/260888/afterscreen/downloads/Afterscreen-MacBook-Pro-Sender.zip) | macOS 14 或更新版本 |
| 作为屏幕的 Intel iMac | [下载 Afterscreen-Catalina-iMac-Receiver.zip](https://raw.githubusercontent.com/260888/afterscreen/downloads/Afterscreen-Catalina-iMac-Receiver.zip) | macOS 10.15 Catalina 或更新版本 |

1. 分别解压，把 App 拖进各自电脑的「应用程序」。
2. 先打开 iMac 接收端，再打开 MacBook 发送端并允许录屏及本地网络访问。两端可加入同一个 Wi-Fi，也可以使用支持的有线连接。
3. 在 MacBook 上点击菜单栏的 Afterscreen 图标，选择 iMac 并点「连接」。首次配对时，输入 iMac 显示的六位配对码。
4. 在「设置 → 语言」选择「简体中文」。在接收端按 **⌥⌘I** 可显示实时监控，按两次 **Esc** 回到 iMac 自己的桌面。

安装包使用临时签名。首次打开若被 macOS 拦下，可在系统设置中对该 App 选择「仍要打开」；Catalina 可按住 Control 点按 App，再选「打开」。更新后 macOS 可能要求重新授权录屏。

## 推荐用网线直连

想减少拖窗口或滚网页时的顿卡，建议优先用网线直连。MacBook Pro 接 **USB‑C 转千兆网口适配器**，用一根两头都是 RJ45 的 **Cat 5e 或 Cat 6 网线**连到 iMac 背面的网口。MacBook 的 Wi‑Fi 可以继续用来上网。

![MacBook Pro 经 USB-C 千兆网口转接器和网线直连 iMac 的示意图](https://raw.githubusercontent.com/260888/afterscreen-cn/fae481026751e0907fd2a7ce6b9bdade459b50de/assets/ethernet-direct.png)

### Wi‑Fi 和网线实测

测试设备为 M5 Pro MacBook Pro 和 2013 年末 27 英寸 iMac。两条链路同时各测 30 次。

| 网络往返延迟 | Wi‑Fi | 网线直连 |
| --- | ---: | ---: |
| 平均 | 24.7 ms | **1.6 ms** |
| 最高 | 143.3 ms | **10.7 ms** |
| 丢包 | 0 / 30 | 0 / 30 |

这次网线协商在 **100 Mbps**，平均网络往返延迟仍低了约 **94%**。这些是 Ping 往返读数，屏幕上的操作延迟还包括采集、编码、解码与显示。通过 USB‑C 网口转接器连接时，软件有时会显示「USB」，画面仍可走网线。

[English wired setup and test results](https://github.com/260888/afterscreen-cn#wired-ethernet-is-recommended)

### 改版功能

- 两端新增简体中文，保留英语与韩语。发送端设置页和接收端菜单都显示改版署名。
- 自动、高帧率和低延迟模式。Wi-Fi 低延迟模式在重新连接时把动态视频层限制在 1080p，桌面仍可使用面板原生分辨率。
- 实时监控当前链路、采集／发送／显示帧率，以及 TCP 往返延迟。TCP 往返延迟是网络读数，完整的鼠标到画面延迟还包括采集、编码、解码和上屏。
- 在扩展模式下，任意方向来回晃鼠标三次可切换指针所在的屏幕（每段指针在屏幕上移动至少 3 厘米，距离无上限），拖拽时不触发。
- 可启用「在扩展屏打开应用」。此功能需要 MacBook 的辅助功能权限，并依赖应用激活事件及应用窗口允许移动。

### 从源码构建

在 Apple Silicon Mac 上使用带 Intel Swift 兼容库的 Xcode 工具链，运行 `zsh scripts/package_apps.sh`。接收端的 Intel 切片已通过 Rosetta 启动检查。实际串流帧率和延迟取决于设备和网络。

[中文版更新日志 / Changelog](CHANGELOG.md)

The documentation below describes upstream Afterscreen. For English installation instructions specific to the community edition, see the [English guide](https://github.com/260888/afterscreen-cn#english).

[한국어](README.ko.md)

Use an iMac as a display for your Apple Silicon Mac, extended or mirrored, at the iMac's own resolution: up to 5120 × 2880 at 60 fps.

iMacs from late 2014 on have no Target Display Mode. Afterscreen gives them, and older iMacs too, a second life as a display. It is two menu bar apps, one on each Mac, connected by a cable or Wi-Fi. There is no capture card, no driver and no third-party library.

https://github.com/user-attachments/assets/3697271a-2277-4654-8ac2-8207e01cdc76

## Why Afterscreen

- **Sharp text at full resolution.** On a fast cable the screen goes out as GPU texture blocks, not as video, and the iMac's GPU draws them directly. There is no video decoder on the path, so there is no codec delay.
- **Any connection.** Thunderbolt, a USB-C cable, Ethernet or Wi-Fi. On slower links only the moving parts of the screen go out as video. Still parts stay at full resolution.
- **The fastest link, kept up to date.** Afterscreen picks the fastest link to the iMac. Plug in a cable mid-session and the stream moves to it between two frames, with no reconnect. If a link drops, the session continues over another one, and your windows stay where they are.
- **Old Macs welcome.** The receiver runs on macOS 10.15 Catalina or newer, Intel or Apple Silicon. Besides iMacs, a MacBook, a Mac mini or a Mac Pro with a monitor can also receive.
- **It feels like one display.** The Mac's sound plays on the iMac's speakers at the Mac's volume. The iMac's brightness follows the Mac's built-in display, matched in nits.

## Features

- **Display:** Extend or mirror. Four sizes, from Larger text to Most space. On a MacBook receiver, the stream fills the screen below the camera notch.
- **Picture:**
  - Gradient smoothing for 8-bit banding.
  - 10-bit output, and bicubic scaling when the stream is smaller than the panel.
  - Resolution and video bitrate follow the measured link.
- **Connection:**
  - Connects automatically to the last receiver, including after sleep.
  - On Ethernet and Wi-Fi, a receiver takes only Macs paired with it by a 6-digit code. Thunderbolt and USB cables connect without pairing.
- **Power:**
  - Connecting and disconnecting play a tile effect. Covering the screen, the stream opens over the iMac's desktop and closes back to it.
  - The sender can put the receiver to sleep or shut it down when you disconnect.
  - Closing a MacBook's lid on power keeps streaming.
- **Receiver settings from the sender:**
  - While connected, the sender's menu changes how and where the iMac shows the stream, its effect and what it shows with no sender. It also shows or hides the iMac's HUD.
  - Which connections the iMac accepts, its pairings and its permission to shut down are set on the iMac only.
- **Tools:**
  - A quality test that measures what your link sustains.
  - A live menu of link, throughput, latency, frame rates and resource use on both Macs.
- **Languages:** English and Korean. The iMac follows the language chosen on the sender, the system language by default.

<p align="center">
  <img src="assets/menu.png" width="380" alt="The sender's menu while streaming over Thunderbolt: link quality, throughput, latency, and 5120 × 2880 at 60 fps">
  <img src="assets/settings.png" width="380" alt="The sender's settings, with the iMac's own settings below">
</p>

## Performance

Measured with a 2017 27-inch 5K iMac (iMac18,3) receiving from an M5 Pro MacBook Pro:

| Link | Full-screen motion |
|---|---|
| Thunderbolt Bridge | 5K at 60 fps |
| USB-C cable (USB networking) | 5K at 60 fps |
| Gigabit Ethernet, direct cable | 5K at 60 fps, motion as 4K HEVC video |
| Wi-Fi | 15–60 fps, depending on the network |

## Requirements

**Sender:** an Apple Silicon Mac with macOS 14 Sonoma or newer. Sound on the iMac needs macOS 14.2. The app asks for Screen Recording, Local Network and, for sound, System Audio Recording.

**Receiver:** any Mac with macOS 10.15 Catalina or newer. All of them can use Wi-Fi. Cable links:

| Receiver | Cable links |
|---|---|
| iMac 2017–2020, iMac Pro | Thunderbolt 3, USB-C, Ethernet |
| iMac 2012–2015 | Thunderbolt 1 or 2 through Apple's Thunderbolt 3 to Thunderbolt 2 adapter, Ethernet |
| Apple Silicon iMac | Thunderbolt, USB-C, Ethernet where fitted |
| MacBook, Mac mini, Mac Pro | Thunderbolt or USB-C (Thunderbolt 1 and 2 through the adapter), Ethernet |

Tested on a 2017 27-inch 5K iMac over all four links. Other models meet the requirements but have not been tested yet.

## Getting started

1. From [Releases](https://github.com/lakystars/afterscreen/releases), download `Afterscreen-<version>.zip` (the sender) and `Afterscreen-Receiver-<version>.zip` (the receiver).
2. Unzip them. Move **Afterscreen** to Applications on the Apple Silicon Mac, and **Afterscreen Receiver** to Applications on the iMac.
3. Connect the Macs with a Thunderbolt, USB-C or Ethernet cable, or put them on the same Wi-Fi.
4. On the iMac, open **Afterscreen Receiver** and allow Local Network access when asked.
5. On the Apple Silicon Mac, open **Afterscreen** and allow Local Network access and Screen Recording.
6. Click the Afterscreen menu bar icon and choose **Connect** next to the iMac.

On the iMac, pressing Esc twice stops the session, and ⌥⌘I shows a heads-up display.

While connected, macOS treats the Mac's screen as shared and hides notification banners and their sounds. To keep them, allow notifications when mirroring or sharing the display in System Settings → Notifications.

### First launch

The release builds are not notarized by Apple, so macOS warns the first time you open them.

- **macOS 15 or newer:** open the app once, then click **Open Anyway** in System Settings → Privacy & Security.
- **macOS 14 or older:** Control-click the app, choose **Open**, then click **Open** again.

The builds are signed ad hoc, so Screen Recording and Local Network access do not carry over to a new version. macOS may ask again, or show the switch on while access is not applied. In that case, in System Settings → Privacy & Security, remove Afterscreen from the list, then add it again or allow it when macOS asks. Where the list has no remove button, turn Afterscreen off and on.

To build the apps yourself, see [Build](#build).

## Build

Requires Xcode on an Apple Silicon Mac.

```sh
zsh scripts/build_apps.sh
```

This builds `build/Afterscreen.app` (the sender) and `build/Afterscreen Receiver.app` (the receiver, universal).

The apps are signed with `AFTERSCREEN_SIGN_IDENTITY` when it is set, else with your Apple Development identity. Without either, they are signed ad hoc, and macOS asks for the permissions again after every build.

Tests:

```sh
swift test --package-path Core
swift test --package-path Sender
swift test --package-path Receiver
```

## Limitations

- The iMac's keyboard and mouse are not passed to the Mac.
- Wi-Fi quality depends on the network. Latency spikes show as brief pauses, and a cable avoids them.
- Full-screen video in Chrome on a virtual display runs at about 45–60 fps. Safari holds 60 fps.

## License

MIT. See [LICENSE](LICENSE).

iMac, Mac and macOS are trademarks of Apple Inc. Thunderbolt is a trademark of Intel Corporation. Afterscreen is not affiliated with or endorsed by Apple.

The demo video shows Big Buck Bunny © 2008 Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
