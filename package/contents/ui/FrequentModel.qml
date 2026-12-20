// Most frequently used applications. Kept in its own file and loaded through a
// Loader so the rest of the menu still works if this private API changes.
import QtQuick
import org.kde.plasma.private.kicker as Kicker

Kicker.RecentUsageModel {
    shownItems: Kicker.RecentUsageModel.OnlyApps
    ordering: Kicker.RecentUsageModel.Popular
}
