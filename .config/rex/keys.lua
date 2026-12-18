---@diagnostic disable: undefined-global, undefined-field

local prefix = "ctrl+q"

-- Prefix Sequence
rex.bind(prefix .. ">x", "pane.close")
rex.bind(prefix .. ">z", "pane.zoom")
rex.bind(prefix .. ">-", "pane.split", { direction = "down" })
rex.bind(prefix .. ">shift+\\", "pane.split", { direction = "right" })
rex.bind(prefix .. ">\\", "pane.split", { direction = "right" })
rex.bind(prefix .. ">[", "pane.copy_mode.enter")

-- focus panes through Neovim and Rex (smart-splits-backend-rex)
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("ctrl+" .. key, "smart_splits_focus", { direction = direction, key = "ctrl+" .. key })
	rex.bind("ctrl+alt+" .. key, "smart_splits_resize", { direction = direction, key = "ctrl+alt+" .. key })
end

-- focus panes
rex.bind(prefix .. ">h", "pane.focus.left")
rex.bind(prefix .. ">j", "pane.focus.down")
rex.bind(prefix .. ">k", "pane.focus.up")
rex.bind(prefix .. ">l", "pane.focus.right")

-- move panes
rex.bind(prefix .. ">shift+h", "pane.move.left")
rex.bind(prefix .. ">shift+j", "pane.move.down")
rex.bind(prefix .. ">shift+k", "pane.move.up")
rex.bind(prefix .. ">shift+l", "pane.move.right")

-- Resize Mode
rex.mode("resize", { exclusive = true })
rex.bind(prefix .. ">r", "client.mode.enter", { name = "resize" })
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("resize/" .. key, "pane.resize", { direction = dir })
	rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 10 })
end
rex.bind("resize/enter", "client.mode.exit")

-- rename
rex.bind(prefix .. ">s", "session.rename")

-- custom actions
rex.bind(prefix .. ">p", "amber")
rex.bind("cmd+g", "lazygit_popup")
rex.bind("cmd+e", "nvim_sidebar")
rex.bind("cmd+l", "leaf_toggle", {})
rex.bind("cmd+shift+r", "leaf_toggle", { command = "pr" })
rex.bind("cmd+shift+b", "leaf_toggle", { command = "browser" })

-- rex-workspaces
rex.bind(prefix .. ">o", "workspaces_open_repo")
rex.bind(prefix .. ">w", "workspaces_open")
rex.bind(prefix .. ">shift+w", "workspaces_finish")

-- rex-fzf-links
rex.bind(prefix .. ">space", "pick_link")
rex.bind(prefix .. ">u", "open_last_link")
