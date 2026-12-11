pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    readonly property bool wanted: (Prefs.widgetGlance && Prefs.glanceWeather)
        || (Prefs.showDock && Prefs.dockLeftModules.concat(Prefs.dockRightModules).indexOf("Weather") >= 0)
    property bool ready: false
    property string error: ""

    property real temp: 0
    property real high: 0
    property real low: 0
    property int code: 0
    property bool isDay: true
    property string place: ""

    property real lat: NaN
    property real lon: NaN
    property string located: ""     

    readonly property string unitSymbol: Prefs.glanceFahrenheit ? "°F" : "°C"

    readonly property string label: {
        const c = code;
        if (c === 0) return "Clear";
        if (c === 1) return "Mostly clear";
        if (c === 2) return "Partly cloudy";
        if (c === 3) return "Overcast";
        if (c === 45 || c === 48) return "Fog";
        if (c >= 51 && c <= 55) return "Drizzle";
        if (c === 56 || c === 57) return "Freezing drizzle";
        if (c >= 61 && c <= 65) return "Rain";
        if (c === 66 || c === 67) return "Freezing rain";
        if (c >= 71 && c <= 75) return "Snow";
        if (c === 77) return "Snow grains";
        if (c >= 80 && c <= 82) return "Showers";
        if (c === 85 || c === 86) return "Snow showers";
        if (c === 95) return "Thunderstorm";
        if (c === 96 || c === 99) return "Thunderstorm, hail";
        return "Unknown";
    }
    readonly property string kind: {
        const c = code;
        if (c === 0 || c === 1) return isDay ? "clear" : "night";
        if (c === 2) return isDay ? "partly" : "partlyNight";
        if (c === 3) return "cloud";
        if (c === 45 || c === 48) return "fog";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "snow";
        if (c >= 95) return "storm";
        return "rain";
    }
    readonly property string icon: {
        const c = code;
        if (c === 0 || c === 1) return isDay ? "clear_day" : "clear_night";
        if (c === 2) return isDay ? "partly_cloudy_day" : "partly_cloudy_night";
        if (c === 3) return "cloud";
        if (c === 45 || c === 48) return "foggy";
        if (c >= 51 && c <= 55) return "rainy_light";
        if (c === 56 || c === 57 || c === 66 || c === 67) return "weather_mix";
        if ((c >= 61 && c <= 65) || (c >= 80 && c <= 82)) return "rainy";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "weather_snowy";
        if (c >= 95) return "thunderstorm";
        return "cloud";
    }

    function refresh() {
        if (!wanted) return;
        const city = Prefs.glanceCity.trim();
        const key = city !== "" ? city : "@ip";
        if (located === key && !isNaN(lat)) fetchForecast();
        else locate(key);
    }

    function locate(key) {
        locP.key = key;
        locP.command = key === "@ip"
            ? ["curl", "-sf", "--max-time", "10", "https://ipwho.is/"]
            : ["curl", "-sf", "--max-time", "10", "https://geocoding-api.open-meteo.com/v1/search?count=1&language=en&name=" + encodeURIComponent(key)];
        locP.running = true;
    }

    function fetchForecast() {
        fcP.command = ["curl", "-sf", "--max-time", "10",
            "https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon
            + "&current=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1"
            + (Prefs.glanceFahrenheit ? "&temperature_unit=fahrenheit" : "")];
        fcP.running = true;
    }

    Process {
        id: locP
        property string key: ""
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    if (locP.key === "@ip") {
                        if (d.success === false) throw new Error("ip");
                        root.lat = d.latitude; root.lon = d.longitude; root.place = d.city || "";
                    } else {
                        const r = d.results[0];
                        root.lat = r.latitude; root.lon = r.longitude; root.place = r.name || locP.key;
                    }
                    root.located = locP.key;
                    root.fetchForecast();
                } catch (e) {
                    root.ready = false;
                    root.error = locP.key === "@ip" ? "Couldn't find your location" : "Couldn't find \"" + locP.key + "\"";
                }
            }
        }
    }

    Process {
        id: fcP
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    root.temp = d.current.temperature_2m;
                    root.code = d.current.weather_code;
                    root.isDay = d.current.is_day === 1;
                    root.high = d.daily.temperature_2m_max[0];
                    root.low = d.daily.temperature_2m_min[0];
                    root.ready = true;
                    root.error = "";
                } catch (e) {
                    root.error = "Weather unavailable";
                }
            }
        }
    }

    Timer {
        interval: 20 * 60 * 1000
        repeat: true
        running: root.wanted
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Prefs
        function onGlanceCityChanged() { root.refresh(); }
        function onGlanceFahrenheitChanged() { root.refresh(); }
        function onGlanceWeatherChanged() { root.refresh(); }
        function onWidgetGlanceChanged() { root.refresh(); }
    }
}
