import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "."
import "views"
import "components"

Item {
    id: studio
    property var rootObj: null
    property int tabIndex: -1
    property int subTabIndex: -1
    readonly property bool isCurrent: rootObj === null || rootObj.currentTab === tabIndex

    property int activeView: 0
    property int appearanceSub: 0

    readonly property bool dataReady: backend.settingsReady
    readonly property string dataError: backend.settingsError
    readonly property int moduleCount: backend.registry.length
    readonly property bool readOnly: backend.capabilities.readOnly
    readonly property var backendRef: backend

    readonly property var navModel: [
        { label: "Overview", hint: "Status and shortcuts" },
        { label: "Appearance", hint: "Bar and modules" },
        { label: "Themes", hint: "Saved looks" },
        { label: "Advanced", hint: "Compatibility" }
    ]

    StudioBackend { id: backend }

    function title() {
        if (activeView === 0) return "Appearance Studio";
        if (activeView === 1) return appearanceSub === 0 ? "Global appearance" : "Modules";
        if (activeView === 2) return "Theme library";
        return "Advanced";
    }

    function subtitle() {
        if (activeView === 0) return "Customize the bar; nothing changes until you apply.";
        if (activeView === 1) return appearanceSub === 0 ? "Shape and surface for the whole bar." : "Independent colours for each module.";
        if (activeView === 2) return "Create, import and apply portable appearances.";
        return "Compatibility, transactions and diagnostics.";
    }

    function goTo(page, sub) {
        activeView = page;
        if (page === 1 && sub !== undefined) appearanceSub = sub;
    }

    Rectangle {
        anchors.fill: parent
        color: backend.uiBase

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 2
                    Label { text: studio.title(); color: backend.uiText; font.pixelSize: 21; font.bold: true }
                    Label { text: studio.subtitle(); color: backend.uiSubtext; font.pixelSize: 10 }
                }
                Item { Layout.fillWidth: true }
                RowLayout {
                    spacing: 6
                    Rectangle {
                        radius: 4; color: backend.uiSurface; implicitHeight: 21
                        implicitWidth: Math.max(80, previewBadge.implicitWidth + 16)
                        Label {
                            id: previewBadge
                            anchors.centerIn: parent
                            text: (backend.globalDirty() || Object.keys(backend.draft).length > 0) ? "Preview changes" : "No preview changes"
                            color: (backend.globalDirty() || Object.keys(backend.draft).length > 0) ? backend.uiYellow : backend.uiSubtext
                            font.pixelSize: 8
                            wrapMode: Text.NoWrap
                        }
                    }
                    Rectangle {
                        radius: 4; color: backend.uiSurface; implicitHeight: 21
                        implicitWidth: Math.max(80, outcomeBadge.implicitWidth + 16)
                        Label {
                            id: outcomeBadge
                            anchors.centerIn: parent
                            text: backend.lastOutcome === "" ? "Not applied" : backend.lastOutcome
                            color: backend.lastOutcome === "verified" ? backend.uiGreen
                                : (backend.lastOutcome === "conflict" || backend.lastOutcome === "failed" ? backend.uiRed : backend.uiSubtext)
                            font.pixelSize: 8
                            wrapMode: Text.NoWrap
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 18
                Repeater {
                    model: studio.navModel
                    delegate: Item {
                        implicitWidth: navLabel.implicitWidth + 4
                        implicitHeight: 30
                        Label {
                            id: navLabel
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: studio.activeView === index ? backend.uiText : (navMouse.containsMouse ? backend.uiText : backend.uiSubtext)
                            font.pixelSize: 11
                            font.bold: studio.activeView === index
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 2
                            radius: 1
                            color: studio.activeView === index ? backend.uiAccent : "transparent"
                        }
                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: studio.goTo(index, 0)
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: backend.resolverPresent ? "Runtime styling available" : "Module colours need the resolver (PR-2)"
                    color: backend.resolverPresent ? backend.uiGreen : backend.uiYellow
                    font.pixelSize: 9
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 26
                radius: 4
                visible: backend.developmentCopy
                color: backend.uiSurface
                Label {
                    anchors.centerIn: parent
                    text: "Safe development copy · changes are written to " + backend.settingsPath + " · installed Serpantinum is not modified"
                    color: backend.uiSubtext
                    font.pixelSize: 8
                    elide: Text.ElideMiddle
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 26
                radius: 4
                visible: backend.standalone && !backend.developmentCopy
                color: backend.uiSurface
                Label {
                    anchors.centerIn: parent
                    text: "LIVE target · changes affect " + backend.settingsPath + " · snapshots and rollback are active"
                    color: backend.uiYellow
                    font.pixelSize: 8
                    elide: Text.ElideMiddle
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 30
                radius: 5
                visible: backend.interrupted
                color: backend.uiSurface
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    Label { Layout.fillWidth: true; text: "An interrupted transaction was found."; color: backend.uiYellow; font.pixelSize: 9 }
                    Button { text: "Restore"; font.pixelSize: 9; onClicked: backend.recoverInterrupted() }
                    Button { text: "Dismiss"; font.pixelSize: 9; onClicked: backend.clearJournal() }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 28
                radius: 5
                visible: backend.capabilities.readOnly
                color: backend.uiSurface
                Label {
                    anchors.centerIn: parent
                    text: "Read-only: " + (backend.capabilities.reason || "this shell cannot be safely modified")
                    color: backend.uiYellow
                    font.pixelSize: 9
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: backend.uiMantle
                clip: true

                OverviewView {
                    anchors.fill: parent
                    anchors.margins: 4
                    opacity: studio.activeView === 0 ? 1 : 0
                    enabled: studio.activeView === 0
                    backend: backend
                    onNavigate: function (page, sub) { studio.goTo(page, sub) }
                    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }

                Item {
                    anchors.fill: parent
                    opacity: studio.activeView === 1 ? 1 : 0
                    enabled: studio.activeView === 1
                    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10
                        Segment {
                            options: [{ value: "global", label: "Global" }, { value: "modules", label: "Modules" }]
                            current: studio.appearanceSub === 0 ? "global" : "modules"
                            accentColor: backend.uiAccent
                            surfaceColor: backend.uiSurface
                            textColor: backend.uiText
                            selectedTextColor: backend.uiBase
                            onPicked: function (value) { studio.appearanceSub = value === "global" ? 0 : 1 }
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            GlobalView { anchors.fill: parent; visible: studio.appearanceSub === 0; backend: backend }
                            BarView { anchors.fill: parent; visible: studio.appearanceSub === 1; backend: backend }
                        }
                    }
                }

                ThemeView {
                    anchors.fill: parent
                    anchors.margins: 12
                    opacity: studio.activeView === 2 ? 1 : 0
                    enabled: studio.activeView === 2
                    backend: backend
                    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }

                AdvancedView {
                    anchors.fill: parent
                    anchors.margins: 12
                    opacity: studio.activeView === 3 ? 1 : 0
                    enabled: studio.activeView === 3
                    backend: backend
                    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
