import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "All apps"
    isSubPage: true
    scrollable: false

    AppListView {
        onChosen: app => {
            SettingsState.selApp = app;
            SettingsState.push("AppInfo");
        }
    }
}
