pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Polkit

Singleton {
    id: root

    readonly property bool active: agent.isActive
    readonly property var flow: agent.flow

    property bool ready: false
    property int failCount: 0

    readonly property string message: {
        const m = (flow?.message ?? "").trim();
        return m.endsWith(".") ? m.slice(0, -1) : m;
    }
    readonly property string actionId: flow?.actionId ?? ""
    readonly property string hint: (flow?.supplementaryMessage ?? "").trim()
    readonly property bool hintIsError: flow?.supplementaryIsError ?? false
    readonly property bool hidden: !(flow?.responseVisible ?? false)
    readonly property string prompt: {
        const p = (flow?.inputPrompt ?? "").trim();
        const q = p.endsWith(":") ? p.slice(0, -1).trim() : p;
        return q !== "" ? q : (hidden ? "Password" : "Input");
    }

    function submit(text: string): void {
        if (!flow) return;
        ready = false;
        flow.submit(text);
    }
    function cancel(): void {
        if (flow) flow.cancelAuthenticationRequest();
    }

    Connections {
        target: root.flow
        function onAuthenticationFailed() {
            root.failCount++;
            root.ready = true;
        }
    }

    PolkitAgent {
        id: agent
        onAuthenticationRequestStarted: {
            root.failCount = 0;
            root.ready = true;
        }
    }
}
