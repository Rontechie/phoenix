pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    readonly property var builtin: [
        ["The journey of a thousand miles begins with a single step.", "Lao Tzu"],
        ["It does not matter how slowly you go as long as you do not stop.", "Confucius"],
        ["Fall seven times, stand up eight.", "Japanese proverb"],
        ["A smooth sea never made a skilled sailor.", "English proverb"],
        ["Slow and steady wins the race.", "Aesop"],
        ["The unexamined life is not worth living.", "Socrates"],
        ["I think, therefore I am.", "René Descartes"],
        ["He who has a why to live can bear almost any how.", "Friedrich Nietzsche"],
        ["The only thing we have to fear is fear itself.", "Franklin D. Roosevelt"],
        ["No man ever steps in the same river twice.", "Heraclitus"],
        ["Imagination is more important than knowledge.", "Albert Einstein"],
        ["Genius is one percent inspiration and ninety-nine percent perspiration.", "Thomas Edison"],
        ["Nothing in life is to be feared, it is only to be understood.", "Marie Curie"],
        ["If I have seen further, it is by standing on the shoulders of giants.", "Isaac Newton"],
        ["Nothing great was ever achieved without enthusiasm.", "Ralph Waldo Emerson"],
        ["Go confidently in the direction of your dreams.", "Henry David Thoreau"],
        ["Well done is better than well said.", "Benjamin Franklin"],
        ["Energy and persistence conquer all things.", "Benjamin Franklin"],
        ["Fortune favors the bold.", "Virgil"],
        ["Seize the day.", "Horace"],
        ["We must cultivate our garden.", "Voltaire"],
        ["Simplicity is prerequisite for reliability.", "Edsger W. Dijkstra"],
        ["Programs must be written for people to read, and only incidentally for machines to execute.", "Abelson and Sussman"],
        ["Time you enjoy wasting is not wasted time.", "Marthe Troly-Curtin"],
        ["All that glitters is not gold.", "William Shakespeare"],
        ["Well begun is half done.", "Aristotle"],
        ["Rome was not built in a day.", "Proverb"],
        ["Practice makes perfect.", "Proverb"],
        ["A journey of a thousand miles starts under one's feet.", "Lao Tzu"],
        ["Courage is grace under pressure.", "Ernest Hemingway"]
    ]

    property var custom: []
    readonly property var pool: custom.length > 0 ? custom : builtin

    property int offset: 0
    readonly property int dayIndex: Math.floor((ClockInfo.now.getTime() - ClockInfo.now.getTimezoneOffset() * 60000) / 86400000)
    onDayIndexChanged: offset = 0

    readonly property var current: pool[(dayIndex + offset) % pool.length]
    readonly property string text: current[0]
    readonly property string author: current[1]

    function next() { offset = (offset + 1) % pool.length; }

    function parse(raw) {
        const out = [];
        const lines = raw.split("\n");
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim();
            if (line === "" || line[0] === "#") continue;
            const bar = line.lastIndexOf("|");
            if (bar > 0) out.push([line.substring(0, bar).trim(), line.substring(bar + 1).trim()]);
            else out.push([line, ""]);
        }
        return out;
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/phoenix/quotes.txt"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.custom = root.parse(file.text())
        onLoadFailed: root.custom = []
    }
}
