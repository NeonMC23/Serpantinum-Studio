import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: picker
    property color value: "#000000"
    property color textColor: "#D5DED3"
    property color subtextColor: "#A1B0A0"
    property color surfaceColor: "#202D25"
    property color accentColor: "#819B9B"
    property var paletteSlots: []
    signal picked(color chosen)

    width: 280
    height: 330
    padding: 12
    modal: false
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property real hue: 0
    property real sat: 0
    property real val: 0
    property bool syncing: false
    readonly property color current: Qt.hsva(hue / 360, sat, val, 1)

    function syncFromColor(c) {
        syncing = true;
        hue = Math.max(0, Math.min(359.9, c.hsvHue * 360));
        sat = Math.max(0, Math.min(1, c.hsvSaturation));
        val = Math.max(0, Math.min(1, c.hsvValue));
        hexField.text = c.toString().toUpperCase();
        syncing = false;
    }

    function commit() {
        var hex = current.toString().toUpperCase();
        hexField.text = hex;
        picked(current);
    }

    onOpened: syncFromColor(value)
    onValueChanged: if (!syncing) syncFromColor(value)

    background: Rectangle {
        radius: 8
        color: picker.surfaceColor
        border.width: 1
        border.color: picker.accentColor
    }

    contentItem: ColumnLayout {
        spacing: 10

        Rectangle {
            id: sv
            Layout.fillWidth: true
            Layout.preferredHeight: 140
            radius: 6
            clip: true
            color: Qt.hsva(picker.hue / 360, 1, 1, 1)

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#FFFFFFFF" }
                    GradientStop { position: 1.0; color: "#00FFFFFF" }
                }
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#00000000" }
                    GradientStop { position: 1.0; color: "#FF000000" }
                }
            }

            Rectangle {
                width: 12; height: 12; radius: 6
                x: picker.sat * (sv.width - width)
                y: (1 - picker.val) * (sv.height - height)
                color: "transparent"
                border.width: 2
                border.color: "#FFFFFF"
            }

            MouseArea {
                anchors.fill: parent
                onPressed: function (mouse) { update(mouse.x, mouse.y) }
                onPositionChanged: function (mouse) { if (pressed) update(mouse.x, mouse.y) }
                function update(x, y) {
                    picker.sat = Math.max(0, Math.min(1, x / width));
                    picker.val = Math.max(0, Math.min(1, 1 - y / height));
                    picker.commit();
                }
            }
        }

        Rectangle {
            id: hueBar
            Layout.fillWidth: true
            Layout.preferredHeight: 14
            radius: 7
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: "#FF0000" }
                GradientStop { position: 0.17; color: "#FFFF00" }
                GradientStop { position: 0.33; color: "#00FF00" }
                GradientStop { position: 0.50; color: "#00FFFF" }
                GradientStop { position: 0.67; color: "#0000FF" }
                GradientStop { position: 0.83; color: "#FF00FF" }
                GradientStop { position: 1.00; color: "#FF0000" }
            }
            Rectangle {
                width: 4; height: hueBar.height + 4; y: -2
                x: (picker.hue / 360) * hueBar.width - 2
                color: "#FFFFFF"
                border.width: 1
                border.color: "#000000"
            }
            MouseArea {
                anchors.fill: parent
                onPressed: function (mouse) { set(mouse.x) }
                onPositionChanged: function (mouse) { if (pressed) set(mouse.x) }
                function set(x) {
                    picker.hue = Math.max(0, Math.min(359.9, (x / width) * 360));
                    picker.commit();
                }
            }
        }

        TextField {
            id: hexField
            Layout.fillWidth: true
            placeholderText: "#RRGGBB"
            color: picker.textColor
            font.family: "monospace"
            validator: RegularExpressionValidator { regularExpression: /^#[0-9A-Fa-f]{6}$/ }
            background: Rectangle { radius: 4; color: picker.surfaceColor; border.width: 1; border.color: picker.accentColor }
            onTextEdited: {
                if (/^#[0-9A-Fa-f]{6}$/.test(text)) {
                    picker.syncFromColor(Qt.color(text));
                    picker.picked(Qt.color(text));
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: picker.paletteSlots
                delegate: Rectangle {
                    width: 18; height: 18; radius: 3
                    color: modelData
                    border.width: 1
                    border.color: picker.subtextColor
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { picker.syncFromColor(Qt.color(modelData)); picker.picked(Qt.color(modelData)); }
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            text: picker.current.toString().toUpperCase()
            color: picker.subtextColor
            font.pixelSize: 9
            font.family: "monospace"
        }
    }
}
