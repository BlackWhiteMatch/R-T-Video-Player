# 踩坑与排错记录（Troubleshooting）

本文档按 **现象 -> 根因 -> 解决方案** 记录 **R&T Video Player** 在 Qt 6 + QML 实战开发中真实遇到并解决的典型工程问题。

---

## 1. Qt 6 `MultiEffect` 图标染色失效 & 遮罩边缘发粗带锯齿

### 现象
1. 使用 `MultiEffect { colorization: 1.0; colorizationColor: "#FFFFFF" }` 给 Lucide SVG 图标染纯白或主题蓝时，图标始终显示为**纯黑色**；
2. 改用 `maskEnabled: true` 遮罩染色后，颜色正确了，但图标线条和圆角封面边缘显得**发粗臃肿、带有锯齿**，不够圆润。

### 根本原因
1. **染色失效**：`MultiEffect.colorization` 底层按**原图亮度 × 目标色**进行计算；Lucide SVG 默认 `stroke="currentColor"` 渲染为纯黑（亮度 = `0`），因此 `0 × 任何颜色 = 0`，永远无法染亮。
2. **边缘锯齿发粗**：`MultiEffect` 开启 `maskEnabled: true` 时，**默认的 `maskSpreadAtMin` 为 `0.0`**（硬二值阶跃裁切，关闭了抗锯齿过渡），会把原图抗锯齿边缘的所有半透明像素直接拉成 100% 不透明，导致圆形图标发胖、圆角锯齿；再加上 Lucide 原始 `stroke-width="2"` 在小尺寸（16px）下视觉偏粗。

### 解决方案
1. 反转思路：**底层放纯色 `Rectangle { color: root.color }` 作为 `source`，让 SVG `Image` 仅提供 Alpha 形状作为 `maskSource`**，彻底摆脱原图亮度限制；
2. 在所有 `MultiEffect` 遮罩（`Icon.qml`、`VideoCard.qml`、`TitleBar.qml`）显式开启线性抗锯齿过渡：
   ```qml
   maskEnabled: true
   maskSource: img
   maskThresholdMin: 0.5
   maskSpreadAtMin: 1.0
   ```
3. 将 Lucide SVG 图标统一收细至 `stroke-width="1.5"`，视觉更轻盈锐利。

---

## 2. QML `ColorAnimation` 悬停从透明变浅灰时“闪一下黑”

### 现象
窗口控制按钮（`—` `□` `×`）常态为 `"transparent"`，悬停时通过 `ColorAnimation` 过渡到浅灰 `#EEF2F7`，肉眼明显看到按钮先闪一下暗黑再变成浅灰。

### 根本原因
在 QML 中，`"transparent"` 等价于 **透明黑 `rgba(0, 0, 0, 0)`**。动画插值到 50% 时会计算出 `rgba(119, 121, 123, 0.5)` 的脏暗灰色。

### 解决方案
常态不使用 `"transparent"`，而是使用 Qt 6 提供的 **`Qt.alpha(hoverColor, 0)`**（与目标色同 RGB、仅 Alpha 为 0），让动画只做纯透明度淡入淡出，彻底消除闪黑。

---

## 3. 无边框圆角窗口：最大化失效回弹、外阴影被裁切与圆角失效

### 现象
1. 点击最大化时窗口瞬间弹回原大小；
2. `Rectangle` 设了 `radius: 12; clip: true` 且加了 `MultiEffect` 阴影，但四个角仍是尖角且阴影不可见。

### 根本原因
1. **最大化回弹**：将 `ApplicationWindow.width` 动态绑定为 `1280 + shadowMargin * 2`；点击最大化触发 `visibility` 变更 -> `shadowMargin` 从 `14` 变为 `0` -> QML 属性绑定立刻重新求值把窗口强行缩回 `1280`。
2. **`clip: true` 不裁圆角**：Qt Quick 的 `clip: true` 仅做直角包围盒裁剪，子元素背景与父级 `border` 也会按绘制顺序互相遮盖（`z` 仅对同级兄弟生效，无法让父级盖住子级）。
3. **外阴影被裁切**：窗口外围未留透明 `margins`，阴影超出 OS 窗口边界被直接裁掉；对整个主窗口开 `layer.enabled` 还会导致文字离屏光栅化发糊。

