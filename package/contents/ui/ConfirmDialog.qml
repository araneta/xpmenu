// XP-style confirmation box for Log Off / Restart / Shut Down, shown on top
// of the menu. Set `action` to one of the entries in `actions` to show it.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: overlay

    property string action: ""      // "logout", "reboot", "shutdown" or ""
    signal closed()

    // Plasma's session manager: saves the session first, like its own buttons.
    readonly property string call: "dbus-send --session --type=method_call --dest=org.kde.Shutdown /Shutdown org.kde.Shutdown."
    readonly property var actions: ({
        logout:   { title: i18n("Log Off"), question: i18n("Are you sure you want to log off?"),
                    button: i18n("Log Off"), icon: "system-log-out", color: "#e08a1e", cmd: overlay.call + "logout" },
        reboot:   { title: i18n("Restart"), question: i18n("Are you sure you want to restart the computer?"),
                    button: i18n("Restart"), icon: "system-reboot", color: "#3fa52e", cmd: overlay.call + "logoutAndReboot" },
        shutdown: { title: i18n("Shut Down"), question: i18n("Are you sure you want to shut down the computer?"),
                    button: i18n("Shut Down"), icon: "system-shutdown", color: "#d03a2a", cmd: overlay.call + "logoutAndShutdown" }
    })
    readonly property var current: actions[action] ?? actions.shutdown

    visible: action !== ""
    color: Qt.rgba(0, 0, 0, 0.6)
    radius: 7

    // Clicking the dimmed area cancels.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: overlay.closed()
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - xpmenu.gu * 2, xpmenu.gu * 20)
        height: column.implicitHeight + 4
        radius: 6
        color: xpmenu.base
        border.width: 2
        border.color: xpmenu.accent

        MouseArea { anchors.fill: parent }   // keep clicks inside the box

        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 2
            y: 2
            spacing: 0

            // Title bar
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: xpmenu.gu * 2.2
                topLeftRadius: 4
                topRightRadius: 4
                gradient: Gradient {
                    GradientStop { position: 0.0; color: xpmenu.accentLight }
                    GradientStop { position: 0.5; color: xpmenu.accent }
                    GradientStop { position: 1.0; color: xpmenu.accentDark }
                }
                Gloss {}

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: xpmenu.gu * 0.6
                    text: overlay.current.title
                    color: "white"
                    font.bold: true
                    style: Text.Raised
                    styleColor: "#90000000"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: xpmenu.gu * 0.8
                spacing: xpmenu.gu * 0.8

                Orb {
                    Layout.preferredWidth: xpmenu.gu * 2.6
                    Layout.preferredHeight: xpmenu.gu * 2.6
                    color: overlay.current.color
                    iconName: overlay.current.icon
                }
                Text {
                    Layout.fillWidth: true
                    text: overlay.current.question
                    color: "white"
                    wrapMode: Text.WordWrap
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                Layout.rightMargin: xpmenu.gu * 0.6
                Layout.bottomMargin: xpmenu.gu * 0.6
                spacing: xpmenu.gu * 0.4

                Repeater {
                    model: [
                        { text: overlay.current.button, confirm: true },
                        { text: i18n("Cancel"), confirm: false }
                    ]
                    delegate: Rectangle {
                        id: btn
                        required property var modelData
                        Layout.preferredWidth: Math.max(label.implicitWidth + xpmenu.gu * 1.6, xpmenu.gu * 5)
                        Layout.preferredHeight: xpmenu.gu * 1.7
                        radius: 4
                        border.width: 1
                        border.color: modelData.confirm ? Qt.darker(overlay.current.color, 1.8) : xpmenu.accent
                        color: modelData.confirm
                            ? (btnMouse.containsMouse ? Qt.lighter(overlay.current.color, 1.2) : overlay.current.color)
                            : (btnMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.2) : Qt.rgba(1, 1, 1, 0.1))

                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: btn.modelData.text
                            color: "white"
                            font.bold: btn.modelData.confirm
                        }
                        MouseArea {
                            id: btnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (btn.modelData.confirm) xpmenu.run(overlay.current.cmd)
                                overlay.closed()
                            }
                        }
                    }
                }
            }
        }
    }
}
