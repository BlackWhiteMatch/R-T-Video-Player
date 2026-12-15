import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Effects
import RTPlayer
import "components"
import "page"

ApplicationWindow {
    id: window

    property int shadowMargin: visibility === Window.Maximized ? 0 : 14
    property int winRadius: window.visibility === Window.Maximized ? 0 : 12
    property int currentTab: 0
    width: 1308
    height: 788

    visible: true
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"

    Rectangle {
        id: shadowSource
        anchors.fill: windowFrame
        radius: window.winRadius
        color: "#FFFFFF"
        visible: false
    }

    MultiEffect {
        anchors.fill: shadowSource
        source: shadowSource
        visible: window.shadowMargin > 0
        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: "#26000000"
        shadowBlur: 0.65
        shadowVerticalOffset: 4
        shadowHorizontalOffset: 0
    }

    Rectangle {
        id: windowFrame
        anchors.fill: parent
        anchors.margins: window.shadowMargin
        radius: winRadius
        color: ThemeManager.bgChrome
        clip: true

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            TitleBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 60
                topLeftRadius: window.winRadius
                topRightRadius: window.winRadius

                // color: "red"
                color: "transparent"
                onSearchTriggered: kw => {
                    window.currentTab = 0
                    homePage.searchKeyword = kw
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Rectangle {
                    Layout.preferredWidth: 200
                    Layout.fillHeight: true
                    bottomLeftRadius: window.winRadius
                    color: ThemeManager.bgChrome

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: 12
                        anchors.bottomMargin: 14
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 6

                        NavItem {
                            Layout.fillWidth: true
                            iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/house.svg"
                            text: "主页"
                            selected: window.currentTab === 0
                            onClicked: window.currentTab = 0
                        }
                        NavItem {
                            Layout.fillWidth: true
                            iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/clock.svg"
                            text: "历史观看"
                            selected: window.currentTab === 1
                            onClicked: window.currentTab = 1
                        }
                        NavItem {
                            Layout.fillWidth: true
                            iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/heart.svg"
                            text: "收藏"
                            selected: window.currentTab === 2
                            onClicked: window.currentTab = 2
                        }

                        // 弹簧占位：把下面的 Settings 顶到底部！
                        Item {
                            Layout.fillHeight: true
                        }

                        NavItem {
                            Layout.fillWidth: true
                            iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/settings.svg"
                            text: "设置"
                            selected: window.currentTab === 3
                            onClicked: window.currentTab = 3
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    topLeftRadius: 12
                    bottomRightRadius: window.winRadius
                    // color: ThemeManager.bgContent
                    color: "transparent"

                    Home {
                        id: homePage
                        anchors.fill: parent
                        visible: window.currentTab === 0
                        onVideoSelected: info => console.log("准备播放视频:", info.id, info.title)
                    }
                }
            }
        }
    }
}
