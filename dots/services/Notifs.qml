pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool silent: false
    property var list: []
    readonly property var popups: list.filter(n => n.popup)

    function init(): void {}   

    function drop(id: int): void {
        root.list = root.list.filter(n => n.id !== id);
    }
    function discard(id: int): void {
        const it = root.list.find(n => n.id === id);
        root.drop(id);
        if (it && it.ref) {
            try { it.ref.dismiss(); } catch (e) {}
        }
    }
    function discardAll(): void {
        const old = root.list;
        root.list = [];
        for (const it of old) {
            try { it.ref.dismiss(); } catch (e) {}
        }
    }
    function closePopup(id: int): void {
        root.list = root.list.map(n => n.id === id ? Object.assign({}, n, { popup: false }) : n);
    }
    function invoke(id: int, identifier: string): void {
        const it = root.list.find(n => n.id === id);
        if (it && it.ref) {
            for (const a of it.ref.actions) {
                if (a.identifier === identifier) {
                    a.invoke();
                    break;
                }
            }
        }
        root.discard(id);
    }

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        imageSupported: true
        persistenceSupported: true
        keepOnReload: false

        onNotification: n => {
            n.tracked = true;
            const showPopup = !root.silent && !SidebarState.open;
            const item = {
                id: n.id,
                appName: n.appName,
                appIcon: n.appIcon,
                image: n.image,
                summary: n.summary,
                body: n.body,
                time: Date.now(),
                urgency: n.urgency,
                timeout: n.expireTimeout > 0 ? n.expireTimeout * 1000 : 0,
                actions: n.actions.map(a => ({ identifier: a.identifier, text: a.text })),
                popup: showPopup,
                ref: n
            };
            root.list = [item, ...root.list.filter(x => x.id !== n.id)];
            n.closed.connect(() => root.drop(n.id));
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.popups.length > 0
        onTriggered: {
            const now = Date.now();
            let changed = false;
            const next = root.list.map(n => {
                if (n.popup && n.urgency !== 2 && now - n.time > (n.timeout > 0 ? n.timeout : 7000)) {
                    changed = true;
                    return Object.assign({}, n, { popup: false });
                }
                return n;
            });
            if (changed) root.list = next;
        }
    }
}
