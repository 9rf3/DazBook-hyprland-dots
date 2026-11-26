import QtQuick
import Quickshell
import Quickshell.Io
import "settings.js" as Settings

ShellRoot {
    id: shell

    property string activePanel: ""
    property var moduleRects: ({})
    property int barHeight: 33
    property int cursorX: -1
    property int cursorY: -1
    readonly property int screenWidth: Quickshell.screens.length > 0 ? Quickshell.screens[0].width : 1920

    function openPanel(name) {
        if (name === "bluetooth" || name === "audio" || name === "brightness" || name === "wifi")
            activePanel = name;
    }

    function closePanel(name) {
        if (activePanel === name)
            activePanel = "";
    }

    function togglePanel(name) {
        activePanel = activePanel === name ? "" : name;
    }

    function closeAll() {
        activePanel = "";
    }

    function panelIsHover(name) {
        return Settings.usesHover(name);
    }

    function activePanelWindow() {
        if (activePanel === "bluetooth") return bluetoothWindow;
        if (activePanel === "audio") return audioWindow;
        if (activePanel === "brightness") return brightnessWindow;
        if (activePanel === "wifi") return wifiWindow;
        return null;
    }

    function cursorInsidePanel() {
        var panel = activePanelWindow();
        if (!panel || !panel.visible)
            return false;

        var x0 = screenWidth - Settings.settings.panel.rightMargin - Settings.settings.panel.width;
        var y0 = barHeight + Settings.settings.panel.topMargin;
        return cursorX >= x0 && cursorX <= x0 + Settings.settings.panel.width
            && cursorY >= y0 && cursorY <= y0 + panel.height;
    }

    function cancelHoverClose() {
        hoverCloseTimer.stop();
    }

    function scheduleHoverClose() {
        if (activePanel.length === 0 || !panelIsHover(activePanel))
            return;
        if (hoverOverlay.hoveredModule.length > 0 || cursorInsidePanel())
            return;

        if (Settings.settings.hover.closeDelay <= 0)
            closeAll();
        else
            hoverCloseTimer.restart();
    }

    // Single source of truth for hover panels. waybar_geometry.py reports the
    // pointer position continuously, so this keeps working even after a panel
    // takes pointer focus away from the Waybar overlay.
    function updateHoverFromCursor() {
        if (cursorX < 0 || cursorY < 0)
            return;

        var module = hoverOverlay.moduleAt(cursorX, cursorY);
        hoverOverlay.hoveredModule = module;

        if (module.length > 0 && Settings.usesHover(module)) {
            cancelHoverClose();
            if (activePanel !== module)
                activePanel = module;
            return;
        }

        if (activePanel.length === 0 || !panelIsHover(activePanel))
            return;

        if (cursorInsidePanel())
            cancelHoverClose();
        else
            scheduleHoverClose();
    }

    onCursorXChanged: shell.updateHoverFromCursor()
    onCursorYChanged: shell.updateHoverFromCursor()

    Shortcut {
        sequence: "Escape"
        onActivated: shell.closeAll()
    }

    Timer {
        id: hoverCloseTimer
        interval: Settings.settings.hover.closeDelay
        repeat: false
        onTriggered: shell.closeAll()
    }

    IpcHandler {
        target: "hyprcontrol"

        function toggleBluetooth(): void { shell.togglePanel("bluetooth"); }
        function toggleAudio(): void { shell.togglePanel("audio"); }
        function toggleBrightness(): void { shell.togglePanel("brightness"); }
        function toggleWifi(): void { shell.togglePanel("wifi"); }

        function openBluetooth(): void { shell.openPanel("bluetooth"); }
        function openAudio(): void { shell.openPanel("audio"); }
        function openBrightness(): void { shell.openPanel("brightness"); }
        function openWifi(): void { shell.openPanel("wifi"); }

        function close(): void { shell.closeAll(); }
    }

    // Reads the exact on-screen position of the three Waybar modules so the
    // hover overlay lines up with them even when the bar layout changes.
    Process {
        id: geometryProcess
        command: ["python3", Quickshell.shellDir + "/waybar_geometry.py"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                try {
                    var obj = JSON.parse(data);
                    if (obj && obj.modules) {
                        shell.moduleRects = obj.modules;
                        shell.barHeight = obj.barHeight > 0 ? obj.barHeight : 33;
                        shell.cursorX = obj.cursor && obj.cursor.x >= 0 ? obj.cursor.x : -1;
                        shell.cursorY = obj.cursor && obj.cursor.y >= 0 ? obj.cursor.y : -1;
                    }
                } catch (e) {
                    // Waybar can be restarting; keep the last known geometry.
                }
            }
        }

        onExited: geometryRestart.restart()
    }

    Timer {
        id: geometryRestart
        interval: 2000
        repeat: false
        onTriggered: geometryProcess.running = true
    }

    WaybarHover {
        id: hoverOverlay
        rects: shell.moduleRects
        barHeight: shell.barHeight
        cursorX: shell.cursorX
        cursorY: shell.cursorY

        onClicked: m => shell.togglePanel(m)
    }

    PanelSurface {
        id: bluetoothWindow
        visible: shell.activePanel === "bluetooth"

        onHoverEntered: shell.cancelHoverClose()
        onHoverExited: shell.scheduleHoverClose()

        BluetoothPanel {
            onCloseRequested: shell.closePanel("bluetooth")
        }
    }

    PanelSurface {
        id: audioWindow
        visible: shell.activePanel === "audio"

        onHoverEntered: shell.cancelHoverClose()
        onHoverExited: shell.scheduleHoverClose()

        AudioPanel {
            onCloseRequested: shell.closePanel("audio")
        }
    }

    PanelSurface {
        id: brightnessWindow
        visible: shell.activePanel === "brightness"

        onHoverEntered: shell.cancelHoverClose()
        onHoverExited: shell.scheduleHoverClose()

        BrightnessPanel {
            onCloseRequested: shell.closePanel("brightness")
        }
    }

    PanelSurface {
        id: wifiWindow
        visible: shell.activePanel === "wifi"

        onHoverEntered: shell.cancelHoverClose()
        onHoverExited: shell.scheduleHoverClose()

        WifiPanel {
            onCloseRequested: shell.closePanel("wifi")
        }
    }
}
