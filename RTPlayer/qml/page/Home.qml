import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import RTPlayer
import "../components"

Item {
    id: root

    readonly property string allTag: "全部"
    property string searchKeyword: ""
    property var activeTags: [allTag]
    signal videoSelected(var videoInfo)

    // 前期本地 Mock 数据（后续无缝替换为 C++ QAbstractListModel / QSortFilterProxyModel）
    readonly property var allVideos: [
        { id: 1,  title: "蜡笔小新：夕阳下的小白与春日部日常 4K 修复版", author: "春日部影像馆", date: "12月1日",  plays: "256万", comments: "368",   duration: "20:26", tags: ["动漫", "生活"] },
        { id: 2,  title: "Qt 6 + QML 现代桌面客户端脚手架架构从零实战", author: "C++工坊",      date: "12月3日",  plays: "8.4万", comments: "192",   duration: "34:15", tags: ["科技", "教程"] },
        { id: 3,  title: "星际穿越：黑洞卡冈图雅视觉特效与物理原理深度解析", author: "光影研究所",   date: "12月5日",  plays: "142万", comments: "890",   duration: "18:40", tags: ["电影", "科幻", "科技"] },
        { id: 4,  title: "黄昏与铁道：治愈系动画经典空镜美学混剪",       author: "二次元美学",   date: "12月6日",  plays: "52万",  comments: "215",   duration: "11:08", tags: ["动漫", "音乐"] },
        { id: 5,  title: "从零构建微服务在线点播系统：流媒体分发与网关设计", author: "后端架构师",   date: "12月7日",  plays: "19万",  comments: "410",   duration: "42:10", tags: ["科技", "教程"] },
        { id: 6,  title: "冰岛极光与冰川徒步：8K HDR 延时自然纪录片",     author: "星球漫游",     date: "12月8日",  plays: "96万",  comments: "530",   duration: "26:50", tags: ["纪录片", "旅行"] },
        { id: 7,  title: "黑神话：悟空 战斗机制与虚幻 5 渲染管线实测",     author: "极客游研社",   date: "12月9日",  plays: "310万", comments: "1.2千", duration: "15:33", tags: ["游戏", "科技"] },
        { id: 8,  title: "深夜写代码必听：Lo-Fi 轻音乐两小时沉浸专注合集", author: "音频实验室",   date: "12月10日", plays: "74万",  comments: "320",   duration: "58:00", tags: ["音乐", "生活"] },
        { id: 9,  title: "Figma 到 Qt 6 QML：打造商业级桌面软件 UI 设计系统", author: "界面实验室",   date: "12月11日", plays: "12万",  comments: "145",   duration: "28:12", tags: ["设计", "教程"] },
        { id: 10, title: "吉卜力电影原声交响音乐会现场版 1080P 60fps",     author: "音乐时光机",   date: "12月12日", plays: "185万", comments: "672",   duration: "45:20", tags: ["动漫", "音乐"] },
        { id: 11, title: "东京雨夜漫步：银座与涩谷街头人文摄影与深夜食堂", author: "城市旅人",     date: "12月13日", plays: "41万",  comments: "184",   duration: "16:45", tags: ["旅行", "美食", "生活"] },
        { id: 12, title: "银翼杀手 2049：赛博朋克色彩与镜头语言逐帧拉片",   author: "光影研究所",   date: "12月14日", plays: "118万", comments: "506",   duration: "22:18", tags: ["电影", "科幻", "设计"] }
    ]

    // 根据选中标签（支持多选）+ 顶部搜索词实时过滤
    readonly property var filteredVideos: {
        const kw = root.searchKeyword.trim().toLowerCase()
        const isAll = !root.activeTags || root.activeTags.indexOf(root.allTag) >= 0
        return root.allVideos.filter(v => {
            const matchTag = isAll || root.activeTags.some(t => v.tags.indexOf(t) >= 0)
            const matchKw = kw.length === 0
                            || v.title.toLowerCase().indexOf(kw) >= 0
                            || v.author.toLowerCase().indexOf(kw) >= 0
                            || v.tags.some(t => t.toLowerCase().indexOf(kw) >= 0)
            return matchTag && matchKw
        })
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 16
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 8
        spacing: 18

        // 1. 顶部标签筛选栏
        TagBar {
            id: tagBar
            Layout.fillWidth: true
            onSelectionChanged: tags => root.activeTags = tags
        }

        // 2. 响应式多列视频海报网格
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: videoGrid
                anchors.fill: parent
                // 向右延伸一个 gap，抵消每列卡片右侧的 rightMargin，保证右侧和 TagBar 严丝合缝对齐
                anchors.rightMargin: -gap
                clip: true
                visible: count > 0

                readonly property int gap: 16
                readonly property int columns: Math.max(2, Math.floor(width / 256))
                cellWidth: Math.floor(width / columns)
                cellHeight: Math.round((cellWidth - gap) * 9 / 16) + 68 + 20

                model: root.filteredVideos

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                delegate: Item {
                    required property var modelData
                    width: videoGrid.cellWidth
                    height: videoGrid.cellHeight

                    VideoCard {
                        anchors.fill: parent
                        anchors.rightMargin: videoGrid.gap
                        anchors.bottomMargin: 20
                        title: modelData.title
                        author: modelData.author
                        publishDate: modelData.date
                        playCount: modelData.plays
                        commentCount: modelData.comments
                        duration: modelData.duration
                        onClicked: root.videoSelected(modelData)
                    }
                }
            }

            // 无匹配结果时的空状态提示
            Column {
                anchors.centerIn: parent
                spacing: 10
                visible: videoGrid.count === 0

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("没有找到匹配的视频")
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: ThemeManager.textSecondary
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: resetTxt.implicitWidth + 28
                    height: 32
                    radius: 16
                    color: resetHover.hovered ? ThemeManager.accentHover : ThemeManager.accentColor

                    Text {
                        id: resetTxt
                        anchors.centerIn: parent
                        text: qsTr("重置筛选")
                        font.pixelSize: 13
                        color: ThemeManager.textOnAccent
                    }

                    HoverHandler {
                        id: resetHover
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        onTapped: {
                            root.searchKeyword = ""
                            tagBar.toggleTag(root.allTag, false)
                        }
                    }
                }
            }
        }
    }
}
