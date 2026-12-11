
----------------
---- VARIABLES --
----------------

local mainMod  = "SUPER"
local terminal = "kitty" -- fallback only; SUPER+Return uses the terminal set in phoenix's settings
local home     = os.getenv("HOME")

-- phoenix is launched by path, so IPC calls need the same selector
local shellDir = home .. "/phoenix/dots"
local qs       = "qs -p " .. shellDir
local function shell(target, fn) return hl.dsp.exec_cmd(qs .. " ipc call " .. target .. " " .. fn) end


------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1.07",
})


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- plugins enabled with `hyprpm enable scrolloverview`
    hl.exec_cmd("hyprpm reload -n")

    -- phoenix: bar, dock, wallpaper, launcher, sidebar and the notification daemon.
    -- Stop mako / dunst / swaync, only one daemon can own org.freedesktop.Notifications.
    hl.exec_cmd("qs -c ~/phoenix/dots")
end)

-- Built from source instead of hyprpm? Load the .so by absolute path:
-- hl.plugin.load(home .. "/.local/share/hyprland-scroll-overview/scrolloverview.so")


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(d0bcffee)", "rgba(cebdfeee)" }, angle = 45 },
            inactive_border = "rgba(49454f99)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        -- scrolloverview is built for the scrolling layout
        layout = "scrolling",
    },

    decoration = {
        rounding       = 16,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            color        = 0x66000000,
        },

        blur = {
            enabled  = true,
            size     = 8,
            passes   = 3,
            vibrancy = 0.2,
            noise    = 0.02,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        force_default_wallpaper = 0,    -- phoenix draws the wallpaper itself
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
    },
})

-- M3 expressive-ish motion
hl.curve("emphasized",  { type = "bezier", points = { {0.05, 0.7}, {0.1, 1}  } })
hl.curve("standard",    { type = "bezier", points = { {0.2, 0},    {0, 1}    } })
hl.curve("linear",      { type = "bezier", points = { {0, 0},      {1, 1}    } })
hl.curve("almostLinear",{ type = "bezier", points = { {0.5, 0.5},  {0.75, 1} } })
hl.curve("quick",       { type = "bezier", points = { {0.15, 0},   {0.1, 1}  } })
hl.curve("easy",        { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "emphasized" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
-- windowsMove covers moving, dragging, resizing, float toggles and scrolling the tape.
-- It used to inherit the soft "easy" spring from `windows`, which crawls back into place.
-- speed is in 100ms units, so 2 = 200ms. Lower is faster, 0.1 is nearly instant.
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 2,    bezier = "emphasized" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",    style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",  style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "emphasized" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "emphasized", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",     style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "standard", style = "slidevert" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "standard", style = "slidevert" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "standard", style = "slidevert" })


-------------------------
---- SCROLLING LAYOUT ----
-------------------------

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
        column_width             = 0.5,
        explicit_column_widths   = "0.333, 0.5, 0.667, 1.0",
    },
})


------------------------
---- SCROLLOVERVIEW ----
------------------------

-- Tuned for speed. The expensive parts of the overview are the blurred wallpaper, the shadow
-- behind every workspace card and the per-workspace wallpaper pass, so those are off.

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})


---------------------
---- LAYER RULES ----
---------------------

-- phoenix animates its own panels in QML, so Hyprland's layer open/close fade would only fight it.
-- Covers: wallpaper, widgets, frame, frame-space, corners, bar, dock, status, launcher,
--         sidebar, dashboard, picker, notifications.
hl.layer_rule({
    name    = "phoenix-no-anim",
    match   = { namespace = "^phoenix-" },
    no_anim = true,
})

-- Glass: blur behind the translucent tiles (Config.glass = true in phoenix)
hl.layer_rule({
    name         = "phoenix-blur",
    match        = { namespace = "^phoenix-(widgets|bar)$" },
    blur         = true,
    ignore_alpha = 0.3,
})

-- Same for the panels, if you make them translucent. The dock is left out because its
-- liquid-glass backdrop already refracts the wallpaper itself.
-- hl.layer_rule({
--     name         = "phoenix-blur-panels",
--     match        = { namespace = "^phoenix-(sidebar|launcher|dashboard|picker|notifications|status)$" },
--     blur         = true,
--     ignore_alpha = 0.3,
-- })


---------------------
---- WINDOW RULES ----
---------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})


---------------------
---- KEYBINDINGS ----
---------------------

-- Apps and phoenix
hl.bind(mainMod .. " + return",         hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + ALT + return",   hl.dsp.exec_cmd(terminal)) -- works even if the shell is down
hl.bind(mainMod .. " + E",              shell("apps", "files"))
hl.bind(mainMod .. " + D",          shell("launcher", "toggle"))
hl.bind(mainMod .. " + W",              shell("wallpaper", "toggle"))
hl.bind(mainMod .. " + N",              shell("sidebarRight", "toggle"))
--hl.bind(mainMod .. " + D",              shell("dashboard", "toggle"))
hl.bind(mainMod .. " + I",              shell("settings", "toggle"))
hl.bind(mainMod .. " + B",              shell("bar", "cycle"))
hl.bind(mainMod .. " + SHIFT + C",      hl.dsp.exec_cmd("hyprpicker -a"))

-- Overview (scrolloverview)
hl.bind(mainMod .. " + G", function()
    hl.plugin.scrolloverview.overview("toggle all")
end)
hl.bind(mainMod .. " + tab", function()
    hl.plugin.scrolloverview.overview("toggle")
end)

-- Windows
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + delete",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Focus: left/right walk the scrolling tape, up/down move inside a column
hl.bind(mainMod .. " + left",  hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + right", hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + L",     hl.dsp.layout("focus r"))

-- Scrolling layout: move the tape, reorder, resize and regroup columns
hl.bind(mainMod .. " + period",             hl.dsp.layout("move +col"))
hl.bind(mainMod .. " + comma",              hl.dsp.layout("move -col"))
hl.bind(mainMod .. " + SHIFT + left",       hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + SHIFT + right",      hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + R",                  hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + SHIFT + R",          hl.dsp.layout("colresize -conf"))
hl.bind(mainMod .. " + C",                  hl.dsp.layout("center"))
hl.bind(mainMod .. " + minus",              hl.dsp.layout("fit active"))
hl.bind(mainMod .. " + bracketleft",        hl.dsp.layout("consume_or_expel prev"))
hl.bind(mainMod .. " + bracketright",       hl.dsp.layout("consume_or_expel next"))
hl.bind(mainMod .. " + P",                  hl.dsp.layout("promote"))

-- Workspaces: SUPER + [0-9], move the window with SUPER + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with SUPER + LMB/RMB
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume, brightness, media (requires wpctl, brightnessctl, playerctl)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
