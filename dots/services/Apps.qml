pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    function launch(cmdline: string): void {
        if (cmdline.trim() === "") return;
        Quickshell.execDetached(["sh", "-c", cmdline]);
    }
    function openLauncher(): void {
        if (Config.builtinLauncher) Launcher.toggle("");
        else launch(Prefs.launcher);
    }
    function commandOf(app): string {
        if (!app || !app.command) return "";
        return app.command.filter(a => !/^%[a-zA-Z]$/.test(a)).join(" ");
    }
    function sortedApps(): var {
        return [...DesktopEntries.applications.values].sort((a, b) => a.name.localeCompare(b.name));
    }

    IpcHandler {
        target: "apps"

        function terminal(): void { root.launch(Prefs.terminal); }
        function files(): void { root.launch(Prefs.fileManager); }
        function launcher(): void { root.openLauncher(); }
    }
}
