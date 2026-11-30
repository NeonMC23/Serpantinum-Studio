import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: themeView
    property var backend: null
    property alias importPathText: importPathField.text
    property alias exportPathText: exportPathField.text
    property bool includePalette: false

    property string renameTarget: ""

    Dialog {
        id: deleteDialog
        title: "Delete theme"
        modal: true
        standardButtons: Dialog.Yes | Dialog.Cancel
        property string targetPath: ""
        anchors.centerIn: parent
        Label {
            text: "Delete this theme file permanently?"
            color: backend.uiText
        }
        onAccepted: backend.libraryDelete(targetPath)
    }

    readonly property bool matugenActive: !!(backend && backend.settings.theme
        && (backend.settings.theme.matugen === true || backend.settings.theme.activePreset === "Matugen"))

    ScrollView {
        anchors.fill: parent
        clip: true

        ColumnLayout {
            width: themeView.width - 20
            spacing: 12

            Label {
                text: "Current appearance"
                color: backend.uiText
                font.pixelSize: 16
                font.bold: true
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 74
                radius: 8
                color: backend.uiMantle
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2
                    Label {
                        text: "Bar height " + (backend.settings.bar ? backend.settings.bar.height : "?")
                            + " · radius " + (backend.settings.theme ? backend.settings.theme.borderRadius : "?")
                            + " · opacity " + (backend.settings.theme ? backend.settings.theme.elementOpacity : "?")
                        color: backend.uiText
                        font.pixelSize: 12
                    }
                    Label {
                        text: "Managed modules: "
                            + Object.keys((backend.settings.bar && backend.settings.bar.moduleStyles) || {}).length
                            + " · snapshots: " + backend.snapshots.length
                        color: backend.uiSubtext
                        font.pixelSize: 10
                    }
                    Label {
                        visible: themeView.matugenActive
                        text: "Matugen is active. Studio never disables it. Palette data can only be applied with an explicit choice."
                        color: backend.uiYellow
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Button { text: "Revert last apply"; enabled: backend.snapshots.length > 0; onClicked: backend.revertLast() }
                Button { text: "Reset to defaults"; onClicked: backend.resetDefaults() }
                Item { Layout.fillWidth: true }
                Label {
                    text: backend.lastOutcome
                    color: backend.lastOutcome === "verified" ? backend.uiGreen
                        : (backend.lastOutcome === "conflict" || backend.lastOutcome === "failed" ? backend.uiRed : backend.uiSubtext)
                    font.pixelSize: 10
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Import theme"; color: backend.uiText; font.pixelSize: 14; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                TextField {
                    id: importPathField
                    Layout.fillWidth: true
                    placeholderText: "/path/to/theme.sstudio.json"
                    color: backend.uiText
                    background: Rectangle { radius: 4; color: backend.uiSurface }
                }
                Button { text: "Import"; onClicked: { backend.importPath = importPathField.text; backend.importTheme(); } }
            }

            Label {
                Layout.fillWidth: true
                text: backend.importStatus
                visible: backend.importStatus !== ""
                color: backend.importStatus.indexOf("Rejected") === 0 ? backend.uiRed : backend.uiSubtext
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: backend.importedTheme !== null
                spacing: 6
                Label {
                    text: backend.importedTheme ? backend.importedTheme.metadata.name : ""
                    color: backend.uiText
                    font.pixelSize: 12
                    font.bold: true
                }
                Label {
                    text: backend.importedTheme && backend.importedTheme.metadata.description
                        ? backend.importedTheme.metadata.description : ""
                    visible: text !== ""
                    color: backend.uiSubtext
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }
                RowLayout {
                    CheckBox {
                        id: paletteCheck
                        text: "Also apply palette"
                        enabled: backend.importedTheme && backend.importedTheme.palette !== undefined
                        onClicked: themeView.includePalette = checked
                    }
                    Button {
                        text: "Apply theme"
                        enabled: !backend.capabilities.readOnly
                        onClicked: backend.applyImported(paletteCheck.checked)
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Export current appearance"; color: backend.uiText; font.pixelSize: 14; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                TextField {
                    id: exportPathField
                    Layout.fillWidth: true
                    placeholderText: "/path/to/export.sstudio.json"
                    color: backend.uiText
                    background: Rectangle { radius: 4; color: backend.uiSurface }
                }
                CheckBox {
                    id: exportPaletteCheck
                    text: "Include palette"
                }
                Button {
                    text: "Export"
                    onClicked: backend.exportTheme(exportPathField.text, exportPaletteCheck.checked)
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Theme library"; color: backend.uiText; font.pixelSize: 14; font.bold: true }

            RowLayout {
                Layout.fillWidth: true
                TextField {
                    id: saveNameField
                    Layout.fillWidth: true
                    placeholderText: "New theme name"
                    color: backend.uiText
                    background: Rectangle { radius: 4; color: backend.uiSurface }
                }
                Button {
                    text: "Save current"
                    enabled: saveNameField.text !== ""
                    onClicked: backend.saveTheme(saveNameField.text, exportPaletteCheck.checked)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: backend.uiSurfaceAlt
                visible: backend.library.length > 0
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: backend.library
                    delegate: RowLayout {
                        Layout.fillWidth: true
                        Label {
                            Layout.fillWidth: true
                            text: modelData.split("/").pop().replace(/\.sstudio\.json$/, "")
                            color: backend.uiText
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                        Button {
                            text: "Open"
                            onClicked: backend.libraryOpen(modelData)
                        }
                        Button {
                            text: "Duplicate"
                            onClicked: backend.libraryDuplicate(modelData)
                        }
                        Button {
                            text: "Rename"
                            onClicked: {
                                renameTarget = modelData;
                                renameField.text = modelData.split("/").pop().replace(/\.sstudio\.json$/, "");
                                renameRow.visible = true;
                            }
                        }
                        Button {
                            text: "Delete"
                            onClicked: {
                                deleteDialog.targetPath = modelData;
                                deleteDialog.open();
                            }
                        }
                    }
                }
            }

            RowLayout {
                id: renameRow
                Layout.fillWidth: true
                visible: false
                TextField {
                    id: renameField
                    Layout.fillWidth: true
                    color: backend.uiText
                    background: Rectangle { radius: 4; color: backend.uiSurface }
                }
                Button {
                    text: "Apply rename"
                    onClicked: {
                        backend.libraryRename(renameTarget, renameField.text);
                        renameRow.visible = false;
                    }
                }
                Button {
                    text: "Cancel"
                    onClicked: renameRow.visible = false
                }
            }

            Label {
                Layout.fillWidth: true
                visible: backend.libraryError !== ""
                text: backend.libraryError
                color: backend.uiRed
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Label {
                Layout.fillWidth: true
                visible: backend.library.length === 0
                text: "No saved themes yet. Use Save current to create one."
                color: backend.uiSubtext
                font.pixelSize: 10
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Snapshots"; color: backend.uiText; font.pixelSize: 14; font.bold: true }
            Label {
                text: backend.snapshots.length === 0 ? "No snapshots yet." : backend.snapshots.length + " snapshot(s), newest first. Ten are retained."
                color: backend.uiSubtext
                font.pixelSize: 10
            }
        }
    }
}