### 解决方案
1. 窗口 `width` / `height` 设为静态初始值（如 `1308 × 788`），不绑定到 `shadowMargin`；
2. 外层 `windowFrame` 四周缩进 `anchors.margins: window.shadowMargin`（最大化时归 `0`），背后放独立隐形圆角底板 `shadowSource` + `MultiEffect { autoPaddingEnabled: true; shadowEnabled: true }`；
3. 利用 Qt 6 独立四角圆角（`topLeftRadius` / `bottomRightRadius` 等）实现无开销真圆角。

---

## 4. `GridView` 响应式列数少一列 & `qmltyperegistrar` 子目录头文件报错

### 现象
1. 1280 宽窗口下理论应显示 4 列视频卡片，实际只渲染了 3 列，右侧空出一整列；
2. 把 `QML_SINGLETON` C++ 类 `ThemeManager` 放入 `core/` 子目录后，编译自动生成的 `apprtplayer_qmltyperegistrations.cpp` 报错 `'ThemeManager' was not declared in this scope`。

### 根本原因
1. **少一列**：原先写成 `cellWidth = (width + gap) / columns`，导致 `columns * cellWidth` 比 `GridView.width` 多出 `gap`（16px）；Qt `GridView` 内部按 `Math.floor(width / cellWidth)` 排版，直接丢弃了第 4 列。
2. **头文件找不到**：`qmltyperegistrar` 生成注册代码时默认按文件名 `#include <ThemeManager.h>` 查找，未包含 `core/` 前缀。

### 解决方案
1. 给 `GridView` 设置 `anchors.rightMargin: -gap` 抵消最后一列右边距，同时使用 `cellWidth: Math.floor(width / columns)` 确保 `columns * cellWidth <= width`；
2. 在 `CMakeLists.txt` 的 `target_include_directories` 中补上 `${CMAKE_CURRENT_SOURCE_DIR}/core`。

---

## 5. Qt 6 SVG 1px 细斜线光栅化不对称（关闭按钮 `×` 歪斜发虚）

### 现象
标题栏三个窗口控制按钮（`—` `□` `×`）尺寸一致且居中对齐，`—` 和 `□` 显示笔直清晰，唯有 `×`（45° 斜线）左右不对称、右边两只脚偏长且斜边发虚、交叉点发黑；即便把图标尺寸从奇数 `15` 改为偶数 `16`（消除容器居中 `8.5px` 半像素偏移）后，仍呈“宽 10px × 高 12px”的梯形歪斜。

### 根本原因
1. **偶数像素对齐**：容器 `32×32` 放奇数 `15×15` 会产生 `8.5px` 半像素偏移（改为 `16` 后可消除坐标对齐误差，且 `16` 为 `4` 的倍数，兼容 `100%/125%/150%/200%` 缩放）；
2. **核心真因（Qt 软件光栅化细线路径）**：`x.svg` 为 `viewBox="0 0 24 24"`、`stroke-width="1.5"`，在 `DPR = 1.0` 下直接按 `16×16` 光栅化时，缩放后线宽恰好压到 **`1.5 × (16 / 24) = 1.0px`**。Qt 底层软件光栅化器（`QRasterPaintEngine`）对 `≤ 1.0px` 的斜线会走细线快速路径，产生端点水平不对称偏移（水平/垂直线不受影响）。

### 解决方案
1. 将控制按钮图标尺寸设为 `size: 16`（确保容器居中与多倍缩放均落在整数像素）；
2. 在 `Icon.qml` 中对 SVG 启用 **2× 超采样 + GPU `mipmap` 硬件降采样**：
   ```qml
   readonly property int pixelSize: Math.max(1, Math.ceil(root.size * Screen.devicePixelRatio * 2))
   sourceSize: Qt.size(pixelSize, pixelSize)
   smooth: true
   mipmap: true
   ```
   光栅化阶段线宽提升至 `2.0px`（彻底绕开 `≤ 1px` 细线光栅化路径），再由 GPU 硬件平滑降采样回目标物理尺寸，斜线 `×` 恢复 100% 四向严格对称，且直角图形边缘更锐利。
