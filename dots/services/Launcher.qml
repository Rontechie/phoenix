pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.config

Singleton {
    id: root

    property bool open: false
    property string mode: "apps"            
    property string query: ""
    property var results: []
    readonly property var modes: ["apps", "run", "windows"]

    function show(m: string): void {
        if (m) mode = m;
        query = "";
        compute();
        open = true;
    }
    function hide(): void { open = false; }
    function toggle(m: string): void {
        if (open && (!m || m === mode)) hide();
        else show(m);
    }
    function setMode(m: string): void {
        if (modes.indexOf(m) < 0) return;
        mode = m;
        compute();
    }
    function cycle(dir: int): void {
        const i = modes.indexOf(mode);
        setMode(modes[(i + dir + modes.length) % modes.length]);
    }
    onQueryChanged: compute()

    function score(item, q): int {
        const n = item.name.toLowerCase();
        if (n === q) return 1000;
        if (n.startsWith(q)) return 800;
        if (n.indexOf(" " + q) >= 0) return 650;
        if (n.indexOf(q) >= 0) return 500;
        let j = 0;
        for (let i = 0; i < n.length && j < q.length; i++)
            if (n[i] === q[j]) j++;
        if (j === q.length && q.length > 1) return 250;
        const extra = (item.sub + " " + item.extra).toLowerCase();
        if (extra.indexOf(q) >= 0) return 120;
        return 0;
    }

    function compute(): void {
        const q = query.trim().toLowerCase();
        let out = [];

        if (mode === "apps") {
            const used = store.counts || {};
            const all = [...DesktopEntries.applications.values]
                .filter(a => !a.noDisplay)
                .map(a => ({
                    kind: "app",
                    name: a.name,
                    sub: a.genericName || a.comment || "",
                    extra: (a.keywords || []).join(" "),
                    icon: a.icon,
                    id: a.id,
                    ref: a
                }));
            if (q === "") {
                out = all.sort((a, b) => (used[b.id] || 0) - (used[a.id] || 0) || a.name.localeCompare(b.name));
            } else {
                out = all.map(a => ({ a: a, s: score(a, q) + Math.min(used[a.id] || 0, 20) }))
                    .filter(x => x.s > 20)
                    .sort((x, y) => y.s - x.s || x.a.name.localeCompare(y.a.name))
                    .map(x => x.a);
            }
        } else if (mode === "windows") {
            const tl = ToplevelManager.toplevels ? [...ToplevelManager.toplevels.values] : [];
            const all = tl.map(t => {
                const de = DesktopEntries.heuristicLookup(t.appId);
                return {
                    kind: "window",
                    name: t.title || t.appId,
                    sub: t.appId,
                    extra: "",
                    icon: de ? de.icon : t.appId,
                    ref: t
                };
            });
            out = q === "" ? all : all.filter(w => score(w, q) > 20);
        } else {
            const cmd = query.trim();
            if (cmd !== "")
                out = [{
                    kind: "run",
                    name: cmd,
                    sub: "Run the command. Shift+Enter runs it in the terminal",
                    extra: "",
                    symbol: "terminal",
                    cmd: cmd
                }];
        }
        results = out;
    }

    function activate(item, inTerminal: bool): void {
        if (!item) return;
        if (item.kind === "app") {
            item.ref.execute();
            bump(item.id);
        } else if (item.kind === "window") {
            item.ref.activate();
        } else if (item.kind === "run") {
            if (inTerminal)
                Quickshell.execDetached([...Prefs.terminal.trim().split(/\s+/), "-e", "sh", "-c", item.cmd]);
            else
                Quickshell.execDetached(["sh", "-c", item.cmd]);
        }
        hide();
    }

    function bump(id: string): void {
        if (!id) return;
        const c = Object.assign({}, store.counts || {});
        c[id] = (c[id] || 0) + 1;
        store.counts = c;
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", Prefs.stateDir]
    }
    Component.onCompleted: mkdir.running = true

    FileView {
        path: Prefs.stateDir + "/launcher.json"
        printErrors: false
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) writeAdapter();
        }
        adapter: JsonAdapter {
            id: store
            property var counts: ({})
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void { root.toggle(""); }
        function open(): void { root.show(""); }
        function close(): void { root.hide(); }
        function apps(): void { root.toggle("apps"); }
        function run(): void { root.toggle("run"); }
        function windows(): void { root.toggle("windows"); }
    }
}
