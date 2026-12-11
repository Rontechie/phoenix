import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    isSubPage: true
    readonly property var app: SettingsState.selApp
    title: app ? app.name : "App"

    function use(target: string): void {
        const cmd = Apps.commandOf(app);
        if (cmd === "") return;
        if (target === "terminal") Prefs.terminal = cmd;
        else if (target === "fileManager") Prefs.fileManager = cmd;
        else Prefs.launcher = cmd;
    }

    Empty {
        visible: root.app === null
        icon: "apps"
        text: "No app selected"
    }

    RowBase {
        visible: root.app !== null
        first: true
        last: true
        Layout.bottomMargin: 10
        clickable: true
        selected: true
        iconSource: root.app && root.app.icon ? Quickshell.iconPath(root.app.icon, true) : ""
        icon: "apps"
        text: "Launch"
        subtext: root.app ? (root.app.comment || root.app.genericName || "") : ""
        onClicked: { if (root.app) root.app.execute(); }
    }

    SelectRow {
        visible: root.app !== null
        first: true
        icon: "star"
        text: "Use as default"
        subtext: "Set this app as your terminal, file manager or launcher"
        current: ""
        options: [
            { label: "Terminal", value: "terminal" },
            { label: "File manager", value: "fileManager" },
            { label: "Launcher", value: "launcher" }
        ]
        onPicked: v => root.use(v)
    }
    InfoRow { visible: root.app !== null; text: "App ID"; value: root.app ? root.app.id : "" }
    InfoRow { visible: root.app !== null; last: true; text: "Command"; value: Apps.commandOf(root.app); maxValueWidth: 420 }
}
