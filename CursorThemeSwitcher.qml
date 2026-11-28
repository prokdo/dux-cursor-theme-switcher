import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services

Scope {
    id: root

    property string pluginId: "cursorThemeSwitcher"
    property var pluginService: null
    property var pluginData: ({})
    property bool cursorThemesDetected: false
    readonly property bool ready: SettingsData._hasLoaded && !SettingsData._loading && SessionData._hasLoaded && pluginService !== null && cursorThemesDetected
    readonly property string keepCurrent: "keep/current"
    readonly property string lightTheme: pluginData.lightTheme || keepCurrent
    readonly property string darkTheme: pluginData.darkTheme || keepCurrent
    readonly property string selectedTheme: SessionData.isLightMode ? lightTheme : darkTheme
    readonly property int cursorSize: SettingsData.cursorSettings.size || 24
    readonly property bool hasX11Display: !!Quickshell.env("DISPLAY")
    property string lastMissingTheme: ""
    property string rootCursorTheme: ""
    property int rootCursorSize: 0

    function loadPluginData() {
        if (pluginService)
            pluginData = SettingsData.getPluginSettingsForPlugin(pluginId);
    }

    function applyTheme() {
        if (!ready)
            return;
        if (selectedTheme === keepCurrent) {
            lastMissingTheme = "";
            rootCursorTimer.stop();
            return;
        }
        if (SettingsData.availableCursorThemes.indexOf(selectedTheme) === -1) {
            if (lastMissingTheme !== selectedTheme) {
                lastMissingTheme = selectedTheme;
                console.warn("Cursor Theme Switcher: theme not installed:", selectedTheme);
                ToastService.showWarning(I18n.trFor("cursorThemeSwitcher", "Cursor theme is not installed: %1").arg(selectedTheme));
            }
            return;
        }
        lastMissingTheme = "";
        SettingsData.setCursorTheme(selectedTheme);
        if (hasX11Display)
            rootCursorTimer.restart();
    }

    Timer {
        id: rootCursorTimer
        interval: 100
        onTriggered: {
            if (!root.ready || root.selectedTheme === root.keepCurrent || SettingsData.availableCursorThemes.indexOf(root.selectedTheme) === -1)
                return;
            if (rootCursorProcess.running) {
                restart();
                return;
            }
            rootCursorProcess.requestedTheme = root.selectedTheme === "System Default"
                ? SettingsData.systemDefaultCursorTheme || "default"
                : root.selectedTheme;
            rootCursorProcess.requestedSize = root.cursorSize;
            rootCursorProcess.exec([
                "python3",
                decodeURIComponent(Qt.resolvedUrl("set-xwayland-cursor.py").toString().replace(/^file:\/\//, "")),
                rootCursorProcess.requestedTheme,
                String(rootCursorProcess.requestedSize)
            ]);
        }
    }

    Process {
        id: rootCursorProcess
        property string requestedTheme: ""
        property int requestedSize: 0
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    console.warn("Cursor Theme Switcher: XWayland:", text.trim());
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0 && exitStatus === 0) {
                root.rootCursorTheme = requestedTheme;
                root.rootCursorSize = requestedSize;
            } else {
                console.warn("Cursor Theme Switcher: XWayland cursor update failed:", exitCode, exitStatus);
            }
        }
    }

    function saveTheme(key, theme) {
        if (!ready)
            return "ERROR: plugin not ready";
        if (theme !== keepCurrent && SettingsData.availableCursorThemes.indexOf(theme) === -1)
            return "ERROR: theme not installed: " + theme;
        pluginService.savePluginData(pluginId, key, theme);
        return "OK";
    }

    IpcHandler {
        target: "cursor-theme-switcher"
        function setLightTheme(theme: string): string {
            return root.saveTheme("lightTheme", theme);
        }
        function setDarkTheme(theme: string): string {
            return root.saveTheme("darkTheme", theme);
        }
        function status(): string {
            return JSON.stringify({
                ready: root.ready,
                lightTheme: root.lightTheme,
                darkTheme: root.darkTheme,
                selectedTheme: root.selectedTheme,
                appliedTheme: SettingsData.cursorSettings.theme,
                rootCursorTheme: root.rootCursorTheme,
                rootCursorSize: root.rootCursorSize
            });
        }
    }

    onReadyChanged: Qt.callLater(applyTheme)
    onSelectedThemeChanged: Qt.callLater(applyTheme)
    onCursorSizeChanged: Qt.callLater(applyTheme)
    onPluginServiceChanged: loadPluginData()

    Connections {
        target: root.pluginService
        function onPluginDataChanged(changedPluginId) {
            if (changedPluginId === root.pluginId)
                root.loadPluginData();
        }
    }

    Connections {
        target: SettingsData
        function onPluginSettingsChanged() {
            root.loadPluginData();
        }
        function onAvailableCursorThemesChanged() {
            root.cursorThemesDetected = true;
            Qt.callLater(root.applyTheme);
        }
    }

    Component.onCompleted: {
        loadPluginData();
        SettingsData.detectAvailableCursorThemes();
        Qt.callLater(applyTheme);
    }
}
