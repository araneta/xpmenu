// The popup: header with user, two columns (apps | places), footer with
// power buttons. The All Programs submenus are separate windows (CascadeDialog).
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

Item {
    id: popup

    readonly property real gu: xpmenu.gu
    readonly property int leftW: Math.round(gu * 14)
    readonly property int rightW: Math.round(gu * 11)
    readonly property int mainW: leftW + rightW
    readonly property int headerH: Math.round(gu * 3.6)
    readonly property int bodyH: Math.round(gu * 22)
    readonly property int footerH: Math.round(gu * 2.6)
    readonly property int totalW: mainW

    Layout.minimumWidth: totalW
    Layout.preferredWidth: totalW
    Layout.maximumWidth: totalW
    Layout.minimumHeight: headerH + bodyH + footerH
    Layout.preferredHeight: headerH + bodyH + footerH
    Layout.maximumHeight: headerH + bodyH + footerH

    // Dark-background colour set: makes monochrome (symbolic) icons render light.
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.inherit: false

    // Which confirmation box is open: "logout", "reboot", "shutdown" or "".
    property string confirmAction: ""
    function confirm(action) {
        xpmenu.closeCascade()
        confirmAction = action
    }
    Connections {
        target: xpmenu
        function onExpandedChanged() { popup.confirmAction = "" }
    }

    focus: true
    Keys.onEscapePressed: {
        if (popup.confirmAction !== "") popup.confirmAction = ""
        else if (xpmenu.cascade.length > 0) xpmenu.closeCascade()
        else xpmenu.expanded = false
    }

    KCoreAddons.KUser { id: kuser }

    // Right column. Edit freely: { label, icon, cmd, bold } or { sep: true }.
    readonly property string krunner: "dbus-send --session --type=method_call --dest=org.kde.krunner /App org.kde.krunner.App.display"
    readonly property var places: [
        { label: i18n("My Documents"), icon: "folder-documents", bold: true, cmd: 'xdg-open "$(xdg-user-dir DOCUMENTS)"' },
        { label: i18n("My Recent Documents"), icon: "document-open-recent", bold: true, cmd: "dolphin recentlyused:/files/" },
        { label: i18n("My Pictures"), icon: "folder-pictures", bold: true, cmd: 'xdg-open "$(xdg-user-dir PICTURES)"' },
        { label: i18n("My Music"), icon: "folder-music", bold: true, cmd: 'xdg-open "$(xdg-user-dir MUSIC)"' },
        { label: i18n("My Computer"), icon: "computer", bold: true, cmd: "dolphin --new-window /" },
        { sep: true },
        { label: i18n("Control Panel"), icon: "preferences-system", cmd: "systemsettings" },
        { label: i18n("Default Applications"), icon: "preferences-desktop-default-applications", cmd: "systemsettings kcm_componentchooser" },
        { label: i18n("Printers and Faxes"), icon: "printer", cmd: "systemsettings kcm_printer_manager" },
        { sep: true },
        { label: i18n("Help and Support"), icon: "help-browser", cmd: "khelpcenter" },
        { label: i18n("Search"), icon: "system-search", cmd: popup.krunner },
        { label: i18n("Run…"), icon: "system-run", cmd: popup.krunner }
    ]

    Loader {
        id: freqLoader
        active: Plasmoid.configuration.showFrequent
        source: "FrequentModel.qml"
    }

    // ================= Main frame =================
    Rectangle {
        id: frame
        width: popup.mainW
        height: parent.height
        radius: 7
        color: xpmenu.base
        border.width: 2
        border.color: xpmenu.accent

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 0

            // ---------- Header: avatar, user name, logo ----------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: popup.headerH - 2
                Layout.minimumHeight: popup.headerH - 2
                topLeftRadius: 5
                topRightRadius: 5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: xpmenu.accentLight }
                    GradientStop { position: 0.5; color: xpmenu.accent }
                    GradientStop { position: 1.0; color: xpmenu.accentDark }
                }
                Gloss {}

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: popup.gu * 0.4
                    spacing: popup.gu * 0.6

                    Rectangle {
                        Layout.preferredWidth: parent.height
                        Layout.preferredHeight: parent.height
                        radius: 5
                        color: "white"
                        border.width: 1
                        border.color: xpmenu.accentDark

                        Image {
                            id: face
                            anchors.fill: parent
                            anchors.margins: 3
                            source: kuser.faceIconUrl
                            fillMode: Image.PreserveAspectCrop
                            visible: status === Image.Ready
                        }
                        Kirigami.Icon {
                            anchors.fill: parent
                            anchors.margins: 3
                            source: "user-identity"
                            visible: !face.visible
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: xpmenu.run("systemsettings kcm_users")
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: kuser.fullName || kuser.loginName
                        color: "white"
                        font.bold: true
                        font.pixelSize: popup.gu * 1.15
                        elide: Text.ElideRight
                        style: Text.Raised
                        styleColor: "#90000000"
                    }

                    Item {
                        Layout.preferredWidth: parent.height
                        Layout.preferredHeight: parent.height

                        Image {
                            id: logo
                            anchors.fill: parent
                            source: Plasmoid.configuration.logoImage
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            visible: status === Image.Ready
                        }
                        Orb {
                            anchors.fill: parent
                            visible: !logo.visible
                            color: xpmenu.accent
                            iconName: "start-here-kde"
                        }
                    }
                }
            }

            // ---------- Body ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true          // the body takes whatever is left
                Layout.preferredHeight: popup.bodyH
                spacing: 0

                // Left: pinned + frequent + All Programs
                Rectangle {
                    Layout.preferredWidth: popup.leftW - 2
                    Layout.fillHeight: true
                    color: Qt.rgba(1, 1, 1, 0.05)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: popup.gu * 0.3
                        spacing: 0

                        Flickable {
                            id: leftFlick
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            contentHeight: leftCol.implicitHeight
                            boundsBehavior: Flickable.StopAtBounds
                            QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                                id: leftBar
                                policy: leftFlick.contentHeight > leftFlick.height + 2
                                        ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff
                            }

                            Column {
                                id: leftCol
                                width: leftFlick.width - (leftBar.policy === QQC2.ScrollBar.AlwaysOn ? leftBar.width : 0)

                                // Pinned apps
                                Repeater {
                                    model: xpmenu.favoritesModel
                                    delegate: MenuItem {
                                        id: pinned
                                        required property int index
                                        required property var model
                                        width: leftCol.width
                                        large: true
                                        iconSource: model.decoration ?? ""
                                        label: model.display ?? ""
                                        sublabel: model.description ?? ""
                                        contextActions: [{
                                            text: i18n("Remove from This List"), icon: "list-remove",
                                            action: () => xpmenu.unpin(pinned.model.favoriteId)
                                        }]
                                        onTriggered: xpmenu.launch(xpmenu.favoritesModel, index)
                                        onHoverOpen: xpmenu.closeCascade()
                                    }
                                }

                                MenuItem {
                                    width: leftCol.width
                                    separator: true
                                    visible: freqRepeater.count > 0
                                }

                                // Frequently used apps
                                Repeater {
                                    id: freqRepeater
                                    model: freqLoader.item
                                    delegate: MenuItem {
                                        id: frequent
                                        required property int index
                                        required property var model
                                        width: leftCol.width
                                        visible: index < Plasmoid.configuration.frequentCount
                                                 && !xpmenu.isPinned(model.favoriteId)
                                        iconSource: model.decoration ?? ""
                                        label: model.display ?? ""
                                        contextActions: [{
                                            text: i18n("Pin to Start Menu"), icon: "pin",
                                            action: () => xpmenu.pin(frequent.model.favoriteId)
                                        }]
                                        onTriggered: xpmenu.launch(freqLoader.item, index)
                                        onHoverOpen: xpmenu.closeCascade()
                                    }
                                }
                            }
                        }

                        MenuItem {
                            Layout.fillWidth: true
                            separator: true
                        }

                        MenuItem {
                            id: allPrograms
                            Layout.fillWidth: true
                            label: i18n("All Programs")
                            iconSource: "applications-all"
                            bold: true
                            arrow: true
                            highlighted: xpmenu.cascade.length > 0
                            onTriggered: xpmenu.cascade.length > 0
                                         ? xpmenu.closeCascade()
                                         : xpmenu.openCascade(0, xpmenu.appsModel, -1, allPrograms)
                            onHoverOpen: xpmenu.openCascade(0, xpmenu.appsModel, -1, allPrograms)
                        }
                    }
                }

                // Divider
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    color: xpmenu.accent
                    opacity: 0.6
                }

                // Right: places & tools
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Qt.rgba(0, 0, 0, 0.3)

                    Column {
                        id: rightCol
                        anchors.fill: parent
                        anchors.margins: popup.gu * 0.3

                        Repeater {
                            model: popup.places
                            delegate: MenuItem {
                                required property var modelData
                                width: rightCol.width
                                separator: !!modelData.sep
                                iconSource: modelData.icon || ""
                                label: modelData.label || ""
                                bold: !!modelData.bold
                                onTriggered: xpmenu.run(modelData.cmd)
                                onHoverOpen: xpmenu.closeCascade()
                            }
                        }
                    }
                }
            }

            // ---------- Footer: power buttons ----------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: false         // fixed height so it can't be squeezed away
                Layout.preferredHeight: popup.footerH - 2
                Layout.minimumHeight: popup.footerH - 2
                bottomLeftRadius: 5
                bottomRightRadius: 5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: xpmenu.accent }
                    GradientStop { position: 1.0; color: xpmenu.accentDark }
                }
                Gloss {}

                RowLayout {
                    anchors.fill: parent
                    anchors.rightMargin: popup.gu * 0.5
                    spacing: popup.gu * 0.3

                    Item { Layout.fillWidth: true }

                    FooterButton {
                        iconName: "system-lock-screen"
                        text: i18n("Lock")
                        tileColor: "#3b7bd4"
                        onClicked: xpmenu.run("loginctl lock-session")
                    }
                    FooterButton {
                        iconName: "system-log-out"
                        text: i18n("Log Off")
                        tileColor: "#e08a1e"
                        onClicked: popup.confirm("logout")
                    }
                    FooterButton {
                        iconName: "system-reboot"
                        text: i18n("Restart")
                        tileColor: "#3fa52e"
                        onClicked: popup.confirm("reboot")
                    }
                    FooterButton {
                        iconName: "system-shutdown"
                        text: i18n("Shut Down")
                        tileColor: "#d03a2a"
                        onClicked: popup.confirm("shutdown")
                    }
                }
            }
        }
    }

    // XP-style confirmation for Log Off / Restart / Shut Down
    ConfirmDialog {
        anchors.fill: frame
        action: popup.confirmAction
        z: 100
        onClosed: popup.confirmAction = ""
    }
}
