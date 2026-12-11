pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property int focusTime: 25 * 60
    readonly property int breakTime: 5 * 60
    readonly property int longBreakTime: 15 * 60
    readonly property int cyclesBeforeLongBreak: 4

    property bool pomodoroRunning: false
    property bool pomodoroBreak: false
    property int pomodoroCycle: 0
    property real pomodoroStart: nowSec()
    property int pomodoroSecondsLeft: focusTime
    readonly property bool pomodoroLongBreak: pomodoroBreak && pomodoroCycle + 1 === cyclesBeforeLongBreak
    readonly property int pomodoroLapDuration: pomodoroLongBreak ? longBreakTime : pomodoroBreak ? breakTime : focusTime

    property bool stopwatchRunning: false
    property real stopwatchTime: 0          
    property real stopwatchStart: 0
    property var stopwatchLaps: []

    function nowSec(): real { return Math.floor(Date.now() / 1000); }
    function now10ms(): real { return Math.floor(Date.now() / 10); }

    function refreshPomodoro(): void {
        if (nowSec() >= pomodoroStart + pomodoroLapDuration) {
            pomodoroBreak = !pomodoroBreak;
            pomodoroStart = nowSec();
            let msg;
            if (pomodoroBreak && pomodoroCycle + 1 === cyclesBeforeLongBreak)
                msg = "Long break: " + Math.floor(longBreakTime / 60) + " minutes";
            else if (pomodoroBreak)
                msg = "Break: " + Math.floor(breakTime / 60) + " minutes";
            else
                msg = "Focus: " + Math.floor(focusTime / 60) + " minutes";
            Quickshell.execDetached(["notify-send", "Pomodoro", msg, "-a", "Shell"]);
            if (!pomodoroBreak) pomodoroCycle = (pomodoroCycle + 1) % cyclesBeforeLongBreak;
        }
        pomodoroSecondsLeft = pomodoroLapDuration - (nowSec() - pomodoroStart);
    }
    function togglePomodoro(): void {
        pomodoroRunning = !pomodoroRunning;
        if (pomodoroRunning) pomodoroStart = nowSec() + pomodoroSecondsLeft - pomodoroLapDuration;
    }
    function resetPomodoro(): void {
        pomodoroRunning = false;
        pomodoroBreak = false;
        pomodoroStart = nowSec();
        pomodoroCycle = 0;
        refreshPomodoro();
    }
    Timer {
        interval: 200
        repeat: true
        running: root.pomodoroRunning
        onTriggered: root.refreshPomodoro()
    }

    function toggleStopwatch(): void {
        if (stopwatchRunning) {
            stopwatchRunning = false;
        } else {
            if (stopwatchTime === 0) stopwatchLaps = [];
            stopwatchStart = now10ms() - stopwatchTime;
            stopwatchRunning = true;
        }
    }
    function stopwatchReset(): void {
        stopwatchRunning = false;
        stopwatchTime = 0;
        stopwatchLaps = [];
    }
    function stopwatchLap(): void {
        if (stopwatchTime > 0) stopwatchLaps = [...stopwatchLaps, stopwatchTime];
    }
    Timer {
        interval: 30
        repeat: true
        running: root.stopwatchRunning
        onTriggered: root.stopwatchTime = root.now10ms() - root.stopwatchStart
    }
}
