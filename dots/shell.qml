import QtQuick
import Quickshell
import qs.modules.bar
import qs.modules.frame
import qs.modules.dashboard
import qs.modules.desktop
import qs.modules.dock
import qs.modules.launcher
import qs.modules.osd
import qs.modules.polkit
import qs.modules.settings
import qs.modules.sidebar
import qs.modules.wallpaper
import qs.services

ShellRoot {
    Background {}
    ScreenFrame {}
    DesktopWidgets {}
    Bar {}
    Dock {}
    Dashboard {}
    Picker {}
    LauncherWindow {}
    Settings {}
    SidebarRight {}
    NotifPopups {}
    OsdNotch {}
    PolkitPrompt {}

    Component.onCompleted: {
        Apps.launch("");
        RofiSync.sync();
        Notifs.init();
        Night.init();
        EyeCare.init();
        SidebarState.hide();
        PolkitService.active;
    }
}
