.pragma library

// Per-module trigger:
//   "click" - panel opens when the Waybar icon is clicked
//   "hover" - panel opens immediately when the pointer enters the Waybar icon
//
// Hover is handled by a small Quickshell overlay that is placed over the
// matching Waybar modules. It reads their exact positions from the Waybar
// accessibility tree, so the modules keep their normal look.
var settings = {
    trigger: {
        bluetooth: "hover",
        audio: "hover",
        brightness: "hover",
        wifi: "click"
    },

    panel: {
        width: 390,
        topMargin: 0,
        rightMargin: 10
    },

    hover: {
        openDelay: 0,
        closeDelay: 0
    },

    brightness: {
        refreshInterval: 2500
    }
};

function usesHover(module) {
    return settings.trigger[module] === "hover";
}

function hoverModules() {
    var result = [];
    for (var key in settings.trigger) {
        if (settings.trigger[key] === "hover")
            result.push(key);
    }
    return result;
}

function anyHover() {
    return hoverModules().length > 0;
}
