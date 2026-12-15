import QtQuick
import QtQuick.Layouts
import RTPlayer

// 左侧导航按钮（Win11 风格左侧指示条 + 图标 + 文字）
Rectangle {
    id: root
    property url iconSource
    property string text: ""
    property bool selected: false
    signal clicked

    implicitWidth: 176
    implicitHeight: 40
    radius: 8

    readonly property color activeBg: ThemeManager.accentSoft
    readonly property color hoverBg: ThemeManager.bgHover

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 12
        spacing: 10

        Rectangle {
            Layout.preferredWidth: 3
            Layout.preferredHeight: root.selected ? 16 : 4
            Layout.alignment: Qt.AlignVCenter
            radius: 1.5
            color: ThemeManager.accentColor
            opacity: root.selected ? 1.0 : 0.0
            Behavior on Layout.preferredHeight {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
        }

        Icon {
            source: root.iconSource
            size: 18
            color: root.selected ? ThemeManager.iconPrimary : ThemeManager.iconSecondary
        }

        // 文字
        Text {
            Layout.fillWidth: true
            text: root.text
            font.pixelSize: 14
            font.weight: root.selected ? Font.DemiBold : Font.Normal
            color: root.selected ? ThemeManager.textPrimary : ThemeManager.textSecondary
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
