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
    isSubPage: true
    scrollable: false
    title: SettingsState.pickTarget === "terminal" ? "Terminal"
        : SettingsState.pickTarget === "fileManager" ? "File manager" : "Launcher"

    function current(): string {
        const t = SettingsState.pickTarget;
        return t === "terminal" ? Prefs.terminal : t === "fileManager" ? Prefs.fileManager : Prefs.launcher;
    }
    function save(cmd: string): void {
        const t = SettingsState.pickTarget;
        if (cmd.trim() === "") return;
        if (t === "terminal") Prefs.terminal = cmd.trim();
        else if (t === "fileManager") Prefs.fileManager = cmd.trim();
        else Prefs.launcher = cmd.trim();
    }

    TextFieldRow {
        first: true
        last: true
        Layout.bottomMargin: 10
        icon: "terminal"
        text: "Command"
        subtext: "Type one, or pick an app below"
        value: root.current()
        onAccepted: v => root.save(v)
    }

    AppListView {
        subtextMode: "command"
        onChosen: app => {
            root.save(Apps.commandOf(app));
            SettingsState.pop();
        }
    }
}
