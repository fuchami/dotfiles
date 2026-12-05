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
rex.bind("ctrl+q>g", "pane.go_to")

-- focus panes (herdrのprefix+hjklの名残)
rex.bind("ctrl+q>h", "pane.focus.left")
rex.bind("ctrl+q>j", "pane.focus.down")
rex.bind("ctrl+q>k", "pane.focus.up")
rex.bind("ctrl+q>l", "pane.focus.right")

-- rename
rex.bind("ctrl+q>shift+t", "client.tab.rename")
rex.bind("ctrl+q>shift+p", "pane.rename")
rex.bind("ctrl+q>shift+w", "session.rename")

-- custom actions
rex.bind("ctrl+q>shift+o", "gwq_open")
rex.bind("cmd+g", "lazygit_popup")
