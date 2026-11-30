import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: fieldRoot
    property string label: ""
    property string value: ""
    property bool inherited: false
    property color textColor: "#D5DED3"
    property color subtextColor: "#A1B0A0"
    property color surfaceColor: "#202D25"
    property color accentColor: "#819B9B"
    property var paletteSlots: []
    property bool valid: value === "" || /^#[0-9A-Fa-f]{6}$/.test(value)
    signal edited(string newValue)
    signal resetRequested()

    spacing: 8

    Label {
        text: fieldRoot.label
        color: fieldRoot.textColor
        font.pixelSize: 12
        Layout.preferredWidth: 110
        elide: Text.ElideRight
    }

    Rectangle {
        Layout.preferredWidth: 30
        Layout.preferredHeight: 24
        radius: 5
        color: fieldRoot.valid && fieldRoot.value !== "" ? fieldRoot.value : fieldRoot.surfaceColor
        border.width: 1
        border.color: fieldRoot.valid ? fieldRoot.subtextColor : "#C47770"
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { picker.value = Qt.color(fieldRoot.value !== "" ? fieldRoot.value : "#808080"); picker.open(); }
        }
    }

    TextField {
        id: input
        Layout.fillWidth: true
        text: fieldRoot.value
        placeholderText: fieldRoot.inherited ? "Inherited" : "#RRGGBB"
        color: fieldRoot.textColor
        selectByMouse: true
        font.family: "monospace"
        background: Rectangle {
            radius: 4
            color: fieldRoot.surfaceColor
            border.width: 1
            border.color: !fieldRoot.valid ? "#C47770" : (input.activeFocus ? fieldRoot.accentColor : "transparent")
        }
        onTextEdited: fieldRoot.edited(text)
    }

    Button {
        visible: !fieldRoot.inherited
        text: "Reset"
        font.pixelSize: 10
        onClicked: fieldRoot.resetRequested()
    }

    Label {
        visible: !fieldRoot.valid
        text: "invalid"
        color: "#C47770"
        font.pixelSize: 9
    }

    ColorPicker {
        id: picker
        textColor: fieldRoot.textColor
        subtextColor: fieldRoot.subtextColor
        surfaceColor: fieldRoot.surfaceColor
        accentColor: fieldRoot.accentColor
        paletteSlots: fieldRoot.paletteSlots
        onPicked: function (chosen) { fieldRoot.edited(chosen.toString().toUpperCase()) }
    }
}
