import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "."
import "views"

Item {
    id: studio
    property var rootObj: null
    property int tabIndex: -1

    readonly property bool isCurrent: rootObj === null || rootObj.currentTab === tabIndex
    property int activeView: 0
    readonly property bool dataReady: backend.settingsReady
    readonly property string dataError: backend.settingsError
    readonly property int moduleCount: backend.registry.length
    readonly property bool readOnly: backend.capabilities.readOnly
    readonly property var backendRef: backend

    StudioBackend { id: backend }

    Rectangle {
        anchors.fill: parent
        color: backend.uiBase

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 1
                    Label {
                        text: "Appearance Studio"
                        color: backend.uiText
                        font.pixelSize: 20
                        font.bold: true
                    }
                    Label {
                        text: "Bar appearance, previewed before it is applied."
                        color: backend.uiSubtext
                        font.pixelSize: 11
                    }
                }
                Item { Layout.fillWidth: true }
                RowLayout {
                    spacing: 6
                    Rectangle {
                        radius: 4
                        color: backend.uiSurface
                        implicitWidth: previewLabel.implicitWidth + 12
                        implicitHeight: 20
                        Label {
                            id: previewLabel
                            anchors.centerIn: parent
                            text: Object.keys(backend.draft).length > 0 ? "Preview changes" : "Nothing previewed"
                            color: Object.keys(backend.draft).length > 0 ? backend.uiYellow : backend.uiSubtext
                            font.pixelSize: 9
                        }
                    }
                    Rectangle {
                        radius: 4
                        color: backend.uiSurface
                        implicitWidth: appliedLabel.implicitWidth + 12
                        implicitHeight: 20
                        Label {
                            id: appliedLabel
                            anchors.centerIn: parent
                            text: backend.lastOutcome === "" ? "Not applied" : backend.lastOutcome
                            color: backend.lastOutcome === "verified" ? backend.uiGreen
                                : (backend.lastOutcome === "conflict" || backend.lastOutcome === "failed" ? backend.uiRed : backend.uiSubtext)
                            font.pixelSize: 9
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: ["Bar", "Theme", "Advanced"]
                    delegate: Button {
                        text: modelData
                        checkable: true
                        checked: studio.activeView === index
                        onClicked: studio.activeView = index
                    }
                }
                Item { Layout.fillWidth: true }
                Label {
                    visible: backend.capabilities.readOnly
                    text: "Read-only: " + (backend.capabilities.reason || "")
                    color: backend.uiYellow
                    font.pixelSize: 9
                    elide: Text.ElideRight
                    Layout.maximumWidth: 380
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 34
                radius: 6
                visible: backend.interrupted
                color: backend.uiSurface
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    Label {
                        Layout.fillWidth: true
                        text: "An interrupted transaction was found. Restore its snapshot or dismiss it after checking Advanced."
                        color: backend.uiYellow
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                    Button { text: "Restore"; onClicked: backend.recoverInterrupted() }
                    Button { text: "Dismiss"; onClicked: backend.clearJournal() }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 10
                color: backend.uiMantle
                clip: true

                BarView {
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: studio.activeView === 0
                    backend: backend
                }
                ThemeView {
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: studio.activeView === 1
                    backend: backend
                }
                AdvancedView {
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: studio.activeView === 2
                    backend: backend
                }
            }

            Label {
                Layout.fillWidth: true
                text: "Serpantinum Studio " + backend.studioVersion + " · developer preview · English only"
                color: backend.uiSubtext
                font.pixelSize: 9
            }
        }
    }
}
