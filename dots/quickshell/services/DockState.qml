pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import "AppService.js" as AppService

Singleton {
    id: root

    property var desktopIcons: ({})
    property var desktopCommands: ({})
    property var desktopEntries: ({})

    readonly property var pinnedApps: Prefs.dockPinned || []
    readonly property var leftModules: Prefs.dockLeftModules || []
    readonly property var rightModules: Prefs.dockRightModules || []
    property var dockItems: []

    function normalizeAppId(appId) { return AppService.normalizeAppId(appId); }
    function resolveThemedIconName(name) { return AppService.resolveThemedIconName(name); }
    function getIcon(appId) { return AppService.getIcon(appId, desktopIcons, desktopEntries, desktopCommands); }
    function getAppName(appId) { return AppService.getAppName(appId); }
    function getCmd(appId) { return AppService.getCmd(appId, desktopEntries, desktopCommands); }

    function expandIconPath(icon) {
        let r = icon || "";
        if (r.indexOf("~") === 0) r = Quickshell.env("HOME") + r.substring(1);
        const lowered = r.toLowerCase();
        return desktopIcons[lowered] ? desktopIcons[lowered] : r;
    }

    function rebuildMeta() {
        const icons = {}, cmds = {}, ents = {};
        const list = DesktopEntries.applications.values;
        for (let i = 0; i < list.length; i++) {
            const e = list[i];
            if (!e.icon) continue;
            const full = (e.command || []).filter(a => !/^%[a-zA-Z]$/.test(a)).join(" ");
            const bin = e.command && e.command.length > 0 ? String(e.command[0]).split("/").pop() : "";
            const nameKey = String(e.name || "").toLowerCase().replace(/\s+/g, "-").replace(/[^a-z0-9._-]/g, "");
            const keys = [e.id, e.startupClass, bin, nameKey];
            for (let k = 0; k < keys.length; k++) {
                if (!keys[k]) continue;
                const key = String(keys[k]).toLowerCase();
                icons[key] = e.icon;
                if (full) cmds[key] = full;
                ents[key] = e.id;
            }
        }
        desktopIcons = icons;
        desktopCommands = cmds;
        desktopEntries = ents;
        rebuildItems();
    }

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { metaTimer.restart(); }
    }
    Timer { id: metaTimer; interval: 150; onTriggered: root.rebuildMeta() }

    function runningWindows() {
        const out = [];
        const list = ToplevelManager.toplevels.values;
        for (let i = 0; i < list.length; i++)
            out.push({ app_id: list[i].appId || "", id: list[i] });
        return out;
    }

    Connections {
        target: ToplevelManager.toplevels
        function onValuesChanged() { itemsTimer.restart(); }
    }
    Connections {
        target: Prefs
        function onDockPinnedChanged() { itemsTimer.restart(); }
    }
    Timer { id: itemsTimer; interval: 60; onTriggered: root.rebuildItems() }

    function windowsOf(normId, windows) {
        const out = [];
        for (let i = 0; i < windows.length; i++)
            if (normalizeAppId(windows[i].app_id) === normId) out.push(windows[i].id);
        return out;
    }

    function buildPinnedItem(pinned, windows) {
        const normId = normalizeAppId(pinned.appId);
        const wins = windowsOf(normId, windows);
        const rawIcon = AppService.pinnedIcon(pinned.appId, pinned.icon, desktopIcons, desktopEntries, desktopCommands);
        let cmd = pinned.cmd || "";
        const desktopCmd = getCmd(pinned.appId);
        if (desktopCmd && desktopCmd !== pinned.appId
            && (!cmd || cmd === pinned.appId || cmd === normId)) cmd = desktopCmd;
        if (!cmd) cmd = desktopCmd;
        return {
            name: getAppName(pinned.appId) || pinned.name || pinned.appId,
            icon: expandIconPath(rawIcon),
            cmd: cmd,
            appId: pinned.appId,
            isPinned: true,
            isRunning: wins.length > 0,
            windowId: wins.length > 0 ? wins[0] : -1,
            windows: wins,
            isModule: false
        };
    }

    function buildRunningItem(win, windows) {
        const raw = win.app_id || "";
        const normId = normalizeAppId(raw);
        return {
            name: getAppName(raw),
            icon: getIcon(raw),
            cmd: raw,
            appId: normId,
            isPinned: false,
            isRunning: true,
            windowId: win.id,
            windows: windowsOf(normId, windows),
            isModule: false
        };
    }

    function rebuildItems() {
        const windows = runningWindows();
        const items = [];
        const pinnedIds = {};
        const seen = {};
        const pins = pinnedApps;
        for (let i = 0; i < pins.length; i++) {
            pinnedIds[normalizeAppId(pins[i].appId)] = true;
            items.push(buildPinnedItem(pins[i], windows));
        }
        for (let j = 0; j < windows.length; j++) {
            const normId = normalizeAppId(windows[j].app_id || "");
            if (normId === "" || pinnedIds[normId] || seen[normId]) continue;
            seen[normId] = true;
            items.push(buildRunningItem(windows[j], windows));
        }
        dockItems = items;
    }

    function createPinnedEntry(appId) {
        return { name: getAppName(appId), icon: String(appId || "").toLowerCase(), cmd: getCmd(appId), appId: appId };
    }
    function setPinned(next) {
        Prefs.dockPinned = next;
        rebuildItems();
    }
    function pinApp(appId) { pinAppAt(appId, -1); }
    function pinAppAt(appId, index) {
        const cur = pinnedApps;
        for (let i = 0; i < cur.length; i++) if (cur[i].appId === appId) return;
        const next = cur.slice();
        const entry = createPinnedEntry(appId);
        if (index >= 0 && index <= next.length) next.splice(index, 0, entry);
        else next.push(entry);
        setPinned(next);
    }
    function reorderPinned(from, to) {
        const cur = pinnedApps;
        if (from < 0 || from >= cur.length) return;
        to = Math.max(0, Math.min(cur.length - 1, to));
        if (from === to) return;
        const next = cur.slice();
        next.splice(to, 0, next.splice(from, 1)[0]);
        setPinned(next);
    }
    function unpinApp(appId) {
        setPinned(pinnedApps.filter(p => p.appId !== appId));
    }

    readonly property var allModules: ["Launcher", "Media", "Tray", "Wallpaper", "Settings", "Weather", "Pin", "Trash"]
    function moduleSide(name) {
        if (leftModules.indexOf(name) >= 0) return "left";
        if (rightModules.indexOf(name) >= 0) return "right";
        return "off";
    }
    function setModule(name, side) {
        Prefs.dockLeftModules = leftModules.filter(m => m !== name).concat(side === "left" ? [name] : []);
        Prefs.dockRightModules = rightModules.filter(m => m !== name).concat(side === "right" ? [name] : []);
    }

    function shellQuote(v) {
        if (v === undefined || v === null) return "''";
        return "'" + String(v).replace(/'/g, "'\\''") + "'";
    }
    function runCommand(raw) {
        if (raw) Quickshell.execDetached(["/bin/sh", "-lc", raw]);
    }

    function launchApp(cmd) {
        if (!cmd) return;
        if (cmd.indexOf("__desktop__:") === 0) {
            const id = cmd.substring("__desktop__:".length);
            if (id.indexOf("/") !== -1 || id.indexOf(" ") !== -1) { runCommand(id); return; }
            const entry = DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id);
            if (entry) { entry.execute(); return; }
            Quickshell.execDetached(["gtk-launch", id]);
            return;
        }
        if (cmd.indexOf("__steam_game__:") === 0) {
            const game = cmd.substring("__steam_game__:".length).replace(/[^0-9]/g, "");
            if (game.length > 0) {
                const url = shellQuote("steam://rungameid/" + game);
                runCommand("if command -v steam >/dev/null 2>&1; then steam " + url + "; else flatpak run com.valvesoftware.Steam " + url + "; fi");
                return;
            }
        }
        runCommand(cmd);
    }

    function focusItem(item) {
        const wins = item.windows && item.windows.length > 0 ? item.windows : [];
        if (wins.length === 0) return;
        let target = wins[0];
        if (wins.length > 1) {
            for (let i = 0; i < wins.length; i++) {
                if (wins[i].activated) { target = wins[(i + 1) % wins.length]; break; }
            }
        }
        target.activate();
    }
    function closeItem(item) {
        const wins = item.windows || [];
        for (let i = 0; i < wins.length; i++) wins[i].close();
    }

    readonly property var moduleAliases: ({
        Launcher: "Launcher", Media: "Media", Tray: "Tray", Wallpaper: "Wallpaper", Settings: "Settings",
        Weather: "Weather", Pin: "Pin", Trash: "Trash"
    })
    function importConfigText(text) {
        let c;
        try { c = JSON.parse(text); } catch (e) { console.warn("dock import: bad JSON"); return; }
        const mods = list => (list || []).filter(m => moduleAliases[m] !== undefined).map(m => moduleAliases[m]);
        if (Array.isArray(c.pinned)) Prefs.dockPinned = c.pinned;
        if (c.leftModules) Prefs.dockLeftModules = mods(c.leftModules);
        if (c.rightModules) Prefs.dockRightModules = mods(c.rightModules);
        if (typeof c.showDock === "boolean") Prefs.showDock = c.showDock;
        if (["bottom", "top", "left", "right"].indexOf(c.dockPosition) >= 0) Prefs.dockPosition = c.dockPosition;
        if (c.dockAlignment === "left") Prefs.dockAlignment = "start";
        else if (c.dockAlignment === "right") Prefs.dockAlignment = "end";
        else if (c.dockAlignment === "center") Prefs.dockAlignment = "center";
        if (typeof c.iconSize === "number") Prefs.dockIconSize = Math.round(c.iconSize);
        if (typeof c.dockScale === "number") Prefs.dockScale = c.dockScale;
        if (typeof c.bottomMargin === "number") Prefs.dockMargin = Math.round(c.bottomMargin);
        if (typeof c.dockPadding === "number") Prefs.dockPadding = Math.round(c.dockPadding);
        if (typeof c.itemSpacing === "number") Prefs.dockSpacing = Math.round(c.itemSpacing);
        if (typeof c.showBackground === "boolean") Prefs.dockBackground = c.showBackground;
        if (typeof c.showBorder === "boolean") Prefs.dockBorder = c.showBorder;
        if (c.indicatorStyle === "line" || c.indicatorStyle === "circle") Prefs.dockIndicator = c.indicatorStyle;
        if (typeof c.autoHide === "boolean") Prefs.dockAutoHide = c.autoHide;
        if (typeof c.intelligentAutoHide === "boolean") Prefs.dockIntelligentHide = c.intelligentAutoHide;
        rebuildItems();
    }

    Process {
        id: importProc
        stdout: StdioCollector { onStreamFinished: root.importConfigText(text) }
    }

    IpcHandler {
        target: "dock"

        function toggle(): void { Prefs.showDock = !Prefs.showDock; }
        function show(): void { Prefs.showDock = true; }
        function hide(): void { Prefs.showDock = false; }
        function position(name: string): void {
            if (["bottom", "top", "left", "right"].indexOf(name) >= 0) Prefs.dockPosition = name;
        }
        function importConfig(path: string): void {
            const p = path.trim() !== "" ? path : Quickshell.env("HOME") + "/.config/quickshell/dock_config.json";
            importProc.command = ["cat", p];
            importProc.running = true;
        }
    }

    Component.onCompleted: {
        rebuildMeta();
    }
}
