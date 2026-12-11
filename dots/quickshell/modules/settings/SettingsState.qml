pragma Singleton
import QtQuick
import Quickshell
import qs.modules.settings

Singleton {
    id: root

    property bool open: false
    property int page: 0
    property var stack: []                      

    property string selBt: ""                   
    property string selNet: ""                  
    property string selEth: ""                  
    property var selApp: null                   
    property string pickTarget: ""              

    readonly property string currentFile: "pages/" + (stack.length > 0 ? stack[stack.length - 1] : PageRegistry.pages[page].file) + ".qml"

    function toggle(): void { open = !open; }

    function go(idx: int): void {
        const i = Math.max(0, Math.min(PageRegistry.pages.length - 1, idx));
        const pg = PageRegistry.pages[i];
        if (pg.parent) {
            stack = [pg.file];      
            page = PageRegistry.pages.findIndex(p => p.key === pg.parent);
        } else {
            page = i;
            stack = [];
        }
    }
    function goTo(key: string): void {
        const i = PageRegistry.pages.findIndex(p => p.key === key);
        if (i >= 0) go(i);
        open = true;
    }
    function push(name: string): void { stack = [...stack, name]; }
    function pop(): void { stack = stack.slice(0, -1); }
}
