# 更新日志 · Changelog

## 2026-12-02

### 中文

- 新增「接收端位置」，可选择 iMac 位于 MacBook 左侧或右侧。
- 晃动三次切屏后，鼠标会从符合实际摆放的边缘进入；选择「接收端在左」时，从 MacBook 左侧切出并从 iMac 右侧进入，返回方向相反。
- 方向设置立即生效，只需更新 MacBook 发送端；iMac 接收端保持兼容。
- 修正方向设置：现在会同步调整 macOS 的虚拟屏幕排列；晃动切屏恢复为在两块屏幕上保持相同的相对位置，而不是固定落到边缘。

### English

- Added a Receiver Position setting for placing the iMac to the left or right of the MacBook.
- After the three-shake switch, the pointer now enters from the edge matching the physical arrangement. With Receiver on the Left, it leaves the MacBook's left side and enters the iMac from its right side; the return direction is reversed.
- The setting applies immediately. Only the Mac sender needs updating; the existing iMac receiver remains compatible.
- Fixed Receiver Position so it also arranges the macOS virtual display. Shake switching again preserves the pointer's relative position instead of forcing it to an edge.

## 2026-11-29

### 中文

- 手动选择有线连接后，唤醒和断线重连会等待该链路恢复，期间不会自动切到 Wi-Fi。

- 晃鼠标切屏现在需要来回晃动三次，横向、纵向和斜向都可以。按屏幕上的指针位移计算，每段至少 3 厘米，距离无上限。速度不限，拖拽时不触发。
- 提供中英双语的项目介绍和安装指南。
- 这次只需更新 MacBook 发送端，iMac 接收端可继续使用原有版本。

### English

- Manually selecting a wired connection locks it across wake and reconnect. The sender waits for that link instead of automatically falling back to Wi-Fi.

- Pointer switching now requires three back-and-forth motions in any orientation. Each leg is at least 3 cm of on-screen pointer travel, with no upper limit. There is no speed requirement, and dragging does not trigger the gesture.
- The project overview and setup guide are available in Chinese and English.
- Update the Mac sender only. The existing iMac receiver remains compatible.
