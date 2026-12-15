import QtQuick
import QtQuick.Effects

// 通用 SVG 图标组件（后续可配合 QtQuick.Effects 的 MultiEffect 实现随主题染色）
Item {
    id: root

    property url source;
    property color color: "#1F2329"
    property int size: 18

    implicitWidth: size
    implicitHeight: size

    // 纯色源：无论想要纯白、浅灰还是主题蓝，100% 精准输出目标色
    Rectangle {
        id: colorRect
        anchors.fill: parent
        color: root.color
        visible: false
    }

    // SVG 原图仅作为 Alpha 形状遮罩（按屏幕真实像素比采样，避免下采样发粗发糊）
    Image {
        id: img
        anchors.fill: parent
        source: root.source
        readonly property int pixelSize: Math.max(1, Math.ceil(root.size * Screen.devicePixelRatio * 2))
        sourceSize: Qt.size(pixelSize, pixelSize)
        fillMode: Image.PreserveAspectFit
        mipmap: true
        smooth: true
        visible: false
    }

    // 用 SVG 形状裁出目标纯色（必须设置 maskThresholdMin + maskSpreadAtMin，否则默认 0.0 会硬二值裁切导致锯齿发粗！）
    MultiEffect {
        anchors.fill: parent
        source: colorRect
        maskEnabled: true
        maskSource: img
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
}
