import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: fallback
    property var rootObj: null
    property int tabIndex: -1
    property int subTabIndex: -1
    readonly property bool contentReady: loader.status === Loader.Ready
    readonly property var page: loader.item
    readonly property string contentError: String(loader.errorString || "")

    Loader {
        id: loader
        anchors.fill: parent
        asynchronous: false
        source: "StudioTab.qml"
        onLoaded: {
            if (item) {
                item.rootObj = fallback.rootObj;
                item.tabIndex = fallback.tabIndex;
                item.subTabIndex = fallback.subTabIndex;
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: loader.status === Loader.Error
        color: "#101713"

        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 40, 520)
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Appearance Studio could not be loaded"
                color: "#D5DED3"
                font.pixelSize: 18
                font.bold: true
            }
            Label {
                Layout.fillWidth: true
                text: "The Studio page failed to initialise. Serpantinum itself is unaffected. Run studio-doctor for diagnostics, then retry."
                color: "#A1B0A0"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
            Button {
                text: "Retry"
                onClicked: {
                    loader.active = false;
                    loader.active = true;
                }
            }
        }
    }
}
