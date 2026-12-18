---@diagnostic disable: undefined-global, undefined-field

local leader = "ctrl+q"

-- Leader Sequence
rex.bind(leader .. ">x", "pane.close")
rex.bind(leader .. ">z", "pane.zoom")
rex.bind(leader .. ">-", "pane.split", { direction = "down" })
rex.bind(leader .. ">shift+\\", "pane.split", { direction = "right" })
rex.bind(leader .. ">\\", "pane.split", { direction = "right" })
rex.bind(leader .. ">[", "pane.copy_mode.enter")

-- focus panes through Neovim and Rex (smart-splits-backend-rex)
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("ctrl+" .. key, "smart_splits_focus", { direction = direction, key = "ctrl+" .. key })
	rex.bind("ctrl+alt+" .. key, "smart_splits_resize", { direction = direction, key = "ctrl+alt+" .. key })
end

-- focus panes
rex.bind(leader .. ">h", "pane.focus.left")
rex.bind(leader .. ">j", "pane.focus.down")
rex.bind(leader .. ">k", "pane.focus.up")
rex.bind(leader .. ">l", "pane.focus.right")

-- move panes
rex.bind(leader .. ">shift+h", "pane.move.left")
rex.bind(leader .. ">shift+j", "pane.move.down")
rex.bind(leader .. ">shift+k", "pane.move.up")
rex.bind(leader .. ">shift+l", "pane.move.right")

-- Resize Mode
rex.mode("resize", { exclusive = true })
rex.bind(leader .. ">r", "client.mode.enter", { name = "resize" })
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("resize/" .. key, "pane.resize", { direction = dir })
	rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 10 })
end
rex.bind("resize/enter", "client.mode.exit")

-- rename
rex.bind(leader .. ">s", "session.rename")

-- custom actions
rex.bind(leader .. ">p", "amber")
rex.bind("cmd+g", "lazygit_popup")
rex.bind("cmd+e", "nvim_sidebar")
rex.bind("cmd+i", "leaf_sidebar", {})
rex.bind("cmd+o", "leaf_sidebar", { command = "pr" })
rex.bind("cmd+b", "leaf_sidebar", { command = "browser" })

-- rex-workspaces
rex.bind(leader .. ">o", "workspaces_open_repo")
rex.bind(leader .. ">w", "workspaces_open")
rex.bind(leader .. ">shift+w", "workspaces_finish")

-- rex-fzf-links
rex.bind(leader .. ">space", "pick_link")
rex.bind(leader .. ">u", "open_last_link")
