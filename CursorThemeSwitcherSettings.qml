import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "cursorThemeSwitcher"

    readonly property string keepCurrent: "keep/current"
    readonly property var cursorOptions: [{
        label: I18n.trFor("cursorThemeSwitcher", "Keep current cursor"),
        value: keepCurrent
    }].concat(SettingsData.availableCursorThemes.map(name => ({
        label: name === "System Default" ? I18n.trFor("cursorThemeSwitcher", "System Default") : name,
        value: name
    })))

    SelectionSetting {
        settingKey: "lightTheme"
        label: I18n.trFor("cursorThemeSwitcher", "Light mode cursor")
        description: I18n.trFor("cursorThemeSwitcher", "Applied when Dux switches to light mode.")
        options: root.cursorOptions
        defaultValue: root.keepCurrent
    }

    SelectionSetting {
        settingKey: "darkTheme"
        label: I18n.trFor("cursorThemeSwitcher", "Dark mode cursor")
        description: I18n.trFor("cursorThemeSwitcher", "Applied when Dux switches to dark mode.")
        options: root.cursorOptions
        defaultValue: root.keepCurrent
    }

    Component.onCompleted: SettingsData.detectAvailableCursorThemes()
}
