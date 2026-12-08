-- User keybinds (survive caelestia config updates)

-- ALT + Q: open kitty
hl.bind("ALT + Q", hl.dsp.exec_cmd("kitty"))

-- SUPER + C: open Claude Code in kitty
hl.bind("SUPER + C", hl.dsp.exec_cmd("kitty --directory ~/Projects claude"))

-- SUPER + TAB: hide/show all windows on the current workspace ("show desktop")
-- Windows are stashed in a per-workspace special workspace and brought back on the next press.
hl.bind("SUPER + TAB", function()
    local ws = hl.get_active_workspace()
    if not ws then return end

    local stash   = "special:hidden_" .. tostring(ws.id)
    local windows = hl.get_windows() or {}

    local visible, hidden = {}, {}
    for _, w in ipairs(windows) do
        local name = w.workspace and w.workspace.name
        if w.workspace and w.workspace.id == ws.id and name == ws.name then
            table.insert(visible, w)
        elseif name == stash then
            table.insert(hidden, w)
        end
    end

    if #visible > 0 then
        for _, w in ipairs(visible) do
            hl.dispatch(hl.dsp.window.move({ window = w, workspace = stash, follow = false }))
        end
    else
        for _, w in ipairs(hidden) do
            hl.dispatch(hl.dsp.window.move({ window = w, workspace = ws.id, follow = false }))
        end
    end
end)

-- Monitors: the Samsung ultrawide is the main one, at 165 Hz.
-- Samsung on the left, LG on the right.
hl.monitor({ output = "DP-3",     mode = "3440x1440@165", position = "0x0"   , scale = 1 })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60",  position = "3440x0", scale = 1 })

-- Primary for X11/Proton games (fullscreen games use its resolution),
-- and focus it at login.
hl.on("hyprland.start", function()
    hl.exec_cmd("sleep 1 && xrandr --output DP-3 --primary")
    hl.exec_cmd("hyprctl dispatch focusmonitor DP-3")
end)

-- Keyboard: Polish (programmer's) + Russian, toggle with ALT + SHIFT
hl.config({
    input = {
        kb_layout  = "pl,ru",
        kb_variant = ",",
        kb_options = "grp:alt_shift_toggle",
    },
})
