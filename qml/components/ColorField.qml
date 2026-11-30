import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: fieldRoot
    property string label: ""
    property string value: ""
    property color textColor: "#D5DED3"
    property color subtextColor: "#A1B0A0"
    property color surfaceColor: "#202D25"
    property color accentColor: "#819B9B"
    property bool valid: value === "" || /^#[0-9A-Fa-f]{6}$/.test(value)
    signal edited(string newValue)

    spacing: 8

    Label {
        text: fieldRoot.label
        color: fieldRoot.textColor
        font.pixelSize: 12
        Layout.preferredWidth: 120
        elide: Text.ElideRight
    }

    Rectangle {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 22
        radius: 4
        color: fieldRoot.valid && fieldRoot.value !== "" ? fieldRoot.value : fieldRoot.surfaceColor
        border.width: 1
        border.color: fieldRoot.valid ? fieldRoot.subtextColor : "#C47770"
    }

    TextField {
        id: input
        Layout.fillWidth: true
        text: fieldRoot.value
        placeholderText: "#RRGGBB"
        color: fieldRoot.textColor
        selectByMouse: true
        font.family: "monospace"
        background: Rectangle {
            radius: 4
            color: fieldRoot.surfaceColor
            border.width: 1
            border.color: input.activeFocus ? fieldRoot.accentColor : "transparent"
        }
        onTextEdited: fieldRoot.edited(text)
    }

    Label {
        visible: !fieldRoot.valid
        text: "invalid"
        color: "#C47770"
        font.pixelSize: 10
    }
}
