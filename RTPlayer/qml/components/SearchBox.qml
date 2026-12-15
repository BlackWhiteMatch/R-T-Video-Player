import QtQuick
import QtQuick.Layouts
import RTPlayer

// 顶部搜索框组件（胶囊样式 + 放大镜图标，对外暴露 text / placeholderText 与 searchTriggered 信号）
Rectangle {
    id: root

    // 整个胶囊默认显示“工”字输入光标，且不拦截内部点击和划选
    HoverHandler {
        cursorShape: Qt.IBeamCursor
    }

    // 点到左侧 16px 留白时也能聚焦输入框
    TapHandler {
        onTapped: input.forceActiveFocus()
    }

    property alias text: input.text
    property string placeholderText: qsTr("搜索视频、标签...")
    signal searchTriggered(string keyword)

    implicitWidth: 380
    implicitHeight: 36
    radius: height / 2
    color: ThemeManager.bgInput

    border.width: input.activeFocus ? 1.5 : 1
    border.color: input.activeFocus ? ThemeManager.accentColor : ThemeManager.borderSubtle

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 10
        spacing: 6

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            TextInput {
                id: input
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                font.pixelSize: 13
                color: ThemeManager.textPrimary
                selectionColor: ThemeManager.accentSoft
                selectedTextColor: ThemeManager.textPrimary
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: focus = false

                onAccepted: root.searchTriggered(text.trim())
            }

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: root.placeholderText
                font.pixelSize: 13
                color: ThemeManager.textMuted
                visible: input.text.length === 0 && input.preeditText.length === 0
            }
        }

        Item {
            Layout.preferredHeight: 22
            Layout.preferredWidth: 22
            visible: input.text.length > 0

            Icon {
                anchors.centerIn: parent
                source: "qrc:/qt/qml/RTPlayer/assets/icons/x.svg"
                size: 14
                color: clearMouse.containsMouse ? ThemeManager.textPrimary : ThemeManager.iconSecondary
            }

            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    input.clear();
                    input.forceActiveFocus();
                    root.searchTriggered("");
                }
            }
        }

        Item {
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26

            Icon {
                anchors.centerIn: parent
                source: "qrc:/qt/qml/RTPlayer/assets/icons/search.svg"
                size: 16
                color: (searchMouse.containsMouse || input.activeFocus) ? ThemeManager.accentColor : ThemeManager.iconSecondary
                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }
            }

            MouseArea {
                id: searchMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.searchTriggered(input.text.trim())
            }
        }
    }
}
