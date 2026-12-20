/*
 * XP Start Menu — a Windows XP / StyleXP inspired launcher for KDE Plasma 6.
 *
 * main.qml holds the shared state: colours, the application models,
 * the cascade (All Programs) state and helpers used by the other files.
 */
import QtQuick
import QtQml
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: xpmenu

    // ---------- Palette (derived from the two configurable colours) ----------
    readonly property color accent: Plasmoid.configuration.accentColor
    readonly property color accentLight: Qt.lighter(accent, 1.5)
    readonly property color accentDark: Qt.darker(accent, 2.2)
    readonly property color base: Plasmoid.configuration.baseColor
    readonly property color textColor: "#ffffff"
    readonly property color subTextColor: Qt.rgba(1, 1, 1, 0.6)
    readonly property real gu: Kirigami.Units.gridUnit
    readonly property int hoverDelay: Plasmoid.configuration.hoverDelay

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    // ---------- Models ----------
    readonly property var appsModel: rootModel
    readonly property var favoritesModel: rootModel.favoritesModel

    // Columns of the cascading "All Programs" menu, and which row in each
    // column has its submenu open.
    property var cascade: []
    property var cascadeRows: []
    property var cascadeAnchors: []   // item each submenu opens next to
    readonly property int maxCascade: 4


    preferredRepresentation: compactRepresentation
    compactRepresentation: StartButton {}
    fullRepresentation: MenuPopup {}

    toolTipMainText: i18n("Start")
    toolTipSubText: i18n("Click here to begin")

    onExpandedChanged: (isExpanded) => {
        if (!isExpanded) closeCascade()
    }
    onCascadeChanged: syncDialogs()

    // Submenu windows for the cascading All Programs menu.
    Instantiator {
        id: dialogs
        model: xpmenu.maxCascade
        delegate: CascadeDialog {
            required property int index
            level: index
        }
    }

    function syncDialogs() {
        for (let i = 0; i < dialogs.count; i++) {
            const d = dialogs.objectAt(i)
            if (!d) continue
            if (i < cascade.length) {
                const anchor = cascadeAnchors[i]
                d.sourceModel = cascade[i]
                d.visualParent = anchor
                d.visible = true
            } else if (d.visible) {
                d.visible = false
            }
        }
    }

    // Plasma's own application model (the same one Kicker / Application Menu uses).
    Kicker.RootModel {
        id: rootModel
        autoPopulate: false
        appNameFormat: 0          // name only
        flat: false               // keep categories so we can cascade
        sorted: true
        showSeparators: false
        showAllApps: false
        showRecentApps: false
        showRecentDocs: false
        appletInterface: xpmenu

        Component.onCompleted: {
            rootModel.favoritesModel.initForClient("org.aldo.xpmenu.favorites.instance-" + Plasmoid.id)
            if (!Plasmoid.configuration.favoritesInitialized) {
                if (rootModel.favoritesModel.count < 1) {
                    rootModel.favoritesModel.portOldFavorites(Plasmoid.configuration.defaultFavorites)
                }
                Plasmoid.configuration.favoritesInitialized = true
            }
            rootModel.refresh()
        }
    }

    // Runs shell commands (places, power buttons, ...).
    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => disconnectSource(sourceName)
    }

    // ---------- Helpers ----------
    function run(command) {
        // Detach the process so the source is released immediately; the timestamp
        // keeps each source name unique so the same command can run again.
        executable.connectSource("(" + command + ") >/dev/null 2>&1 & # " + Date.now())
        expanded = false
    }

    function launch(model, row) {
        model.trigger(row, "", null)
        expanded = false
    }

    function isPinned(id) {
        return !!id && !!favoritesModel && favoritesModel.isFavorite(id)
    }
    function pin(id) {
        if (id && !isPinned(id)) favoritesModel.addFavorite(id, -1)
    }
    function unpin(id) {
        if (id) favoritesModel.removeFavorite(id)
    }

    // Open `model` as cascade column `level` next to `anchor`; `parentRow` is
    // the row in column level-1 that opened it.
    function openCascade(level, model, parentRow, anchor) {
        if (!model || level >= maxCascade) return
        if (cascade.length === level + 1 && cascade[level] === model) return
        const a = cascadeAnchors.slice(0, level)
        a.push(anchor)
        const r = cascadeRows.slice(0, level)
        if (level > 0) r[level - 1] = parentRow
        cascadeAnchors = a
        cascadeRows = r
        cascade = cascade.slice(0, level).concat([model])
    }

    // Hovering a plain entry in column `level`: close deeper columns.
    function trimCascade(level) {
        if (cascade.length > level + 1) {
            cascadeAnchors = cascadeAnchors.slice(0, level + 1)
            cascadeRows = cascadeRows.slice(0, level)
            cascade = cascade.slice(0, level + 1)
        }
    }

    function closeCascade() {
        cascadeRows = []
        cascadeAnchors = []
        if (cascade.length) cascade = []
    }
}
