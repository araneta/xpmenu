// XP-style footer button: a small coloured square icon tile plus a label.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: fb
    property string iconName
    property string text
    property color tileColor: "#3b7bd4"
    signal clicked()

    implicitWidth: row.implicitWidth + xpmenu.gu * 0.6
    implicitHeight: xpmenu.gu * 2

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: "white"
        opacity: mouse.pressed ? 0.28 : 0.16
        visible: mouse.containsMouse
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: xpmenu.gu * 0.35

        // Coloured icon tile
        Rectangle {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium + 6
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium + 6
            radius: 4
            border.width: 1
            border.color: Qt.darker(fb.tileColor, 2)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.lighter(fb.tileColor, 1.5) }
                GradientStop { position: 1.0; color: Qt.darker(fb.tileColor, 1.3) }
            }
            Gloss {}

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.small
                height: width
                source: fb.iconName
            }
        }

        Text {
            text: fb.text
            color: "white"
            style: Text.Raised
            styleColor: "#70000000"
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: fb.clicked()
    }
}
