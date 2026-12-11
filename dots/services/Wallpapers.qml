pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower
import qs.config

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir: home + "/.local/state/phoenix"

    readonly property string path: s.path
    readonly property string url: imagePath === "" ? "" : (needsPoster ? toUrl(posterPath) + "?rev=" + posterRev : toUrl(s.path))
    readonly property string fill: s.fill               
    readonly property string scheme: s.scheme           
    readonly property bool dark: s.dark
    readonly property bool theming: s.theming           
    readonly property real dim: s.dim                   
    readonly property bool slideshow: s.slideshow
    readonly property int intervalMin: s.intervalMin
    readonly property bool shuffle: s.shuffle
    readonly property bool newestFirst: s.newestFirst
    readonly property string folder: s.folder !== "" ? s.folder : Config.wallpaperDir

    readonly property var videoExts: [".mp4", ".mkv", ".webm", ".mov", ".avi", ".m4v"]
    function isVideoPath(p) {
        const l = String(p).toLowerCase();
        return videoExts.some(e => l.endsWith(e));
    }
    readonly property bool engineActive: s.engineProject !== ""           
    readonly property bool isVideo: !engineActive && isVideoPath(s.path)  
    readonly property string videoUrl: isVideo ? toUrl(s.path) : ""
    readonly property string title: engineActive ? s.engineTitle : s.path.split("/").pop()
    readonly property bool pauseBattery: s.pauseBattery
    readonly property bool pauseFullscreen: s.pauseFullscreen
    readonly property int engineFps: s.engineFps
    readonly property string engineFolder: s.engineDir !== "" ? s.engineDir : home + "/.local/share/Steam/steamapps/workshop/content/431960"
    readonly property string engineProject: s.engineProject
    property bool engineInstalled: false
    property var engineItems: []                                          
    readonly property bool engineLoading: efm.status === FolderListModel.Loading

    property bool videoPaused: false
    property bool fullscreenNow: false
    readonly property bool onBattery: UPower.onBattery
    readonly property bool videoShouldPlay: !videoPaused && !(s.pauseBattery && onBattery) && !(s.pauseFullscreen && fullscreenNow)

    readonly property bool needsPoster: s.path !== "" && (isVideoPath(s.path) || s.path.toLowerCase().endsWith(".gif"))
    readonly property string posterPath: stateDir + "/poster.jpg"
    property int posterRev: 0
    property bool posterReady: false
    readonly property string imagePath: needsPoster ? (posterReady ? posterPath : "") : s.path

    property bool pickerOpen: false
    property string searchQuery: ""
    property var entries: []                            
    readonly property int total: fm.count
    readonly property bool loading: fm.status === FolderListModel.Loading
    readonly property bool themeBusy: matugen.running
    property bool themeFailed: false

    onPickerOpenChanged: if (!pickerOpen) searchQuery = ""
    onSearchQueryChanged: rebuildTimer.restart()

    function toUrl(p) {
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    function apply(p) {
        if (!p) return;
        s.engineProject = "";
        s.engineTitle = "";
        s.path = p;
        if (s.theming) runTheme();
    }
    function applyEngine(item) {
        if (!item) return;
        if (item.type === "video" && item.file !== "") {
            apply(item.dir + "/" + item.file);
            return;
        }
        s.engineTitle = item.title;
        s.engineProject = item.dir;
        s.path = item.preview !== "" ? item.preview : s.path;
        if (s.theming) runTheme();
    }
    function setPauseBattery(v) { s.pauseBattery = v; }
    function setPauseFullscreen(v) { s.pauseFullscreen = v; }
    function setEngineFps(v) { s.engineFps = Math.max(5, Math.min(144, v)); }
    function setEngineDir(p) {
        let x = (p || "").trim();
        if (x === "~" || x.startsWith("~/")) x = home + x.slice(1);
        if (x.length > 1 && x.endsWith("/")) x = x.slice(0, -1);
        s.engineDir = x;
    }
    function resetEngineDir() { s.engineDir = ""; }
    function pauseVideo() { videoPaused = true; }
    function playVideo() { videoPaused = false; }
    function setFill(v) { s.fill = v; }
    function setScheme(v) { s.scheme = v; if (s.theming) runTheme(); }
    function setDark(v) { s.dark = v; if (s.theming) runTheme(); }
    function setTheming(v) { s.theming = v; if (v) runTheme(); }
    function setDim(v) { s.dim = Math.max(0, Math.min(0.8, v)); }
    function setSlideshow(v) { s.slideshow = v; }
    function setIntervalMin(v) { s.intervalMin = v; }
    function setShuffle(v) { s.shuffle = v; }
    function setNewestFirst(v) { s.newestFirst = v; }
    function setFolder(p) {
        let x = (p || "").trim();
        if (x === "~" || x.startsWith("~/")) x = home + x.slice(1);
        if (x.length > 1 && x.endsWith("/")) x = x.slice(0, -1);
        s.folder = x === Config.wallpaperDir ? "" : x;
    }
    function resetFolder() { s.folder = ""; }

    function allPaths() {
        const out = [];
        for (let i = 0; i < fm.count; i++) {
            const p = fm.get(i, "filePath");
            if (p) out.push(p);
        }
        return out;
    }
    function step(dir) {
        const list = allPaths();
        if (list.length === 0) return;
        let i = list.indexOf(s.path);
        i = i < 0 ? (dir > 0 ? 0 : list.length - 1) : (i + dir + list.length) % list.length;
        apply(list[i]);
    }
    function randomWallpaper() {
        const list = allPaths();
        if (list.length === 0) return;
        let p = list[0];
        if (list.length > 1) {
            p = s.path;
            while (p === s.path) p = list[Math.floor(Math.random() * list.length)];
        }
        apply(p);
    }
    function applyFirst() {
        if (entries.length > 0) apply(entries[0].path);
    }

    function rebuild() {
        const q = searchQuery.trim().toLowerCase();
        const out = [];
        for (let i = 0; i < fm.count; i++) {
            const p = fm.get(i, "filePath");
            const n = fm.get(i, "fileName");
            if (!p) continue;
            if (q !== "" && n.toLowerCase().indexOf(q) < 0) continue;
            out.push({ path: p, name: n });
        }
        entries = out;
    }

    function runTheme() {
        if (imagePath === "") return;
        mkdir.running = true;
        if (matugen.running) matugen.again = true;
        else matugen.running = true;
    }

    property string themeLog: ""

    Process {
        id: matugen
        property bool again: false
        command: ["sh", "-c",
            "cfg=\"$1/matugen.toml\"; "
            + "printf '[config]\\n\\n[templates.phoenix]\\ninput_path = \"%s\"\\noutput_path = \"%s\"\\n\\n[templates.phoenixrofi]\\ninput_path = \"%s\"\\noutput_path = \"%s\"\\n' \"$2\" \"$1/colors.json\" \"$6\" \"$1/rofi-colors.rasi\" > \"$cfg\" && "
            + "exec matugen image \"$3\" --mode \"$4\" --type \"$5\" --source-color-index 0 -c \"$cfg\" 2>&1",
            "sh",
            root.stateDir,
            Quickshell.shellPath("matugen/phoenix-colors.json"),
            root.imagePath,
            root.dark ? "dark" : "light",
            root.scheme,
            Quickshell.shellPath("matugen/phoenix-rofi.rasi")]
        stdout: StdioCollector {
            onStreamFinished: root.themeLog = text.trim()
        }
        onExited: code => {
            root.themeFailed = code !== 0;
            if (again) {
                again = false;
                running = true;
            }
        }
    }

    onPathChanged: {
        if (needsPoster) makePoster();
        else makeBanner();
    }
    function makeBanner() {
        if (imagePath === "") return;
        bannerProc.running = false;
        bannerProc.running = true;
    }
    Process {
        id: bannerProc
        command: ["sh", "-c",
            "m=$(command -v magick || command -v convert) || exit 0; mkdir -p \"$1\"; "
            + "exec \"$m\" \"$2[0]\" -auto-orient -resize 700x200^ -gravity center -extent 700x200 -quality 90 \"$1/rofi-banner.jpg\"",
            "sh", root.stateDir, root.imagePath]
    }

    function makePoster() {
        posterReady = false;
        posterProc.running = false;
        posterProc.running = true;
    }
    Process {
        id: posterProc
        command: ["sh", "-c",
            "mkdir -p \"$1\"; "
            + "ffmpeg -y -hide_banner -loglevel error -ss 1 -i \"$2\" -frames:v 1 -q:v 2 \"$3\" 2>/dev/null "
            + "|| ffmpeg -y -hide_banner -loglevel error -i \"$2\" -frames:v 1 -q:v 2 \"$3\" 2>/dev/null",
            "sh", root.stateDir, root.path, root.posterPath]
        onExited: code => {
            if (code !== 0) return;
            root.posterRev++;
            root.posterReady = true;
            if (root.theming) root.runTheme();
            root.makeBanner();
        }
    }

    property var thumbReady: ({})
    property var thumbQueue: []
    function hashOf(str) {
        let h = 5381;
        for (let i = 0; i < str.length; i++) h = ((h * 33) ^ str.charCodeAt(i)) >>> 0;
        return h.toString(16);
    }
    function thumbFile(p) { return stateDir + "/thumbs/" + hashOf(p) + ".jpg"; }
    function thumbSource(p) {
        if (!p) return "";
        if (!isVideoPath(p)) return toUrl(p);
        if (thumbReady[p]) return toUrl(thumbFile(p));
        if (thumbQueue.indexOf(p) < 0) {
            thumbQueue = [...thumbQueue, p];
            thumbKick.restart();
        }
        return "";
    }
    Timer {
        id: thumbKick
        interval: 30
        onTriggered: if (!thumbProc.running) root.nextThumb()
    }
    function nextThumb() {
        if (thumbQueue.length === 0) return;
        thumbProc.target = thumbQueue[0];
        thumbQueue = thumbQueue.slice(1);
        thumbProc.running = true;
    }
    Process {
        id: thumbProc
        property string target: ""
        command: ["sh", "-c",
            "mkdir -p \"$1/thumbs\"; [ -s \"$3\" ] && exit 0; "
            + "ffmpeg -y -hide_banner -loglevel error -ss 1 -i \"$2\" -frames:v 1 -vf scale=520:-2 -q:v 4 \"$3\" 2>/dev/null "
            + "|| ffmpeg -y -hide_banner -loglevel error -i \"$2\" -frames:v 1 -vf scale=520:-2 -q:v 4 \"$3\" 2>/dev/null",
            "sh", root.stateDir, target, root.thumbFile(target)]
        onExited: code => {
            if (code === 0) {
                const m = Object.assign({}, root.thumbReady);
                m[target] = true;
                root.thumbReady = m;
            }
            root.nextThumb();
        }
    }

    Process {
        id: fsProbe
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.fullscreenNow = JSON.parse(text).fullscreen === 2; }
                catch (e) { root.fullscreenNow = false; }
            }
        }
    }
    Timer {
        id: fsDebounce
        interval: 120
        onTriggered: if (!fsProbe.running) fsProbe.running = true
    }
    Connections {
        target: Hyprland
        enabled: root.isVideo && s.pauseFullscreen
        function onRawEvent(ev) {
            const n = ev.name;
            if (n === "fullscreen" || n === "activewindowv2" || n === "workspacev2" || n === "closewindow" || n === "movewindowv2")
                fsDebounce.restart();
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v linux-wallpaperengine"]
        onExited: code => root.engineInstalled = code === 0
    }

    FolderListModel {
        id: efm
        folder: root.toUrl(root.engineFolder)
        showDirs: true
        showFiles: false
        showDotAndDotDot: false
    }
    Instantiator {
        id: engInst
        model: efm
        onObjectAdded: engBuild.restart()
        onObjectRemoved: engBuild.restart()
        delegate: Scope {
            id: ent
            required property string filePath
            required property string fileName
            property var info: null
            FileView {
                path: ent.filePath + "/project.json"
                printErrors: false
                onLoaded: {
                    try {
                        const j = JSON.parse(text());
                        ent.info = {
                            id: ent.fileName,
                            dir: ent.filePath,
                            title: j.title ? String(j.title) : ent.fileName,
                            type: j.type ? String(j.type).toLowerCase() : "scene",
                            file: j.file ? String(j.file) : "",
                            preview: j.preview ? ent.filePath + "/" + j.preview : ""
                        };
                    } catch (e) {
                        ent.info = null;
                    }
                    engBuild.restart();
                }
            }
        }
    }
    Timer {
        id: engBuild
        interval: 200
        onTriggered: root.buildEngine()
    }
    function buildEngine() {
        const out = [];
        for (let i = 0; i < engInst.count; i++) {
            const o = engInst.objectAt(i);
            if (o && o.info) out.push(o.info);
        }
        out.sort((a, b) => a.title.localeCompare(b.title));
        engineItems = out;
    }

    readonly property bool engineRunning: engineProc.running
    readonly property bool engineWant: engineActive && Prefs.wallpaperEnabled && engineInstalled && !(s.pauseBattery && onBattery)
    onEngineWantChanged: syncEngine()
    onEngineProjectChanged: syncEngine()
    onEngineFpsChanged: syncEngine()
    onFillChanged: if (engineActive) syncEngine()
    function syncEngine() {
        if (engineProc.running) engineProc.running = false;
        engineRestart.restart();
    }
    Timer {
        id: engineRestart
        interval: 400
        onTriggered: engineProc.running = root.engineWant
    }
    Process {
        id: engineProc
        command: {
            const a = ["linux-wallpaperengine", "--silent", "--fps", String(root.engineFps),
                "--scaling", root.fill === "fit" ? "fit" : (root.fill === "stretch" ? "stretch" : "fill")];
            for (const scr of Quickshell.screens) {
                a.push("--screen-root", scr.name, "--bg", root.engineProject);
            }
            return a;
        }
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
    }
    Component.onCompleted: mkdir.running = true

    FolderListModel {
        id: fm
        folder: root.toUrl(root.folder)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.avif", "*.bmp", "*.svg",
                      "*.mp4", "*.mkv", "*.webm", "*.mov", "*.avi", "*.m4v"]
        caseSensitive: false
        showDirs: false
        showDotAndDotDot: false
        sortField: root.newestFirst ? FolderListModel.Time : FolderListModel.Name
        sortReversed: root.newestFirst
        onCountChanged: rebuildTimer.restart()
        onStatusChanged: rebuildTimer.restart()
    }

    Timer {
        id: rebuildTimer
        interval: 40
        onTriggered: root.rebuild()
    }

    Timer {
        id: saveTimer
        interval: 300
        onTriggered: store.writeAdapter()
    }

    FileView {
        id: store
        path: root.stateDir + "/wallpaper.json"
        printErrors: false
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) store.writeAdapter();
        }

        adapter: JsonAdapter {
            id: s
            property string path: ""
            property string folder: ""
            property string fill: "crop"
            property string scheme: "scheme-tonal-spot"
            property bool dark: true
            property bool theming: true
            property real dim: 0
            property bool slideshow: false
            property int intervalMin: 30
            property bool shuffle: true
            property bool newestFirst: true
            property string engineProject: ""
            property string engineTitle: ""
            property string engineDir: ""
            property int engineFps: 30
            property bool pauseBattery: true
            property bool pauseFullscreen: true
        }
    }

    Timer {
        running: root.slideshow && fm.count > 1
        repeat: true
        interval: Math.max(1, root.intervalMin) * 60000
        onTriggered: root.shuffle ? root.randomWallpaper() : root.step(1)
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void { root.pickerOpen = !root.pickerOpen; }
        function open(): void { root.pickerOpen = true; }
        function close(): void { root.pickerOpen = false; }
        function next(): void { root.step(1); }
        function prev(): void { root.step(-1); }
        function random(): void { root.randomWallpaper(); }
        function banner(): void { root.makeBanner(); }
        function pause(): void { root.pauseVideo(); }
        function play(): void { root.playVideo(); }
        function playpause(): void { root.videoPaused = !root.videoPaused; }
        function set(path: string): void { root.apply(path); }
    }
}
