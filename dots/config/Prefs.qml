pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/phoenix"

    property alias glass: p.glass
    property alias softness: p.softness
    property alias uiRounding: p.uiRounding              
    property alias wallpaperEnabled: p.wallpaperEnabled
    property alias fontBody: p.fontBody
    property alias fontDisplay: p.fontDisplay

    property alias barAtBottom: p.barAtBottom
    property alias barStyle: p.barStyle                 
    property alias showLauncherBtn: p.showLauncherBtn
    property alias showWorkspaces: p.showWorkspaces
    property alias showWallpaperBtn: p.showWallpaperBtn
    property alias showSettingsBtn: p.showSettingsBtn
    property alias showWindowTitle: p.showWindowTitle
    property alias windowTitleMax: p.windowTitleMax
    property alias showMedia: p.showMedia
    property alias mediaIdle: p.mediaIdle               
    property alias mediaArt: p.mediaArt
    property alias mediaVisualizer: p.mediaVisualizer
    property alias mediaHoverCard: p.mediaHoverCard
    property alias netHoverCard: p.netHoverCard
    property alias batteryHoverCard: p.batteryHoverCard
    property alias bluetoothHoverCard: p.bluetoothHoverCard
    property alias statsHoverCard: p.statsHoverCard
    property alias hoverCardNotch: p.hoverCardNotch
    property alias showVolume: p.showVolume
    property alias showBattery: p.showBattery
    property alias showDate: p.showDate
    property alias showClock: p.showClock
    property alias barThickness: p.barThickness
    property alias barWidth: p.barWidth                  
    property alias barMarginEdge: p.barMarginEdge
    property alias barPadding: p.barPadding
    property alias barSpacing: p.barSpacing
    property alias barCorners: p.barCorners
    property alias barOpacity: p.barOpacity
    property alias barBorderWidth: p.barBorderWidth
    property alias barShadow: p.barShadow
    property alias barIslandTransparent: p.barIslandTransparent
    property alias barCapsules: p.barCapsules
    property alias barModuleBorder: p.barModuleBorder
    property alias barCapsuleOpacity: p.barCapsuleOpacity
    property alias barFontScale: p.barFontScale
    property alias barFontWeight: p.barFontWeight
    property alias barAutoHide: p.barAutoHide
    property alias barAutoHideDelay: p.barAutoHideDelay
    property alias barReserveSpace: p.barReserveSpace
    property alias barRevealOnWorkspace: p.barRevealOnWorkspace
    property alias barLayer: p.barLayer
    property alias barAllMonitors: p.barAllMonitors
    property alias showVolumePercent: p.showVolumePercent
    property alias showStats: p.showStats
    property alias statsCpu: p.statsCpu
    property alias statsMem: p.statsMem
    property alias statsDisk: p.statsDisk
    property alias statsNumbers: p.statsNumbers
    property alias showNotifs: p.showNotifs
    property alias showBatteryPercent: p.showBatteryPercent
    property alias batteryStyle: p.batteryStyle          
    property alias batteryShowIcon: p.batteryShowIcon
    property alias clockSeconds: p.clockSeconds
    property alias clockStyle: p.clockStyle              
    property alias clockShowDate: p.clockShowDate
    property alias clockScale: p.clockScale
    property alias barSegments: p.barSegments
    property alias barSegmentGap: p.barSegmentGap
    property alias barSegmentShape: p.barSegmentShape
    property alias barSegmentInner: p.barSegmentInner
    property alias barClockAccent: p.barClockAccent
    property alias workspaceCount: p.workspaceCount
    property alias workspaceNumbers: p.workspaceNumbers
    property alias workspaceShowEmpty: p.workspaceShowEmpty
    property alias workspaceStyle: p.workspaceStyle      
    property alias workspaceSlide: p.workspaceSlide      

    property alias phoneStatus: p.phoneStatus            
    property alias phoneLabel: p.phoneLabel              
    property alias sidebarTab: p.sidebarTab              
    property alias sidebarCollapsed: p.sidebarCollapsed
    property alias quickToggles: p.quickToggles          
    property alias displayGamma: p.displayGamma          
    property alias eyeBreak: p.eyeBreak                  
    property alias eyeBreakMin: p.eyeBreakMin            
    property alias eyeBreakLook: p.eyeBreakLook          
    property alias nightTemp: p.nightTemp                
    property alias nightAuto: p.nightAuto
    property alias nightFrom: p.nightFrom
    property alias nightTo: p.nightTo
    property alias dashCards: p.dashCards                
    property alias dashClockAnalog: p.dashClockAnalog
    property alias dashClockDate: p.dashClockDate
    property alias dashOnClick: p.dashOnClick            
    property alias dashWeekends: p.dashWeekends          
    property alias polkitDim: p.polkitDim                
    property alias osdEnabled: p.osdEnabled
    property alias osdVolume: p.osdVolume
    property alias osdBrightness: p.osdBrightness
    property alias osdShowPercent: p.osdShowPercent
    property alias osdMic: p.osdMic
    property alias osdLocks: p.osdLocks                  
    property alias osdLayout: p.osdLayout                
    property alias osdAttach: p.osdAttach                
    property alias osdHorizontal: p.osdHorizontal        
    property alias osdVertical: p.osdVertical            
    property alias osdTimeout: p.osdTimeout              
    property alias showDock: p.showDock
    property alias dockPosition: p.dockPosition          
    property alias dockAlignment: p.dockAlignment        
    property alias dockIconSize: p.dockIconSize
    property alias dockScale: p.dockScale
    property alias dockMargin: p.dockMargin              
    property alias dockPadding: p.dockPadding
    property alias dockSpacing: p.dockSpacing
    property alias dockOpacity: p.dockOpacity
    property alias dockBackground: p.dockBackground
    property alias dockBorder: p.dockBorder
    property alias dockIndicator: p.dockIndicator        
    property alias dockAutoHide: p.dockAutoHide          
    property alias dockIntelligentHide: p.dockIntelligentHide
    property alias dockLaunchStyle: p.dockLaunchStyle    
    property alias dockPoof: p.dockPoof
    property alias dockGlass: p.dockGlass                
    property alias dockGlassShimmer: p.dockGlassShimmer
    property alias dockGlassDroplet: p.dockGlassDroplet
    property alias dockDropletSize: p.dockDropletSize
    property alias dockAllMonitors: p.dockAllMonitors
    property alias dockMagnification: p.dockMagnification
    property alias dockMagnificationScale: p.dockMagnificationScale
    property alias dockMagnificationRadius: p.dockMagnificationRadius
    property alias dockMagnificationCurve: p.dockMagnificationCurve
    property alias dockMagnificationMotion: p.dockMagnificationMotion
    property alias dockIslands: p.dockIslands
    property alias dockIslandGap: p.dockIslandGap
    property alias dockPreview: p.dockPreview
    property alias dockBadges: p.dockBadges
    property alias dockPinned: p.dockPinned              
    property alias dockLeftModules: p.dockLeftModules    
    property alias dockRightModules: p.dockRightModules

    property alias widgetClock: p.widgetClock
    property alias widgetCalendar: p.widgetCalendar
    property alias widgetStats: p.widgetStats
    property alias widgetMedia: p.widgetMedia
    property alias widgetGlance: p.widgetGlance          
    property alias glanceWeather: p.glanceWeather
    property alias glanceQuote: p.glanceQuote
    property alias glanceCity: p.glanceCity              
    property alias glanceFahrenheit: p.glanceFahrenheit
    property alias glanceSize: p.glanceSize              
    property alias glanceInk: p.glanceInk                
    property alias glanceX: p.glanceX                    
    property alias glanceY: p.glanceY                    
    property alias glanceLocked: p.glanceLocked
    property alias clockWidgetStyle: p.clockWidgetStyle      
    property alias clockWidgetSize: p.clockWidgetSize        
    property alias clockWidgetX: p.clockWidgetX              
    property alias clockWidgetY: p.clockWidgetY              
    property alias clockWidgetLocked: p.clockWidgetLocked
    property alias clockWidgetSeconds: p.clockWidgetSeconds

    property alias screenFrame: p.screenFrame
    property alias screenFrameSize: p.screenFrameSize          
    property alias screenFrameRadius: p.screenFrameRadius      
    property alias screenFrameColor: p.screenFrameColor        
    property alias screenFrameReserve: p.screenFrameReserve    
    property alias screenFrameLayer: p.screenFrameLayer        

    property alias launcher: p.launcher                 
    property alias launcherBanner: p.launcherBanner
    property alias launcherIcon: p.launcherIcon          
    property alias launcherIconFill: p.launcherIconFill  
    property alias launcherRows: p.launcherRows
    property alias terminal: p.terminal
    property alias fileManager: p.fileManager

    property alias clockFormat: p.clockFormat           
    property alias dateFormat: p.dateFormat

    property alias statsIntervalSec: p.statsIntervalSec
    property alias wifiRescanSec: p.wifiRescanSec
    property alias volumeStep: p.volumeStep             
    property alias defaultPlayer: p.defaultPlayer       

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
    }
    Component.onCompleted: mkdir.running = true

    Timer {
        id: saveTimer
        interval: 250
        onTriggered: store.writeAdapter()
    }

    FileView {
        id: store
        path: root.stateDir + "/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) store.writeAdapter();
        }

        adapter: JsonAdapter {
            id: p
            property bool glass: false
            property real softness: 0.25
            property real uiRounding: 1.0
            property bool wallpaperEnabled: true
            property string fontBody: "Rubik"
            property string fontDisplay: "Gabarito"

            property bool barAtBottom: false
            property string barStyle: ""
            property bool showLauncherBtn: true
            property bool showWorkspaces: true
            property bool showWallpaperBtn: true
            property bool showSettingsBtn: true
            property bool showWindowTitle: true
            property int windowTitleMax: 220
            property bool showMedia: true
            property bool mediaIdle: true
            property bool mediaArt: true
            property bool mediaVisualizer: true
            property bool mediaHoverCard: true
            property bool netHoverCard: true
            property bool batteryHoverCard: true
            property bool bluetoothHoverCard: true
            property bool statsHoverCard: true
            property bool hoverCardNotch: true
            property bool showVolume: true
            property bool showBattery: true
            property bool showDate: true
            property bool showClock: true
            property int barThickness: 52
            property int barWidth: -1
            property int barMarginEdge: 8
            property int barPadding: 8
            property int barSpacing: 8
            property string barCorners: "auto"
            property real barOpacity: 1.0
            property int barBorderWidth: 0
            property bool barShadow: false
            property bool barIslandTransparent: true
            property bool barCapsules: true
            property int barModuleBorder: 1
            property real barCapsuleOpacity: 1.0
            property real barFontScale: 1.0
            property int barFontWeight: 400
            property bool barAutoHide: false
            property int barAutoHideDelay: 600
            property bool barReserveSpace: true
            property bool barRevealOnWorkspace: true
            property string barLayer: "top"
            property bool barAllMonitors: true
            property bool showVolumePercent: true
            property bool showStats: true       
            property bool statsCpu: true
            property bool statsMem: true
            property bool statsDisk: false
            property bool statsNumbers: false   
            property bool showNotifs: true      
            property bool showBatteryPercent: true
            property string batteryStyle: "default"
            property bool batteryShowIcon: true
            property bool clockSeconds: false
            property string clockStyle: "default"
            property bool clockShowDate: true
            property real clockScale: 1.0
            property bool barSegments: false
            property int barSegmentGap: 3
            property string barSegmentShape: "joined"
            property int barSegmentInner: 6
            property bool barClockAccent: true
            property int workspaceCount: 5
            property bool workspaceNumbers: true
            property bool workspaceShowEmpty: true
            property string workspaceStyle: "pill"
            property bool workspaceSlide: true

            property var dashCards: ["calendar", "clock", "user", "cpu", "memory", "disk", "battery", "media"]
            property bool dashClockAnalog: false
            property bool dashClockDate: true
            property bool dashWeekends: true
            property bool dashOnClick: true
            property bool phoneStatus: false
            property string phoneLabel: ""
            property int sidebarTab: 0
            property bool sidebarCollapsed: false
            property var quickToggles: [
                { type: "network", size: 2 },
                { type: "bluetooth", size: 2 },
                { type: "idleInhibitor", size: 1 },
                { type: "mic", size: 1 },
                { type: "audio", size: 2 },
                { type: "nightLight", size: 2 },
                { type: "darkMode", size: 1 },
                { type: "notifications", size: 1 },
                { type: "gameMode", size: 1 },
                { type: "powerProfile", size: 1 },
                { type: "colorPicker", size: 1 }
            ]
            property real displayGamma: 100
            property bool eyeBreak: false
            property int eyeBreakMin: 20
            property int eyeBreakLook: 20
            property int nightTemp: 5000
            property bool nightAuto: false
            property string nightFrom: "19:00"
            property string nightTo: "06:30"
            property bool polkitDim: true
            property bool osdEnabled: true
            property bool osdVolume: true
            property bool osdBrightness: true
            property bool osdShowPercent: true
            property bool osdMic: true
            property bool osdLocks: true
            property bool osdLayout: false
            property bool osdAttach: true
            property int osdHorizontal: 50
            property int osdVertical: 10
            property int osdTimeout: 1600
            property bool showDock: true
            property string dockPosition: "bottom"
            property string dockAlignment: "center"
            property int dockIconSize: 40
            property real dockScale: 1.0
            property int dockMargin: 8
            property int dockPadding: 10
            property int dockSpacing: 6
            property real dockOpacity: 0.94
            property bool dockBackground: true
            property bool dockBorder: false
            property string dockIndicator: "circle"
            property bool dockAutoHide: false
            property bool dockIntelligentHide: false
            property string dockLaunchStyle: "bounce"
            property bool dockPoof: true
            property bool dockGlass: false
            property bool dockGlassShimmer: true
            property bool dockGlassDroplet: false
            property int dockDropletSize: 20
            property bool dockAllMonitors: true
            property bool dockMagnification: false
            property real dockMagnificationScale: 1.5
            property real dockMagnificationRadius: 2.35
            property string dockMagnificationCurve: "cosine"
            property string dockMagnificationMotion: "balanced"
            property bool dockIslands: false
            property int dockIslandGap: 8
            property bool dockPreview: true
            property bool dockBadges: true
            property var dockPinned: []
            property var dockLeftModules: ["Launcher"]
            property var dockRightModules: ["Media", "Tray"]

            property bool widgetClock: true
            property bool widgetCalendar: true
            property bool widgetStats: true
            property bool widgetMedia: true
            property bool widgetGlance: true
            property bool glanceWeather: true
            property bool glanceQuote: true
            property string glanceCity: ""
            property bool glanceFahrenheit: false
            property int glanceSize: 36
            property string glanceInk: "light"
            property real glanceX: -1
            property real glanceY: -1
            property bool glanceLocked: false
            property string clockWidgetStyle: "materialAnalog"
            property int clockWidgetSize: 280
            property real clockWidgetX: -1
            property real clockWidgetY: -1
            property bool clockWidgetLocked: false
            property bool clockWidgetSeconds: true

            property bool screenFrame: true
            property int screenFrameSize: 10
            property int screenFrameRadius: 24
            property string screenFrameColor: "surface"
            property bool screenFrameReserve: true
            property string screenFrameLayer: "top"

            property string launcher: "builtin"
            property bool launcherBanner: true
            property string launcherIcon: ""
            property bool launcherIconFill: false
            property int launcherRows: 7
            property string terminal: "foot"
            property string fileManager: "xdg-open \"$HOME\""

            property string clockFormat: "24"
            property string dateFormat: "dd/MM"

            property int statsIntervalSec: 2
            property int wifiRescanSec: 30
            property int volumeStep: 3
            property string defaultPlayer: ""
        }
    }
}
