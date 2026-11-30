import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../preview"

Item {
    id: overview
    property var backend: null
    signal navigate(int page, int subPage)

    ScrollView {
        anchors.fill: parent
        clip: true

        ColumnLayout {
            width: overview.width - 24
            x: 12
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 96
                radius: 10
                color: backend.uiSurface
                border.width: 1
                border.color: backend.uiSurfaceAlt

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4
                    Label {
                        text: backend.capabilities.readOnly ? "Appearance is read-only" : "Make the bar yours"
                        color: backend.uiText
                        font.pixelSize: 20
                        font.bold: true
                    }
                    Label {
                        Layout.fillWidth: true
                        text: backend.capabilities.readOnly
                            ? backend.capabilities.reason
                            : "Adjust the bar, style each module, and preview every change before applying it."
                        color: backend.uiSubtext
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }
                }
            }

            FullBarPreview {
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                backend: overview.backend
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: [
                        { title: "Customize bar", body: "Global shape, colours and modules", page: 1, sub: 0 },
                        { title: "Style modules", body: backend ? backend.modules().length + " modules detected" : "", page: 1, sub: 1 },
                        { title: "Theme library", body: backend ? backend.library.length + " saved themes" : "", page: 2, sub: 0 }
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 84
                        radius: 10
                        color: hover.containsMouse ? backend.uiSurfaceAlt : backend.uiSurface
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 2
                            Label { text: modelData.title; color: backend.uiText; font.pixelSize: 13; font.bold: true }
                            Label { text: modelData.body; color: backend.uiSubtext; font.pixelSize: 10 }
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: overview.navigate(modelData.page, modelData.sub)
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 72
                radius: 10
                color: backend.uiSurface
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    ColumnLayout {
                        spacing: 2
                        Label { text: "Integration"; color: backend.uiSubtext; font.pixelSize: 9; font.letterSpacing: 1 }
                        Label {
                            text: backend.providerPresent ? "Guide provider detected" : "Guide provider missing"
                            color: backend.providerPresent ? backend.uiGreen : backend.uiYellow
                            font.pixelSize: 12
                        }
                    }
                    Item { Layout.fillWidth: true }
                    ColumnLayout {
                        spacing: 2
                        Label { text: "Module styles"; color: backend.uiSubtext; font.pixelSize: 9; font.letterSpacing: 1 }
                        Label {
                            text: backend.resolverPresent ? "Available" : "Requires PR-2"
                            color: backend.resolverPresent ? backend.uiGreen : backend.uiYellow
                            font.pixelSize: 12
                        }
                    }
                    Item { Layout.fillWidth: true }
                    ColumnLayout {
                        spacing: 2
                        Label { text: "Preview states"; color: backend.uiSubtext; font.pixelSize: 9; font.letterSpacing: 1 }
                        Label {
                            text: backend.previewPresent ? "Available" : "Requires PR-3"
                            color: backend.previewPresent ? backend.uiGreen : backend.uiYellow
                            font.pixelSize: 12
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 52
                radius: 10
                color: backend.uiSurface
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    Label {
                        Layout.fillWidth: true
                        text: backend.lastOutcome === ""
                            ? "No changes applied in this session."
                            : "Last operation: " + backend.lastOutcome + " · " + backend.lastPlanSummary.changed + " path(s) changed"
                        color: backend.uiText
                        font.pixelSize: 11
                    }
                    Button {
                        text: "Revert last apply"
                        enabled: backend.snapshots.length > 0
                        onClicked: backend.revertLast()
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                text: backend.lastError
                visible: backend.lastError !== ""
                color: backend.uiRed
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 64
                radius: 10
                color: backend.uiSurface
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 2
                    Label { text: "Tip"; color: backend.uiSubtext; font.pixelSize: 9; font.letterSpacing: 1 }
                    Label {
                        Layout.fillWidth: true
                        text: "Map each module's background, text and accent independently. Hover and active states are edited in the module detail."
                        color: backend.uiText
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
