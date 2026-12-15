---@diagnostic disable: undefined-global

-- Resize Mode --
rex.mode("resize", { exclusive = true })
rex.bind("ctrl+q>r", "client.mode.enter", { name = "resize" })
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("resize/" .. key, "pane.resize", { direction = dir })
	rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 10 })
end
rex.bind("resize/enter", "client.mode.exit")

-- ctrl+q Prefix Sequence
rex.bind("ctrl+q>x", "pane.close")
rex.bind("ctrl+q>z", "pane.zoom")
rex.bind("ctrl+q>-", "pane.split", { direction = "down" })
rex.bind("ctrl+q>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+q>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+q>[", "pane.copy_mode.enter")
rex.bind("ctrl+q>space", "pick_link")
rex.bind("ctrl+q>u", "open_last_link")

-- focus panes through Neovim and Rex (smart-splits-backend-rex)
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("ctrl+" .. key, "smart_splits_focus", { direction = direction, key = "ctrl+" .. key })
	rex.bind("ctrl+alt+" .. key, "smart_splits_resize", { direction = direction, key = "ctrl+alt+" .. key })
end

-- focus panes
rex.bind("ctrl+q>h", "pane.focus.left")
rex.bind("ctrl+q>j", "pane.focus.down")
rex.bind("ctrl+q>k", "pane.focus.up")
rex.bind("ctrl+q>l", "pane.focus.right")

-- move panes (prefix+shift+hjkl)
rex.bind("ctrl+q>shift+h", "pane.move.left")
rex.bind("ctrl+q>shift+j", "pane.move.down")
rex.bind("ctrl+q>shift+k", "pane.move.up")
rex.bind("ctrl+q>shift+l", "pane.move.right")

-- rename
rex.bind("ctrl+q>s", "session.rename")

-- custom actions
rex.bind("ctrl+q>o", "gwq_open")
rex.bind("ctrl+q>p", "amber")
rex.bind("cmd+g", "lazygit_popup")
