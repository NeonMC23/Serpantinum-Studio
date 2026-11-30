import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: advancedView
    property var backend: null

    ScrollView {
        anchors.fill: parent
        clip: true

        ColumnLayout {
            width: advancedView.width - 20
            spacing: 10

            Label { text: "Compatibility report"; color: backend.uiText; font.pixelSize: 16; font.bold: true }

            GridLayout {
                columns: 2
                columnSpacing: 16
                rowSpacing: 4

                Label { text: "Serpantinum"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label { text: backend.shellVersion || "unknown"; color: backend.uiText; font.pixelSize: 11 }

                Label { text: "Mode"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label {
                    text: backend.capabilities.readOnly ? "READ-ONLY" : "Full editing"
                    color: backend.capabilities.readOnly ? backend.uiYellow : backend.uiGreen
                    font.pixelSize: 11
                }

                Label { text: "Palette resolver"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label { text: backend.resolverPresent ? "detected" : "absent (PR-2)"; color: backend.resolverPresent ? backend.uiGreen : backend.uiYellow; font.pixelSize: 11 }

                Label { text: "Preview states"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label { text: backend.previewPresent ? "detected" : "absent (PR-3)"; color: backend.previewPresent ? backend.uiGreen : backend.uiYellow; font.pixelSize: 11 }

                Label { text: "Guide provider"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label { text: backend.providerPresent ? "registered" : "not found"; color: backend.providerPresent ? backend.uiGreen : backend.uiYellow; font.pixelSize: 11 }

                Label { text: "Registry modules"; color: backend.uiSubtext; font.pixelSize: 11 }
                Label { text: backend.registry.length + " detected"; color: backend.uiText; font.pixelSize: 11 }
            }

            Label {
                Layout.fillWidth: true
                visible: backend.capabilities.reason !== ""
                text: backend.capabilities.reason
                color: backend.uiYellow
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Label {
                Layout.fillWidth: true
                visible: backend.settingsError !== ""
                text: backend.settingsError
                color: backend.uiRed
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Modules"; color: backend.uiText; font.pixelSize: 14; font.bold: true }

            Repeater {
                model: backend ? backend.modules() : []
                delegate: Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 6
                    color: backend.uiMantle
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        Label {
                            Layout.preferredWidth: 120
                            text: modelData.name
                            color: backend.uiText
                            font.pixelSize: 11
                        }
                        Label {
                            Layout.preferredWidth: 140
                            text: modelData.status
                            color: modelData.status === "none" || modelData.status === "unavailable" ? backend.uiRed : backend.uiSubtext
                            font.pixelSize: 10
                        }
                        Label {
                            Layout.fillWidth: true
                            text: modelData.roles.length + " colour role(s), "
                                + modelData.geometry.length + " geometry, "
                                + modelData.previewStates.length + " state(s)"
                            color: backend.uiSubtext
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Last operation"; color: backend.uiText; font.pixelSize: 14; font.bold: true }
            Label {
                Layout.fillWidth: true
                text: "state=" + backend.transactionState
                    + " outcome=" + (backend.lastOutcome || "none")
                    + " changed=" + backend.lastPlanSummary.changed + "/" + backend.lastPlanSummary.total
                color: backend.uiSubtext
                font.pixelSize: 10
            }
            Label {
                Layout.fillWidth: true
                text: backend.lastError
                visible: backend.lastError !== ""
                color: backend.uiRed
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }
    }
}
