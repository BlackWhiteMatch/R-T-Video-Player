import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import RTPlayer

// 主页顶部标签筛选条（横向滚动标签 + 左右翻页按钮 + 多选筛选入口）
Item {
    id: root
    readonly property string allTag: "全部"

    property var tags: [allTag, "电影", "动漫", "科技", "教程", "游戏", "纪录片", "音乐", "生活", "科幻", "体育", "设计", "旅行", "美食"]
    property var selectedTags: [allTag]
    signal selectionChanged(var selectedTags)

    implicitHeight: 32

    function toggleTag(tag, multiMode) {
        if (tag === allTag) {
            root.selectedTags = [allTag];
        } else if (!multiMode) {
            root.selectedTags = [tag];
        } else {
            let next = root.selectedTags.filter(t => t !== allTag);
            const idx = next.indexOf(tag);
            if (idx >= 0) {
                next.splice(idx, 1);
            } else {
                next.push(tag);
            }
            root.selectedTags = next.length === 0 ? [allTag] : next;
        }
        root.selectionChanged(root.selectedTags);
    }

    function isSelected(tag) {
        return root.selectedTags.indexOf(tag) >= 0;
    }

    // 按钮组件
    component ToolIconBtn: Rectangle {
        id: btn
        property url iconSource
        property bool isCircle: true
        property bool active: false
        signal clicked

        width: 20
        height: 20

        radius: isCircle ? 10 : 4
        color: active ? ThemeManager.accentSoft : (btn.enabled && btnHover.hovered) ? ThemeManager.bgHover : ThemeManager.bgSurface
        border.width: 1
        border.color: active ? ThemeManager.accentBorder : ThemeManager.borderSubtle
        opacity: enabled ? 1.0 : 0.35

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }

        Icon {
            anchors.centerIn: parent
            source: btn.iconSource
            size: 14
            color: btn.active ? ThemeManager.accentText : ThemeManager.iconSecondary
        }

        HoverHandler {
            id: btnHover
            enabled: btn.enabled
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            enabled: btn.enabled
            onTapped: btn.clicked()
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 12

        Flickable {
            id: tagFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: tagRow.implicitWidth
            contentHeight: height
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.HorizontalFlick

            readonly property real maxScroll: Math.max(0, contentWidth - width)
            readonly property bool canScrollLeft: contentX > 1
            readonly property bool canScrollRight: contentX < maxScroll - 1

            function scrollBy(delta) {
                scrollAnim.stop();
                scrollAnim.to = Math.max(0, Math.min(maxScroll, contentX + delta));
                scrollAnim.start();
            }

            NumberAnimation {
                id: scrollAnim
                target: tagFlick
                property: "contentX"
                duration: 220
                easing.type: Easing.OutCubic
            }

            Row {
                id: tagRow
                height: parent.height
                spacing: 24

                Repeater {
                    model: root.tags
                    delegate: Item {
                        id: tagItem
                        required property string modelData
                        readonly property bool chosen: root.isSelected(modelData)

                        width: label.implicitWidth + 4
                        height: tagRow.height

                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: tagItem.modelData
                            font.pixelSize: 14
                            font.weight: tagItem.chosen ? Font.DemiBold : Font.Normal
                            color: tagItem.chosen ? ThemeManager.textPrimary : tagHover.hovered ? ThemeManager.textPrimary : ThemeManager.textSecondary
                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }
                            }
                        }

                        HoverHandler {
                            id: tagHover
                            cursorShape: Qt.PointingHandCursor
                        }

                        TapHandler {
                            onTapped: root.toggleTag(tagItem.modelData, false)
                        }
                    }
                }
            }
        }

        Row {
            spacing: 6
            Layout.alignment: Qt.AlignVCenter

            ToolIconBtn {
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/chevron-left.svg"
                enabled: tagFlick.canScrollLeft
                onClicked: tagFlick.scrollBy(-180)
            }
            ToolIconBtn {
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/chevron-right.svg"
                enabled: tagFlick.canScrollRight
                onClicked: tagFlick.scrollBy(180)
            }
            ToolIconBtn {
                id: filterBtn
                isCircle: false
                active: root.selectedTags.length > 1 || filterPopup.opened
                iconSource: "qrc:/qt/qml/RTPlayer/assets/icons/layout-grid.svg"
                onClicked: filterPopup.opened ? filterPopup.close() : filterPopup.open()
            }
        }
    }

    Popup {
        id: filterPopup
        x: root.width - width
        y: root.height + 8
        width: 320
        padding: 14

        background: Rectangle {
            radius: 10
            color: ThemeManager.bgSurface
            border.width: 1
            border.color: ThemeManager.borderSubtle
        }

        ColumnLayout {
            width: parent.width
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: qsTr("多选标签筛选")
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: ThemeManager.textPrimary
                }
                Item {
                    Layout.fillWidth: true
                }
                Text {
                    text: qsTr("重置")
                    font.pixelSize: 12
                    color: ThemeManager.accentText
                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        onTapped: root.toggleTag(root.allTag, false)
                    }
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: root.tags
                    delegate: Rectangle {
                        id: chip
                        required property string modelData
                        readonly property bool chosen: root.isSelected(modelData)

                        width: chipTxt.implicitWidth + 20
                        height: 28
                        radius: 6
                        color: chosen ? ThemeManager.accentSoft : chipHover.hovered ? ThemeManager.bgHover : ThemeManager.bgTagChip
                        border.width: 1
                        border.color: chosen ? ThemeManager.accentBorder : Qt.alpha(ThemeManager.accentBorder, 0)

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        Text {
                            id: chipTxt
                            anchors.centerIn: parent
                            text: chip.modelData
                            font.pixelSize: 12
                            font.weight: chip.chosen ? Font.Medium : Font.Normal
                            color: chip.chosen ? ThemeManager.accentText : ThemeManager.textSecondary
                        }

                        HoverHandler {
                            id: chipHover
                            cursorShape: Qt.PointingHandCursor
                        }

                        TapHandler {
                            onTapped: root.toggleTag(chip.modelData, true)
                        }
                    }
                }
            }
        }
    }
}
