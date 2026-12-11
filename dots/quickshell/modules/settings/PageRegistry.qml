pragma Singleton
import QtQuick

QtObject {
    readonly property var pages: [
        { key: "wallpaper", file: "WallpaperPage",   label: "Wallpaper & style", rail: "Style",    icon: "palette",        shape: "Cookie9Sided", description: "Wallpaper, colours, glass",                  category: "Appearance" },
        { key: "network",   file: "NetworkPage",     label: "Network",           rail: "Network",  icon: "wifi",           shape: "Flower",       description: "Wi-Fi, ethernet, VPN",                       category: "Connectivity" },
        { key: "bluetooth", file: "BluetoothPage",   label: "Connected devices", rail: "Devices",  icon: "devices_other",  shape: "Clover4Leaf",  description: "Bluetooth, pairing",                         category: "Connectivity" },
        { key: "audio",     file: "AudioPage",       label: "Audio",             rail: "Audio",    icon: "volume_up",      shape: "SoftBurst",    description: "App volumes, sound devices",                 category: "Connectivity" },
        { key: "panels",    file: "PanelsPage",      label: "Panels",            rail: "Panels",   icon: "dock_to_bottom", shape: "Cookie6Sided", description: "Bar, desktop widgets, launcher",             category: "Shell" },
        { key: "general",   file: "GeneralPage",     label: "General",           rail: "General",  icon: "settings",       shape: "Sunny",        description: "Display, apps, services, time & region, about", category: "General" },

        { key: "display",   file: "DisplayPage",     label: "Display",           rail: "Display",  icon: "brightness_medium", description: "Brightness, gamma, night light, eye breaks", category: "General", parent: "general" },
        { key: "apps",      file: "AppsPage",        label: "Apps",              rail: "Apps",     icon: "apps",           description: "Default apps, installed apps",               category: "General", parent: "general" },
        { key: "services",  file: "ServicesPage",    label: "Services",          rail: "Services", icon: "build",          description: "Refresh rates, scroll step, player",         category: "General", parent: "general" },
        { key: "region",    file: "RegionPage",      label: "Time & region",     rail: "Region",   icon: "schedule",       description: "Clock format, date format",                  category: "General", parent: "general" },
        { key: "about",     file: "AboutPage",       label: "About",             rail: "About",    icon: "info",           description: "System information",                         category: "General", parent: "general" }
    ]
}
