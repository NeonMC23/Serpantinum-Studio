import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"
import "../preview"

Item {
    id: barView
    property var backend: null

    property string search: ""
    readonly property var moduleList: {
        var all = backend ? backend.modules() : [];
        if (search === "") return all;
        var q = search.toLowerCase();
        return all.filter(function (m) { return m.name.toLowerCase().indexOf(q) !== -1 || m.id.indexOf(q) !== -1; });
    }
    readonly property var current: backend ? backend.moduleInfo(backend.selectedModule) : null
    readonly property var roles: current ? current.roles : []

    function moduleDescription(id) {
        var text = {
            sysmon: "CPU, memory, temperature and disk indicators in one compact module.",
            kb: "Current keyboard layout, with optional lock indicators.",
            wifi: "Connection state and network name; colours can distinguish active from idle.",
            bt: "Adapter and device state, including connected and disabled appearances.",
            vol: "Volume level and mute state; preview the muted and active looks.",
            bat: "Battery level and charging state. Level colours stay semantic.",
            workspaces: "Workspace indicators; active and occupied states remain meaningful.",
            media: "Playback surface and controls; button fill can be styled independently.",
            timedate: "Clock and date; the pill variant supports accent styling.",
            weather: "Current conditions and forecast entry point.",
            tray: "System tray icons; accent styling applies to the icon tint.",
            vis: "Audio visualiser; background and accent are supported.",
            left: "Menu actions; background and accent styling apply to the buttons.",
            focus: "Focus mode indicator. This build exposes no per-module visual properties.",
            info: "System information tile. This build exposes no per-module visual properties."
        };
        return text[id] || "";
    }

    function roleLabel(role) {
        var labels = {
            background: "Background",
            foreground: "Text",
            accent: "Accent",
            border: "Border",
            hoverBackground: "Hover background",
            hoverForeground: "Hover text",
            activeBackground: "Active background",
            activeForeground: "Active text"
        };
        return labels[role] || role;
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        Rectangle {
            Layout.preferredWidth: 210
            Layout.fillHeight: true
            radius: 8
            color: backend ? backend.uiMantle : "#151E19"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 6

                TextField {
                    Layout.fillWidth: true
                    placeholderText: "Search modules"
                    color: backend.uiText
                    font.pixelSize: 11
                    background: Rectangle { radius: 4; color: backend.uiSurface }
                    onTextEdited: barView.search = text
                }

            ListView {
                id: moduleList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: barView.moduleList
                currentIndex: {
                    for (var i = 0; i < model.length; i++) if (model[i].id === backend.selectedModule) return i;
                    return -1;
                }
                delegate: Rectangle {
                    width: moduleList.width
                    height: 34
                    radius: 6
                    color: backend.selectedModule === modelData.id ? backend.uiSurfaceAlt : "transparent"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        Label {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: backend.uiText
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Rectangle {
                            width: 7; height: 7; radius: 4
                            color: modelData.status === "none" || modelData.status === "unavailable"
                                ? backend.uiSubtext
                                : (modelData.roles.length > 0 ? backend.uiGreen : backend.uiYellow)
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            backend.selectedModule = modelData.id;
                            backend.updatePreviewPalette(modelData.id);
                        }
                    }
                }
            }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: barView.current ? barView.current.name : "Module"
                    color: backend.uiText
                    font.pixelSize: 18
                    font.bold: true
                }
                Label {
                    text: barView.current ? backend.statusLabel(barView.current.status) : ""
                    color: backend.uiSubtext
                    font.pixelSize: 10
                }
                Item { Layout.fillWidth: true }
                Label {
                    visible: backend.moduleDirty(backend.selectedModule)
                    text: "unsaved"
                    color: backend.uiYellow
                    font.pixelSize: 10
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: 4
                visible: !!barView.current && barView.current.variants.length > 0
                Repeater {
                    model: barView.current ? barView.current.variants : []
                    delegate: Rectangle {
                        radius: 4
                        color: backend.uiSurface
                        implicitWidth: variantLabel.implicitWidth + 12
                        implicitHeight: 18
                        Label {
                            id: variantLabel
                            anchors.centerIn: parent
                            text: modelData
                            color: backend.uiSubtext
                            font.pixelSize: 9
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.setVariant(backend.selectedModule, modelData)
                        }
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                text: barView.current ? barView.moduleDescription(barView.current.id) : ""
                color: backend.uiSubtext
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Label {
                Layout.fillWidth: true
                text: barView.current && barView.current.reasons.length > 0
                    ? barView.current.reasons.join(" ")
                    : "Only properties supported by the installed Serpantinum version are shown."
                color: backend.uiSubtext
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(editor.implicitHeight + 8, 430)
                contentHeight: editor.implicitHeight
                clip: true

                ColumnLayout {
                    id: editor
                    width: Math.min(parent.width, 460)
                    spacing: 8

                    Repeater {
                        model: barView.roles
                        delegate: ColorField {
                            Layout.fillWidth: true
                            label: barView.roleLabel(modelData)
                            value: backend.roleValue(backend.selectedModule, modelData)
                            inherited: backend.roleInherited(backend.selectedModule, modelData)
                            paletteSlots: backend.palette ? Object.keys(backend.palette).map(function (k) { return backend.palette[k]; }) : []
                            textColor: backend.uiText
                            subtextColor: backend.uiSubtext
                            surfaceColor: backend.uiSurface
                            accentColor: backend.uiAccent
                            onEdited: backend.setRole(backend.selectedModule, modelData, newValue)
                            onResetRequested: backend.resetRole(backend.selectedModule, modelData)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: !!barView.current && barView.current.geometry.indexOf("radius") !== -1
                        Label {
                            text: "Corner radius"
                            color: backend.uiText
                            font.pixelSize: 12
                            Layout.preferredWidth: 120
                        }
                        TextField {
                            Layout.preferredWidth: 90
                            text: backend.roleValue(backend.selectedModule, "radius")
                            placeholderText: "0-32"
                            color: backend.uiText
                            validator: IntValidator { bottom: 0; top: 32 }
                            background: Rectangle { radius: 4; color: backend.uiSurface }
                            onTextEdited: backend.setRole(backend.selectedModule, "radius", text)
                        }
                        Label {
                            text: "only affects faces that read the role"
                            color: backend.uiSubtext
                            font.pixelSize: 9
                        }
                        Item { Layout.fillWidth: true }
                    }

                    Label {
                        visible: barView.roles.length === 0
                        Layout.fillWidth: true
                        text: "This module exposes no supported per-module visual properties in this integration. It remains listed for completeness."
                        color: backend.uiSubtext
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Button {
                    text: "Apply to module"
                    enabled: !backend.capabilities.readOnly && backend.moduleDirty(backend.selectedModule)
                    onClicked: backend.applyModule()
                }
                Button {
                    text: "Discard"
                    enabled: backend.moduleDirty(backend.selectedModule)
                    onClicked: backend.discardModule(backend.selectedModule)
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: backend.lastOutcome
                    color: backend.lastOutcome === "verified" ? backend.uiGreen
                        : (backend.lastOutcome === "conflict" || backend.lastOutcome === "failed" ? backend.uiRed : backend.uiSubtext)
                    font.pixelSize: 10
                }
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 420
            Layout.fillHeight: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                visible: backend.previewPresent && backend.scenarios(backend.selectedModule).length > 0
                spacing: 4
                Label { text: "State"; color: backend.uiSubtext; font.pixelSize: 9 }
                Repeater {
                    model: backend.previewPresent ? backend.scenarios(backend.selectedModule) : []
                    delegate: Button {
                        text: modelData
                        font.pixelSize: 9
                        checkable: true
                        checked: backend.previewScenario === modelData
                        onClicked: backend.setScenario(backend.selectedModule, modelData)
                    }
                }
                Item { Layout.fillWidth: true }
                Button { text: "Hover"; font.pixelSize: 9; checkable: true; checked: backend.previewHovered; onClicked: backend.previewHovered = checked }
                Button { text: "Active"; font.pixelSize: 9; checkable: true; checked: backend.previewActive; onClicked: backend.previewActive = checked }
            }

            PreviewHost {
                Layout.fillWidth: true
                Layout.preferredHeight: 240
                backend: barView.backend
                moduleId: backend.selectedModule
                face: barView.current ? barView.current.face : ""
                paletteOverride: backend.previewPalette
                previewState: backend.previewState
                previewHovered: backend.previewHovered
                previewActive: backend.previewActive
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
