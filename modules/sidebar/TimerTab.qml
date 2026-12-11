import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Item {
    id: root
    property bool stopwatch: false

    function pad(n: int): string { return (n < 10 ? "0" : "") + n; }
    function mmss(sec: int): string {
        const s = Math.max(0, sec);
        return pad(Math.floor(s / 60)) + ":" + pad(s % 60);
    }
    function stopwatchText(t10: real): string {
        const total = Math.floor(t10);
        const cs = total % 100;
        const s = Math.floor(total / 100) % 60;
        const m = Math.floor(total / 6000);
        return pad(m) + ":" + pad(s) + "." + pad(cs);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Chip { label: "Pomodoro"; selected: !root.stopwatch; onClicked: root.stopwatch = false }
            Chip { label: "Stopwatch"; selected: root.stopwatch; onClicked: root.stopwatch = true }
        }

        ColumnLayout {
            visible: !root.stopwatch
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            Item { Layout.fillHeight: true }

            Item {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 170
                implicitHeight: 170

                Canvas {
                    id: ring
                    anchors.fill: parent
                    readonly property real frac: Timers.pomodoroLapDuration > 0
                        ? Math.max(0, Math.min(1, Timers.pomodoroSecondsLeft / Timers.pomodoroLapDuration)) : 1
                    property color track: Theme.secondaryContainer
                    property color arc: Timers.pomodoroBreak ? Theme.tertiary : Theme.primary
                    onFracChanged: requestPaint()
                    onTrackChanged: requestPaint()
                    onArcChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        const cx = width / 2, cy = height / 2, r = Math.min(width, height) / 2 - 8;
                        ctx.lineWidth = 12;
                        ctx.lineCap = "round";
                        ctx.strokeStyle = track;
                        ctx.beginPath();
                        ctx.arc(cx, cy, r, 0, Math.PI * 2);
                        ctx.stroke();
                        ctx.strokeStyle = arc;
                        ctx.beginPath();
                        ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * frac);
                        ctx.stroke();
                    }
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    SText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.mmss(Timers.pomodoroSecondsLeft)
                        font.family: Theme.fontDisplay
                        font.pixelSize: 38
                        font.weight: Font.Bold
                    }
                    SText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Timers.pomodoroLongBreak ? "Long break" : Timers.pomodoroBreak ? "Break" : "Focus"
                        font.pixelSize: 13
                        color: Theme.m3onSurfaceVariant
                    }
                }
            }

            SText {
                Layout.alignment: Qt.AlignHCenter
                text: "Cycle " + (Timers.pomodoroCycle + 1) + " of " + Timers.cyclesBeforeLongBreak
                font.pixelSize: 12
                color: Theme.m3onSurfaceVariant
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                PillButton {
                    icon: Timers.pomodoroRunning ? "pause" : "play_arrow"
                    label: Timers.pomodoroRunning ? "Pause" : (Timers.pomodoroSecondsLeft < Timers.pomodoroLapDuration ? "Resume" : "Start")
                    toggled: true
                    size: 44
                    onClicked: Timers.togglePomodoro()
                }
                PillButton {
                    icon: "restart_alt"
                    label: "Reset"
                    size: 44
                    onClicked: Timers.resetPomodoro()
                }
            }

            Item { Layout.fillHeight: true }
        }

        ColumnLayout {
            visible: root.stopwatch
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            SText {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 6
                text: root.stopwatchText(Timers.stopwatchTime)
                font.family: Theme.fontDisplay
                font.pixelSize: 44
                font.weight: Font.Bold
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                PillButton {
                    icon: Timers.stopwatchRunning ? "pause" : "play_arrow"
                    label: Timers.stopwatchRunning ? "Pause" : (Timers.stopwatchTime > 0 ? "Resume" : "Start")
                    toggled: true
                    size: 44
                    onClicked: Timers.toggleStopwatch()
                }
                PillButton {
                    icon: "flag"
                    label: "Lap"
                    size: 44
                    onClicked: Timers.stopwatchLap()
                }
                PillButton {
                    icon: "restart_alt"
                    size: 44
                    onClicked: Timers.stopwatchReset()
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                model: Timers.stopwatchLaps.map((t, i, a) => ({ n: i + 1, t: t, d: t - (i > 0 ? a[i - 1] : 0) })).reverse()
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 36
                    radius: Theme.r(12)
                    color: Theme.surfaceContainerHighest
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        SText { text: "Lap " + modelData.n; color: Theme.m3onSurfaceVariant; font.pixelSize: 13 }
                        Item { Layout.fillWidth: true }
                        SText { text: "+" + root.stopwatchText(modelData.d); font.pixelSize: 13; color: Theme.m3onSurfaceVariant }
                        SText { text: root.stopwatchText(modelData.t); font.pixelSize: 13; font.weight: Font.DemiBold }
                    }
                }
            }
        }
    }
}
