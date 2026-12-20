// Glossy top highlight used on buttons, header and footer.
import QtQuick

Rectangle {
    anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: 1
    }
    height: parent.height * 0.48
    radius: parent.radius ?? 0
    topLeftRadius: parent.topLeftRadius ?? radius
    topRightRadius: parent.topRightRadius ?? radius
    bottomLeftRadius: 0
    bottomRightRadius: 0
    gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.45) }
        GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.06) }
    }
}
