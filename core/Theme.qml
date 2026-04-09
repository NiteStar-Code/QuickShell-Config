pragma Singleton
import QtQuick

QtObject {
    // ── Everforest Dark mapped to Catppuccin naming ───────────────────────
    
    // Background & UI layers
    readonly property color base:      "#343f44"  // bg1
    readonly property color mantle:    "#2d353b"  // bg0
    readonly property color crust:     "#232a2e"  // bg0 hard
    readonly property color surface0:  "#3d484d"  // bg2
    readonly property color surface1:  "#475258"  // bg3
    readonly property color surface2:  "#4f585e"  // bg4
    readonly property color overlay0:  "#56635f"  // bg5
    readonly property color overlay1:  "#7a8478"  // grey0
    
    // Text layers
    readonly property color fg:        "#d3c6aa"  // fg
    readonly property color subtext1:  "#9da9a0"  // grey2
    readonly property color subtext0:  "#859289"  // grey1

    // Accent colors
    readonly property color rosewater: "#e67e80"  // red
    readonly property color flamingo:  "#e67e80"  // red
    readonly property color pink:      "#d699b6"  // purple
    readonly property color mauve:     "#d699b6"  // purple
    readonly property color red:       "#e67e80"  // red
    readonly property color maroon:    "#e69875"  // orange
    readonly property color peach:     "#e69875"  // orange
    readonly property color yellow:    "#dbbc7f"  // yellow
    readonly property color green:     "#a7c080"  // green
    readonly property color teal:      "#83c092"  // aqua
    readonly property color sky:       "#83c092"  // aqua
    readonly property color sapphire:  "#7fbbb3"  // blue
    readonly property color blue:      "#7fbbb3"  // blue
    readonly property color lavender:  "#d699b6"  // purple

    // ── Semantic aliases ──────────────────────────────────────────────────
    readonly property color barBg:          mantle
    readonly property color pillBg:         surface0
    readonly property color pillBorder:     surface1

    readonly property color wsActive:       fg
    readonly property color wsOpen:         overlay0
    readonly property color wsEmpty:        surface1

    readonly property color clockText:      fg

    readonly property color batFg:          fg
    readonly property color batCritical:    red
    readonly property color batLow:         peach
    readonly property color batMedium:      yellow
    readonly property color batFull:        green
    readonly property color batCharging:    blue

    // ── Fonts ─────────────────────────────────────────────────────────────
    readonly property string font:          "SF pro"                     // UI Text
    readonly property string iconFont:      "JetBrainsMono Nerd Font"    // Icons only
    readonly property int    fontSize:      13
}