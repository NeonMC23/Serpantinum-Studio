import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: globalView
    property var backend: null

    function reset(key) {
        if (key === "height") backend.setGlobal("height", 40)
        else if (key === "style") backend.setGlobal("style", "fill")
        else if (key === "pills") backend.setGlobal("pills", false)
        else if (key === "radius") backend.setGlobal("radius", 8)
        else if (key === "opacity") backend.setGlobal("opacity", 100)
        else if (key === "blur") backend.setGlobal("blur", false)
        else if (key === "blurStyle") backend.setGlobal("blurStyle", "blur")
    }

    ScrollView {
        anchors.fill: parent
        clip: true

        ColumnLayout {
            width: Math.min(globalView.width - 24, 900)
            x: Math.max(12, (globalView.width - width) / 2)
            spacing: 12

            Label { text: "Bar shape"; color: backend.uiText; font.pixelSize: 16; font.bold: true }
            Label {
                Layout.fillWidth: true
                text: "These settings affect the whole bar. Module colours are configured separately."
                color: backend.uiSubtext
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 14
                rowSpacing: 10

                Label { text: "Height"; color: backend.uiText; font.pixelSize: 11 }
                Slider {
                    Layout.fillWidth: true
                    from: 24; to: 96; stepSize: 1
                    value: backend.globalValue("height")
                    onMoved: backend.setGlobal("height", Math.round(value))
                }
                Label { text: Math.round(backend.globalValue("height")) + " px"; color: backend.uiSubtext; font.pixelSize: 10 }

                Label { text: "Corner radius"; color: backend.uiText; font.pixelSize: 11 }
                Slider {
                    Layout.fillWidth: true
                    from: 0; to: 32; stepSize: 1
                    value: backend.globalValue("radius")
                    onMoved: backend.setGlobal("radius", Math.round(value))
                }
                Label { text: Math.round(backend.globalValue("radius")); color: backend.uiSubtext; font.pixelSize: 10 }

                Label { text: "Opacity"; color: backend.uiText; font.pixelSize: 11 }
                Slider {
                    Layout.fillWidth: true
                    from: 0; to: 100; stepSize: 1
                    value: backend.globalValue("opacity")
                    onMoved: backend.setGlobal("opacity", Math.round(value))
                }
                Label { text: Math.round(backend.globalValue("opacity")) + " %"; color: backend.uiSubtext; font.pixelSize: 10 }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            Label { text: "Shape and surface"; color: backend.uiText; font.pixelSize: 16; font.bold: true }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Bar style"; color: backend.uiText; font.pixelSize: 11; Layout.preferredWidth: 110 }
                Segment {
                    options: [{ value: "fill", label: "Fill" }, { value: "solid", label: "Solid" }]
                    current: backend.globalValue("style")
                    accentColor: backend.uiAccent
                    surfaceColor: backend.uiSurface
                    textColor: backend.uiText
                    selectedTextColor: backend.uiBase
                    onPicked: function (value) { backend.setGlobal("style", value) }
                }
                Item { Layout.fillWidth: true }
                Button { text: "Reset"; onClicked: globalView.reset("style") }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Distinct pills"; color: backend.uiText; font.pixelSize: 11; Layout.preferredWidth: 110 }
                Toggle {
                    checked: backend.globalValue("pills")
                    accentColor: backend.uiAccent
                    surfaceColor: backend.uiSurfaceAlt
                    onToggled: function (value) { backend.setGlobal("pills", value) }
                }
                Item { Layout.fillWidth: true }
                Button { text: "Reset"; onClicked: globalView.reset("pills") }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Blur background"; color: backend.uiText; font.pixelSize: 11; Layout.preferredWidth: 110 }
                Toggle {
                    checked: backend.globalValue("blur")
                    accentColor: backend.uiAccent
                    surfaceColor: backend.uiSurfaceAlt
                    onToggled: function (value) { backend.setGlobal("blur", value) }
                }
                Item { Layout.fillWidth: true }
                Button { text: "Reset"; onClicked: globalView.reset("blur") }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Blur mode"; color: backend.uiText; font.pixelSize: 11; Layout.preferredWidth: 110 }
                Segment {
                    options: [{ value: "blur", label: "Blur" }, { value: "liquid", label: "Liquid" }]
                    current: backend.globalValue("blurStyle")
                    accentColor: backend.uiAccent
                    surfaceColor: backend.uiSurface
                    textColor: backend.uiText
                    selectedTextColor: backend.uiBase
                    onPicked: function (value) { backend.setGlobal("blurStyle", value) }
                }
                Item { Layout.fillWidth: true }
                Button { text: "Reset"; onClicked: globalView.reset("blurStyle") }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: backend.uiSurfaceAlt }

            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: backend.globalDirty() ? "Unsaved global changes" : "No unsaved global changes"
                    color: backend.globalDirty() ? backend.uiYellow : backend.uiSubtext
                    font.pixelSize: 10
                }
                Button { text: "Discard"; enabled: backend.globalDirty(); onClicked: backend.discardGlobal() }
                Button { text: "Apply to bar"; enabled: backend.globalDirty() && !backend.capabilities.readOnly; onClicked: backend.applyGlobal() }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 70
                radius: 8
                color: backend.uiMantle
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    Label { text: "Preview"; color: backend.uiSubtext; font.pixelSize: 9; font.letterSpacing: 1 }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: backend.globalValue("height")
                        radius: backend.globalValue("radius")
                        color: Qt.alpha(backend.uiSurface, backend.globalValue("opacity") / 100)
                        border.width: 1
                        border.color: backend.uiSurfaceAlt
                        Label {
                            anchors.centerIn: parent
                            text: "Bar surface"
                            color: backend.uiText
                            font.pixelSize: 10
                        }
                    }
                }
            }
        }
    }
}
