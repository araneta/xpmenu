// A glossy glass orb with an optional icon in the middle.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: orb
    property color color: xpmenu.accent
    property string iconName: ""

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        border.width: Math.max(1, width / 22)
        border.color: Qt.darker(orb.color, 2.6)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.lighter(orb.color, 1.7) }
            GradientStop { position: 0.5; color: orb.color }
            GradientStop { position: 1.0; color: Qt.darker(orb.color, 2.2) }
        }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: parent.width * 0.62
        height: width
        source: orb.iconName
        visible: orb.iconName.length > 0
    }

    // Specular highlight
    Rectangle {
        x: parent.width * 0.18
        y: parent.height * 0.06
        width: parent.width * 0.64
        height: parent.height * 0.4
        radius: height / 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.75) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
        }
    }
}
