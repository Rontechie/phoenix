pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme

Singleton {
    id: root

    readonly property var styles: ["island", "floating", "solid", "hug", "notch"]
    readonly property string style: styles.indexOf(p.style) >= 0 ? p.style : Config.barStyle

    readonly property bool hug: style === "hug"

    readonly property string clockStyle: Prefs.clockStyle === "notch" && style !== "notch" ? "default" : Prefs.clockStyle
    readonly property bool clockFaceHasDate: Prefs.showClock && clockStyle !== "default" && Prefs.clockShowDate
    readonly property bool hugFramed: hug && Prefs.screenFrame && Prefs.screenFrameSize > 0
    readonly property int hugSize: Prefs.barThickness
    readonly property color frameColor: Prefs.screenFrameColor === "black" ? "#000000"
        : Prefs.screenFrameColor === "accent" ? Theme.primaryContainer
        : Theme.surface

    function setStyle(v) {
        if (styles.indexOf(v) >= 0) p.style = v;
    }
    function cycle() {
        setStyle(styles[(styles.indexOf(style) + 1) % styles.length]);
    }

    property real barEdge: 0

    readonly property var zones: ["left", "center", "right"]
    readonly property var zoneLabels: ({ left: "Left", center: "Center", right: "Right" })
    readonly property var widgets: [
        { id: "launcher", label: "Launcher", icon: "apps" },
        { id: "workspaces", label: "Workspaces", icon: "workspaces" },
        { id: "buttons", label: "Wallpaper and settings buttons", icon: "tune" },
        { id: "window", label: "Window title", icon: "web_asset" },
        { id: "media", label: "Mini player", icon: "music_note" },
        { id: "volume", label: "Volume", icon: "volume_up" },
        { id: "network", label: "Wi-Fi and network", icon: "wifi" },
        { id: "bluetooth", label: "Bluetooth", icon: "bluetooth" },
        { id: "battery", label: "Battery", icon: "battery_full" },
        { id: "date", label: "Date", icon: "calendar_today" },
        { id: "stats", label: "System stats", icon: "monitor_heart" },
        { id: "notifs", label: "Notification count", icon: "notifications" },
        { id: "clock", label: "Clock", icon: "schedule" }
    ]
    readonly property var defaultLayout: ({
        left: [{ group: ["launcher", "workspaces", "buttons"] }],
        center: ["window", "media"],
        right: ["notifs", "stats", { group: Prefs.phoneStatus ? ["volume", "network", "bluetooth", "battery", "date"] : ["volume", "battery", "date"] }, "clock"]
    })
    readonly property bool groupPill: p.groupPill

    function setGroupPill(v) { p.groupPill = !!v; }
    readonly property var capsuleColors: [
        { value: "tonal", label: "Tonal", bg: "surfaceContainerHighest", fg: "m3onSurface", dim: "m3onSurfaceVariant" },
        { value: "primary", label: "Primary", bg: "primaryContainer", fg: "m3onPrimaryContainer" },
        { value: "secondary", label: "Secondary", bg: "secondaryContainer", fg: "m3onSecondaryContainer" },
        { value: "tertiary", label: "Tertiary", bg: "tertiaryContainer", fg: "m3onTertiaryContainer" },
        { value: "accent", label: "Accent", bg: "primary", fg: "m3onPrimary" }
    ]
    readonly property var capsuleScheme: {
        for (let i = 0; i < capsuleColors.length; i++)
            if (capsuleColors[i].value === p.capsuleColor) return capsuleColors[i];
        return capsuleColors[0];
    }
    readonly property string capsuleColor: capsuleScheme.value
    readonly property bool capsuleFull: p.capsuleFull
    readonly property bool capsuleTinted: capsuleColor !== "tonal"
    function _col(name) { return capsuleFull ? Theme.raw(name) : Theme[name]; }
    readonly property color capsuleBg: _col(capsuleScheme.bg)
    readonly property color capsuleFg: _col(capsuleScheme.fg)
    readonly property color capsuleFgDim: capsuleScheme.dim ? _col(capsuleScheme.dim) : Qt.alpha(capsuleFg, 0.78)
    readonly property color groupBg: capsuleTinted ? Qt.alpha(capsuleBg, 0.5) : _col("surfaceContainerHigh")
    function setCapsuleColor(v) { if (capsuleColors.some(z => z.value === v)) p.capsuleColor = v; }
    function setCapsuleFull(v) { p.capsuleFull = !!v; }

    readonly property bool centerMiddle: p.centerMiddle
    function setCenterMiddle(v) { p.centerMiddle = !!v; }

    readonly property var sizes: [
        { value: "", label: "Auto", short: "Auto", factor: 1 },
        { value: "s", label: "Small", short: "S", factor: 0.85 },
        { value: "m", label: "Medium", short: "M", factor: 1 },
        { value: "l", label: "Large", short: "L", factor: 1.2 },
        { value: "xl", label: "Extra large", short: "XL", factor: 1.4 }
    ]
    readonly property real widgetScale: Math.max(0.6, Math.min(1.6, p.widgetScale || 1))
    readonly property var widgetSizes: p.widgetSizes || ({})

    function isSize(v) { return typeof v === "string" && v !== "" && sizes.some(z => z.value === v); }
    function sizeInfo(v) {
        for (let i = 0; i < sizes.length; i++)
            if (sizes[i].value === v) return sizes[i];
        return sizes[0];
    }
    function nextSize(v) {
        const i = sizes.findIndex(z => z.value === v);
        return sizes[(i + 1) % sizes.length].value;
    }
    function widgetSize(id) {
        const v = widgetSizes[id];
        return isSize(v) ? v : "";
    }
    function scaleFor(id, groupSize) {
        const own = widgetSize(id);
        const v = own !== "" ? own : (isSize(groupSize) ? groupSize : "m");
        return widgetScale * sizeInfo(v).factor;
    }
    function groupScale(groupSize) {
        return widgetScale * sizeInfo(isSize(groupSize) ? groupSize : "m").factor;
    }
    function setWidgetScale(v) { p.widgetScale = Math.max(0.6, Math.min(1.6, v)); }
    function setWidgetSize(id, v) {
        if (!isWidget(id)) return;
        const o = Object.assign({}, widgetSizes);
        if (isSize(v)) o[id] = v;
        else delete o[id];
        p.widgetSizes = o;
    }
    function setGroupSize(zone, gi, v) {
        const l = _copy();
        if (!_ok(l, zone, gi) || l[zone][gi].type !== "group") return;
        l[zone][gi].size = isSize(v) ? v : "";
        _save(l);
    }

    function widgetInfo(id) {
        for (let i = 0; i < widgets.length; i++)
            if (widgets[i].id === id) return widgets[i];
        return { id: id, label: id, icon: "widgets" };
    }
    function isWidget(id) {
        return typeof id === "string" && widgets.some(w => w.id === id);
    }

    function migrate(raw) {
        if (!raw || raw.v === 2 || !Prefs.phoneStatus) return raw;
        const has = id => zones.some(z => (Array.isArray(raw[z]) ? raw[z] : []).some(e =>
            e === id || (e && Array.isArray(e.group) && e.group.indexOf(id) >= 0)));
        if (has("network") || has("bluetooth") || !has("battery")) return raw;
        const out = Object.assign({}, raw);
        for (const z of zones) {
            const list = [];
            for (const e of (Array.isArray(raw[z]) ? raw[z] : [])) {
                if (e === "battery") {
                    list.push(e, "network", "bluetooth");
                } else if (e && Array.isArray(e.group) && e.group.indexOf("battery") >= 0) {
                    const g = [];
                    for (const id of e.group) {
                        g.push(id);
                        if (id === "battery") g.push("network", "bluetooth");
                    }
                    list.push(Object.assign({}, e, { group: g }));
                } else {
                    list.push(e);
                }
            }
            out[z] = list;
        }
        return out;
    }

    function normalize(raw) {
        const seen = [];
        const out = {};
        const take = id => {
            if (!isWidget(id) || seen.indexOf(id) >= 0) return false;
            seen.push(id);
            return true;
        };
        for (const z of zones) {
            out[z] = [];
            const list = raw && Array.isArray(raw[z]) ? raw[z] : [];
            for (const e of list) {
                if (typeof e === "string") {
                    if (take(e)) out[z].push({ type: "widget", id: e });
                } else if (e && Array.isArray(e.group)) {
                    out[z].push({ type: "group", items: e.group.filter(take), size: isSize(e.size) ? e.size : "" });
                }
            }
        }
        return out;
    }
    function toRaw(l) {
        const out = { v: 2 };
        for (const z of zones)
            out[z] = l[z].map(e => {
                if (e.type !== "group") return e.id;
                const g = { group: e.items.slice() };
                if (isSize(e.size)) g.size = e.size;
                return g;
            });
        return out;
    }
    readonly property var savedLayout: {
        try { return JSON.parse(JSON.stringify(p.layout)) || ({}); } catch (e) { return ({}); }
    }
    readonly property bool customLayout: !!(savedLayout && Array.isArray(savedLayout.left) && Array.isArray(savedLayout.center) && Array.isArray(savedLayout.right))
    readonly property var layout: normalize(customLayout ? migrate(savedLayout) : defaultLayout)
    readonly property var placed: {
        const out = [];
        for (const z of zones)
            for (const e of layout[z]) {
                if (e.type === "group") out.push(...e.items);
                else out.push(e.id);
            }
        return out;
    }
    readonly property var unplaced: widgets.filter(w => placed.indexOf(w.id) < 0).map(w => w.id)

    function _copy() { return normalize(toRaw(layout)); }
    function _save(l) { p.layout = toRaw(l); }
    function _ok(l, zone, i) { return zones.indexOf(zone) >= 0 && i >= 0 && i < l[zone].length; }

    function addGroup(zone) {
        if (zones.indexOf(zone) < 0) return;
        const l = _copy();
        l[zone].push({ type: "group", items: [], size: "" });
        _save(l);
    }
    function addWidget(zone, id) {
        if (zones.indexOf(zone) < 0 || !isWidget(id) || placed.indexOf(id) >= 0) return;
        const l = _copy();
        l[zone].push({ type: "widget", id: id });
        _save(l);
    }
    function addToGroup(zone, gi, id) {
        const l = _copy();
        if (!_ok(l, zone, gi) || l[zone][gi].type !== "group" || !isWidget(id) || placed.indexOf(id) >= 0) return;
        l[zone][gi].items.push(id);
        _save(l);
    }
    function removeEntry(zone, i) {
        const l = _copy();
        if (!_ok(l, zone, i)) return;
        l[zone].splice(i, 1);
        _save(l);
    }
    function ungroup(zone, i) {
        const l = _copy();
        if (!_ok(l, zone, i) || l[zone][i].type !== "group") return;
        l[zone].splice(i, 1, ...l[zone][i].items.map(id => ({ type: "widget", id: id })));
        _save(l);
    }
    function makeGroup(zone, i) {
        const l = _copy();
        if (!_ok(l, zone, i) || l[zone][i].type !== "widget") return;
        l[zone][i] = { type: "group", items: [l[zone][i].id], size: "" };
        _save(l);
    }
    function moveEntry(zone, i, delta) {
        const l = _copy();
        const j = i + delta;
        if (!_ok(l, zone, i) || !_ok(l, zone, j)) return;
        const t = l[zone][i];
        l[zone][i] = l[zone][j];
        l[zone][j] = t;
        _save(l);
    }
    function moveEntryToZone(zone, i, toZone) {
        const l = _copy();
        if (!_ok(l, zone, i) || zones.indexOf(toZone) < 0 || toZone === zone) return;
        const e = l[zone].splice(i, 1)[0];
        if (zones.indexOf(toZone) > zones.indexOf(zone)) l[toZone].unshift(e);
        else l[toZone].push(e);
        _save(l);
    }
    function removeFromGroup(zone, gi, ii) {
        const l = _copy();
        if (!_ok(l, zone, gi) || l[zone][gi].type !== "group") return;
        const items = l[zone][gi].items;
        if (ii < 0 || ii >= items.length) return;
        items.splice(ii, 1);
        _save(l);
    }
    function moveInGroup(zone, gi, ii, delta) {
        const l = _copy();
        if (!_ok(l, zone, gi) || l[zone][gi].type !== "group") return;
        const items = l[zone][gi].items;
        const j = ii + delta;
        if (ii < 0 || ii >= items.length || j < 0 || j >= items.length) return;
        const t = items[ii];
        items[ii] = items[j];
        items[j] = t;
        _save(l);
    }
    function takeOutOfGroup(zone, gi, ii) {
        const l = _copy();
        if (!_ok(l, zone, gi) || l[zone][gi].type !== "group") return;
        const items = l[zone][gi].items;
        if (ii < 0 || ii >= items.length) return;
        const id = items.splice(ii, 1)[0];
        l[zone].splice(gi + 1, 0, { type: "widget", id: id });
        _save(l);
    }
    function dropAt(src, dz, di, dii) {
        if (!src) return;
        const l = _copy();
        let moving;
        if (src.k === "tray") {
            if (!isWidget(src.id) || placed.indexOf(src.id) >= 0) return;
            moving = { type: "widget", id: src.id };
        } else {
            if (!_ok(l, src.zone, src.i)) return;
            const se = l[src.zone][src.i];
            if (src.k === "item") {
                if (se.type !== "group" || src.ii < 0 || src.ii >= se.items.length) return;
                moving = { type: "widget", id: se.items[src.ii] };
            } else {
                moving = se;
            }
        }
        if (dz !== "" && zones.indexOf(dz) < 0) return;
        let dg = null;
        if (dz !== "" && dii >= 0) {
            if (moving.type !== "widget" || !_ok(l, dz, di) || l[dz][di].type !== "group") return;
            dg = l[dz][di];
        }
        let shiftEntry = 0;
        let shiftItem = 0;
        if (src.k === "entry") {
            l[src.zone].splice(src.i, 1);
            if (src.zone === dz && src.i < di) shiftEntry = 1;
        } else if (src.k === "item") {
            const sg = l[src.zone][src.i];
            sg.items.splice(src.ii, 1);
            if (dg && dg === sg && src.ii < dii) shiftItem = 1;
        }
        if (dz !== "") {
            if (dg) {
                dg.items.splice(Math.max(0, Math.min(dii - shiftItem, dg.items.length)), 0, moving.id);
            } else {
                l[dz].splice(Math.max(0, Math.min(di - shiftEntry, l[dz].length)), 0, moving);
            }
        }
        _save(l);
    }
    function resetLayout() { p.layout = ({}); }

    Process {
        id: mkdir
        command: ["mkdir", "-p", Quickshell.env("HOME") + "/.local/state/phoenix"]
    }
    Component.onCompleted: mkdir.running = true

    Process {
        id: backup
        property string src: ""
        command: ["cp", "-f", src, src + ".broken"]
    }
    FileView {
        id: barFile
        path: Quickshell.env("HOME") + "/.local/state/phoenix/bar.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                writeAdapter();
            } else {
                console.warn("phoenix: bar.json could not be read (" + error + "); a copy was kept as bar.json.broken");
                backup.src = path;
                backup.running = true;
            }
        }

        adapter: JsonAdapter {
            id: p
            property string style: ""
            property var layout: ({})
            property bool groupPill: true
            property bool centerMiddle: true
            property string capsuleColor: "tonal"
            property bool capsuleFull: false
            property real widgetScale: 1
            property var widgetSizes: ({})
        }
    }

    IpcHandler {
        target: "bar"

        function style(name: string): void { root.setStyle(name); }
        function cycle(): void { root.cycle(); }
        function layout(): string { return JSON.stringify(root.toRaw(root.layout)); }
        function resetLayout(): void { root.resetLayout(); }
        function widgetSize(id: string, size: string): void { root.setWidgetSize(id, size === "auto" ? "" : size); }
    }
}
