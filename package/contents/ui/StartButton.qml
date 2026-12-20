// The green "start" button that lives in the panel.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

Item {
    id: button

    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.inherit: false

    readonly property bool showText: !xpmenu.vertical && Plasmoid.configuration.buttonText.length > 0
    readonly property bool active: xpmenu.expanded || mouse.pressed
    readonly property real side: xpmenu.vertical ? width : height
    readonly property real buttonWidth: showText
        ? Math.round(side * 0.95 + label.implicitWidth + side * 0.55) + 4
        : side

    Layout.minimumWidth: xpmenu.vertical ? -1 : buttonWidth
    Layout.preferredWidth: xpmenu.vertical ? -1 : buttonWidth
    Layout.maximumWidth: xpmenu.vertical ? -1 : buttonWidth
    Layout.minimumHeight: xpmenu.vertical ? width : -1
    Layout.preferredHeight: xpmenu.vertical ? width : -1
    Layout.maximumHeight: xpmenu.vertical ? width : -1

    Rectangle {
        id: pill
        anchors.fill: parent
        anchors.topMargin: 1
        anchors.bottomMargin: 1
        // keep the round ends away from the widget edge so the panel can't clip them
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        radius: Math.floor(height / 2)
        // XP style: square left side for a button that touches the screen edge.
        // Otherwise leave the per-corner radii unset (undefined resets them) so
        // Qt draws a perfect pill with round ends.
        readonly property bool squareLeft: !xpmenu.vertical && Plasmoid.configuration.squareLeftEdge
        topLeftRadius: squareLeft ? 3 : undefined
        bottomLeftRadius: squareLeft ? 3 : undefined
        border.width: 1
        border.color: Qt.darker(xpmenu.accent, 3)
        gradient: Gradient {
            GradientStop { position: 0.0; color: button.active ? xpmenu.accentDark : xpmenu.accentLight }
            GradientStop { position: 0.5; color: button.active ? Qt.darker(xpmenu.accent, 1.4) : xpmenu.accent }
            GradientStop { position: 1.0; color: button.active ? xpmenu.accent : xpmenu.accentDark }
        }

        // Gloss: an inset pill on the top half, plain radius only
        Rectangle {
            visible: !button.active
            x: pill.height * 0.12
            y: 2
            width: pill.width - pill.height * 0.24
            height: pill.height * 0.46
            radius: Math.floor(height / 2)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.5) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.08) }
            }
        }

        // Hover glow
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            topLeftRadius: pill.squareLeft ? 3 : undefined
            bottomLeftRadius: pill.squareLeft ? 3 : undefined
            color: "white"
            opacity: mouse.containsMouse && !button.active ? 0.12 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: button.side * 0.12
        anchors.rightMargin: button.showText ? button.side * 0.4 : button.side * 0.12
        spacing: button.side * 0.15

        Orb {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: button.side * 0.72
            Layout.preferredHeight: button.side * 0.72
            color: Qt.lighter(xpmenu.accent, 1.25)
            iconName: Plasmoid.configuration.buttonIcon
        }

        Text {
            id: label
            visible: button.showText
            Layout.alignment: Qt.AlignVCenter
            text: Plasmoid.configuration.buttonText
            color: "white"
            font.bold: true
            font.italic: true
            font.pixelSize: Math.max(10, button.side * 0.48)
            style: Text.Raised
            styleColor: "#90000000"
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        property bool wasExpanded: false
        onPressed: wasExpanded = xpmenu.expanded
        onClicked: xpmenu.expanded = !wasExpanded
    }
}
