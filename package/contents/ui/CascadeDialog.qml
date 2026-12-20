// One column of the cascading "All Programs" menu, shown in its own small
// window next to the item that opened it (like Plasma's Application Menu).
// It has no Plasma background, so there is no blur or theme frame around it.
import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC2
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

// Kicker.SubMenu is the window type Plasma's own Application Menu uses for its
// submenus; it knows how to position itself next to visualParent on Wayland.
Kicker.SubMenu {
    id: dialog

    property int level: 0
    property var sourceModel: null

    visible: false
    location: PlasmaCore.Types.Floating
    offset: 0
    backgroundHints: PlasmaCore.Dialog.NoBackground

    // Focus moved somewhere outside the menu and its submenus: close everything.
    onWindowDeactivated: xpmenu.expanded = false

    mainItem: Item {
        id: content
        readonly property int shadow: 4
        readonly property real maxHeight: (dialog.screen ? dialog.screen.height : 900) * 0.85

        Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
        Kirigami.Theme.inherit: false

        width: Math.round(xpmenu.gu * 13) + shadow
        height: Math.min(list.contentHeight + 6, maxHeight) + shadow

        // Drop shadow
        Rectangle {
            x: content.shadow
            y: content.shadow
            width: frame.width
            height: frame.height
            radius: 4
            color: "black"
            opacity: 0.45
        }

        Rectangle {
            id: frame
            width: parent.width - content.shadow
            height: parent.height - content.shadow
            color: xpmenu.base
            radius: 4
            border.width: 1
            border.color: xpmenu.accent

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 3
                clip: true
                model: dialog.sourceModel
                boundsBehavior: Flickable.StopAtBounds
                // Only show a scrollbar when the list really doesn't fit.
                QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                    id: vbar
                    policy: list.contentHeight > list.height + 2
                            ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff
                }

                delegate: MenuItem {
                    id: entry
                    required property int index
                    required property var model

                    // leave room for the scrollbar so it never covers the ▸ arrows
                    width: ListView.view.width - (vbar.policy === QQC2.ScrollBar.AlwaysOn ? vbar.width : 0)
                    separator: model.isSeparator === true
                    iconSource: model.decoration ?? ""
                    label: model.display ?? ""
                    arrow: model.hasChildren === true
                    highlighted: xpmenu.cascade.length > dialog.level + 1
                                 && xpmenu.cascadeRows[dialog.level] === index

                    contextActions: (model.hasChildren !== true && model.favoriteId)
                        ? [{ text: i18n("Pin to Start Menu"), icon: "pin",
                             action: () => xpmenu.pin(entry.model.favoriteId) }]
                        : []

                    function openOrLaunch(launchIfLeaf) {
                        if (model.hasChildren === true) {
                            xpmenu.openCascade(dialog.level + 1,
                                               dialog.sourceModel.modelForRow(index), index, entry)
                        } else if (launchIfLeaf) {
                            xpmenu.launch(dialog.sourceModel, index)
                        } else {
                            xpmenu.trimCascade(dialog.level)
                        }
                    }

                    onHoverOpen: openOrLaunch(false)
                    onTriggered: openOrLaunch(true)
                }
            }
        }
    }
}
