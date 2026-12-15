import QtQuick
import QtQuick.Effects

// 顶部通栏标题栏
Rectangle {
    id: root
    signal avatarClicked
    signal searchTriggered(string keyword)
    implicitHeight: 60
    color: "red"
    radius: 8

    DragHandler {
        target: null
        onActiveChanged: if (active)
            root.Window.window.startSystemMove()
    }

    TapHandler {
        onDoubleTapped: {
            const w = root.Window.window;
            if (!w)
                return;
            w.visibility === Window.Maximized ? w.showNormal() : w.showMaximized();
        }
    }

    Row {
        id: titleLeftRow

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 14
        spacing: 12

        // 软件LOGO
        Rectangle {
            id: imgBox
            width: 32
            height: 32
            radius: 8
            color: "transparent"

            Image {
                id: icon
                source: "qrc:/qt/qml/RTPlayer/assets/images/logo.png"
                anchors.fill: parent
                visible: false
            }

            Item {
                id: maskItem
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "white"
                    antialiasing: true
                }
            }

            MultiEffect {
                anchors.fill: parent
                source: icon
                maskEnabled: true
                maskSource: maskItem
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }

        Text {
            id: title
            text: qsTr("Rough & Tumble Player")
            color: "black" // 确保文字颜色可见

            height: 32
            verticalAlignment: Text.AlignVCenter

            font.pixelSize: 15
        }
    }

    // 搜索框
    SearchBox {
        id: searchBox
        anchors.centerIn: parent
        // 窗口宽时封顶 420px，窄时自动缩放，最窄不小于 220px
        width: Math.max(220, Math.min(420, root.width * 0.34))

        onSearchTriggered: keyword => root.searchTriggered(keyword)
    }

    // 按钮复用
    component WinBtn: Rectangle {
        id: btn
        property url iconSource
        property bool isClose: false
        signal clicked

        width: 32
        height: 32
        radius: 6
        readonly property color hoverColor: isClose ? "#E81123" : ThemeManager.bgHover
        readonly property color pressColor: isClose ? "#C42B1C" : Qt.darker(ThemeManager.bgHover, 1.08)

        color: mouse.pressed ? pressColor : (mouse.containsMouse ? hoverColor : Qt.alpha(hoverColor, 0))
        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }

        Icon {
            anchors.centerIn: parent
            source: btn.iconSource
            size: 16
            color: (btn.isClose && mouse.containsMouse) ? "#FFFFFF" : ThemeManager.iconPrimary
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    // 头像与控制按钮
    Row {
        id: titleRightRow
        anchors.right: parent.right
        anchors.rightMargin: 14
        spacing: 10
        anchors.verticalCenter: parent.verticalCenter

        // 头像
        Rectangle {
            width: 32
            height: 32
            radius: 16
            anchors.verticalCenter: parent.verticalCenter
            color: avatarMouse.containsMouse ? ThemeManager.bgHover : ThemeManager.bgCard
            border.width: 1
            border.color: ThemeManager.borderSubtle

            Icon {
                anchors.centerIn: parent
                source: "qrc:/qt/qml/RTPlayer/assets/icons/user.svg"
                size: 16
                color: ThemeManager.iconPrimary
            }

            MouseArea {
                id: avatarMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.avatarClicked()
            }
        }

        // 控制按键
        Row {
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter

            WinBtn {
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/minus.svg"
                onClicked: root.Window.window.showMinimized()
            }
            WinBtn {
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/square.svg"
                onClicked: {
                    const w = root.Window.window;
                    if (!w)
                        return;
                    w.visibility === Window.Maximized ? w.showNormal() : w.showMaximized();
                }
            }
            WinBtn {
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/x.svg"
                isClose: true
                onClicked: root.Window.window.close()
            }
        }
    }
}
