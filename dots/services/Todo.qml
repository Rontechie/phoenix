pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property var list: []
    readonly property int remaining: list.filter(t => !t.done).length

    function save(): void { file.setText(JSON.stringify(root.list)); }
    function set(next): void { root.list = next; root.save(); }

    function add(text: string): void {
        const t = text.trim();
        if (t === "") return;
        root.set([...root.list, { content: t, done: false }]);
    }
    function setDone(index: int, done: bool): void {
        if (index < 0 || index >= root.list.length) return;
        root.set(root.list.map((t, i) => i === index ? { content: t.content, done: done } : t));
    }
    function remove(index: int): void {
        if (index < 0 || index >= root.list.length) return;
        root.set(root.list.filter((t, i) => i !== index));
    }

    FileView {
        id: file
        path: Prefs.stateDir + "/todo.json"
        printErrors: false
        onLoaded: {
            try {
                const v = JSON.parse(file.text());
                root.list = Array.isArray(v) ? v : [];
            } catch (e) {
                root.list = [];
            }
        }
        onLoadFailed: root.list = []
    }
}
