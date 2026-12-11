pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool open: false
    property string dialog: ""
    property bool editToggles: false
    onOpenChanged: if (!open) editToggles = false

    function show(): void { DashboardState.hide(); open = true; }
    function hide(): void { open = false; dialog = ""; }
    function toggle(): void { if (open) hide(); else show(); }
    function openDialog(name: string): void { dialog = name; }
    function closeDialog(): void { dialog = ""; }

    IpcHandler {
        target: "sidebarRight"
        function toggle(): void { root.toggle(); }
        function open(): void { root.show(); }
        function close(): void { root.hide(); }
    }
}
