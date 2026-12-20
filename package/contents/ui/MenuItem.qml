// One row in any of the menu columns (also renders separators).
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: item

    property var iconSource: ""
    property string label: ""
    property string sublabel: ""
    property bool large: false        // big two-line entries (pinned apps)
    property bool bold: false
    property bool arrow: false        // shows ▸ for submenus
    property bool highlighted: false  // keeps the hover look (open submenu)
    property bool separator: false
    // [{ text, icon, action: function }]
    property var contextActions: []

    signal triggered()
    signal hoverOpen()                // emitted after hovering for hoverDelay ms

    readonly property real gu: xpmenu.gu

    implicitWidth: gu * 10
    implicitHeight: separator ? gu * 0.6 : (large ? gu * 2.5 : gu * 1.7)

    // Hover / selected background
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 3
        visible: !item.separator && (mouse.containsMouse || item.highlighted)
        border.width: 1
        border.color: Qt.darker(xpmenu.accent, 1.8)
        gradient: Gradient {
            GradientStop { position: 0.0; color: xpmenu.accentLight }
            GradientStop { position: 0.5; color: xpmenu.accent }
            GradientStop { position: 1.0; color: Qt.darker(xpmenu.accent, 1.5) }
        }
        Gloss {}
    }

    // Separator line that fades out at both ends
    Rectangle {
        visible: item.separator
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: item.gu * 0.4
        anchors.rightMargin: item.gu * 0.4
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: xpmenu.accent }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    RowLayout {
        visible: !item.separator
        anchors.fill: parent
        anchors.leftMargin: item.gu * 0.4
        anchors.rightMargin: item.gu * 0.4
        spacing: item.gu * 0.5

        Kirigami.Icon {
            source: item.iconSource
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: item.large ? Kirigami.Units.iconSizes.medium : Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Layout.preferredWidth
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Text {
                Layout.fillWidth: true
                text: item.label
                color: xpmenu.textColor
                font.bold: item.bold || item.large
                elide: Text.ElideRight
                style: Text.Raised
                styleColor: "#60000000"
            }
            Text {
                Layout.fillWidth: true
                visible: item.large && item.sublabel.length > 0 && item.sublabel !== item.label
                text: item.sublabel
                color: xpmenu.subTextColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                elide: Text.ElideRight
            }
        }

        Text {
            visible: item.arrow
            text: "▸"
            color: xpmenu.textColor
            Layout.alignment: Qt.AlignVCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: !item.separator
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => {
            if (m.button === Qt.RightButton) {
                if (item.contextActions.length > 0) {
                    menuLoader.active = true
                    menuLoader.item.popup()
                }
            } else {
                item.triggered()
            }
        }
        onContainsMouseChanged: containsMouse ? hoverTimer.restart() : hoverTimer.stop()
    }

    Timer {
        id: hoverTimer
        interval: xpmenu.hoverDelay
        onTriggered: item.hoverOpen()
    }

    // Right-click menu, created only when needed.
    Loader {
        id: menuLoader
        active: false
        sourceComponent: QQC2.Menu {
            id: ctxMenu
            Instantiator {
                model: item.contextActions
                delegate: QQC2.MenuItem {
                    required property var modelData
                    text: modelData.text
                    icon.name: modelData.icon || ""
                    onTriggered: modelData.action()
                }
                onObjectAdded: (index, object) => ctxMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => ctxMenu.removeItem(object)
            }
        }
    }
}
