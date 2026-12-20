import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as QtDialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQControls
import org.kde.iconthemes as KIconThemes

KCM.SimpleKCM {
    id: page

    property alias cfg_accentColor: accentButton.color
    property alias cfg_baseColor: baseButton.color
    property alias cfg_buttonText: buttonText.text
    property string cfg_buttonIcon
    property alias cfg_squareLeftEdge: squareLeftEdge.checked
    property alias cfg_logoImage: logoField.text
    property alias cfg_showFrequent: showFrequent.checked
    property alias cfg_frequentCount: frequentCount.value
    property alias cfg_hoverDelay: hoverDelay.value

    Kirigami.FormLayout {
        KQControls.ColorButton {
            id: accentButton
            Kirigami.FormData.label: i18n("Accent color:")
            showAlphaChannel: false
        }
        KQControls.ColorButton {
            id: baseButton
            Kirigami.FormData.label: i18n("Background color:")
            showAlphaChannel: false
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Presets:")
            Repeater {
                model: [
                    { name: i18n("Green"), accent: "#5cb82e", base: "#151815" },
                    { name: i18n("Luna Blue"), accent: "#2a6fd6", base: "#10182a" },
                    { name: i18n("Olive"), accent: "#8ba35a", base: "#1b1d15" },
                    { name: i18n("Silver"), accent: "#8d93a6", base: "#1c1d22" },
                    { name: i18n("Red"), accent: "#c8352a", base: "#1a1212" }
                ]
                delegate: QQC2.Button {
                    required property var modelData
                    text: modelData.name
                    onClicked: {
                        accentButton.color = modelData.accent
                        baseButton.color = modelData.base
                    }
                }
            }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.TextField {
            id: buttonText
            Kirigami.FormData.label: i18n("Start button text:")
            placeholderText: i18n("Leave empty for icon only")
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Start button icon:")
            QQC2.Button {
                icon.name: page.cfg_buttonIcon
                text: i18n("Choose…")
                onClicked: iconDialog.open()
            }
            QQC2.Button {
                icon.name: "edit-undo"
                text: i18n("Reset")
                onClicked: page.cfg_buttonIcon = "start-here-kde"
            }
        }
        QQC2.CheckBox {
            id: squareLeftEdge
            Kirigami.FormData.label: i18n("Start button shape:")
            text: i18n("Square left side (classic XP, for a button at the screen edge)")
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Header logo image:")
            QQC2.TextField {
                id: logoField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 16
                placeholderText: i18n("Default: glass orb")
            }
            QQC2.Button {
                icon.name: "document-open"
                onClicked: fileDialog.open()
            }
            QQC2.Button {
                icon.name: "edit-clear"
                onClicked: logoField.text = ""
            }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: showFrequent
            Kirigami.FormData.label: i18n("Left column:")
            text: i18n("Show frequently used applications")
        }
        QQC2.SpinBox {
            id: frequentCount
            Kirigami.FormData.label: i18n("Number of frequent apps:")
            enabled: showFrequent.checked
            from: 1
            to: 15
        }
        QQC2.SpinBox {
            id: hoverDelay
            Kirigami.FormData.label: i18n("Submenu hover delay (ms):")
            from: 0
            to: 1500
            stepSize: 50
        }
    }

    KIconThemes.IconDialog {
        id: iconDialog
        onIconNameChanged: (iconName) => {
            if (iconName) page.cfg_buttonIcon = iconName
        }
    }

    QtDialogs.FileDialog {
        id: fileDialog
        title: i18n("Choose a logo image")
        nameFilters: [i18n("Images (*.png *.svg *.svgz *.jpg *.jpeg *.webp)")]
        onAccepted: logoField.text = selectedFile.toString()
    }
}
