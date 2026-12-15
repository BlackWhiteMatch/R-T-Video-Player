import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import RTPlayer

// B站风格视频卡片（16:9 圆角封面 + 底部渐变遮罩与数据条 + 两行省略标题 + 作者日期）
Item {
    id: root

    property url coverSource: ""
    property string title: "视频标题"
    property string author: "作者"
    property string publishDate: "12月1日"
    property string playCount: "256万"
    property string commentCount: "256"
    property string duration: "20:26"
    signal clicked

    implicitWidth: 246
    implicitHeight: Math.round(implicitWidth * 9 / 16) + 68

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        // 上面部分
        Item {
            id: coverBox
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(width * 9 / 16)

            Item {
                id: coverContent
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop {
                            position: 0.0
                            color: "#FF8C42"
                        }
                        GradientStop {
                            position: 1.0
                            color: "#D64550"
                        }
                    }
                }

                Image {
                    anchors.fill: parent
                    source: root.coverSource
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    scale: cardHover.hovered ? 1.04 : 1.0
                    Behavior on scale {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // 设置圆角遮罩
            Item {
                id: coverMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "white"
                }
            }

            MultiEffect {
                anchors.fill: parent
                source: coverContent
                maskEnabled: true
                maskSource: coverMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            // 底部渐变黑色方框
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 40
                bottomLeftRadius: 8
                bottomRightRadius: 8
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: "#00000000"
                    }
                    GradientStop {
                        position: 1.0
                        color: "#A6000000"
                    }
                }
            }

            // 评论 收看 时长
            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                anchors.bottomMargin: 8
                spacing: 10

                // 播放量
                Row {
                    spacing: 4
                    Icon {
                        source: "qrc:/qt/qml/RTPlayer/assets/icons/rectangle-horizontal-play.svg"
                        size: 16
                        color: "#FFFFFF"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: root.playCount
                        font.pixelSize: 12
                        color: "#FFFFFF"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // 评论数
                Row {
                    spacing: 4
                    Icon {
                        source: "qrc:/qt/qml/RTPlayer/assets/icons/square-text.svg"
                        size: 16
                        color: "#FFFFFF"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: root.commentCount
                        font.pixelSize: 12
                        color: "#FFFFFF"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: root.duration
                    font.pixelSize: 12
                    color: "#FFFFFF"
                }
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            text: root.title
            font.pixelSize: 14
            lineHeight: 20
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: cardHover.hovered ? ThemeManager.accentText : ThemeManager.textPrimary
            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: root.author + " · " + root.publishDate
            font.pixelSize: 12
            color: ThemeManager.textMuted
            elide: Text.ElideRight
        }
    }

    HoverHandler {
        id: cardHover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: cardTap
        onTapped: root.clicked()
    }
}
