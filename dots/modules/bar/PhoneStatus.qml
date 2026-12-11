import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
    spacing: 9 * Prefs.barFontScale

    PhoneNetwork {}
    PhoneBluetooth {}
    PhoneBattery {}
}
