-- Shared by sessionizer (creates the window) and toggle_app (finds
-- the marker block): label of the window whose first block carries
-- the sessionizer project-root marker.
SESSIONIZER_TERMINAL_WINDOW = "terminal"

require("hosts")
require("toggle_app")
require("sessionizer")

-- Resume Neovim with the session saved by nvim-osc7577.
-- `-S` runs the file as a script, so only trust session files in its directory.
rex.set("resume.trust.nvim", {
    command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/osc7577") },
    flags = { ["-S"] = { "drop", values = 1 } },
})

rex.bind("ctrl+shift+left", "client.tab.previous")
rex.bind("ctrl+shift+right", "client.tab.next")
rex.bind("ctrl+shift+up", "session.previous")
rex.bind("ctrl+shift+down", "session.next")
rex.bind("ctrl+shift+x", "session.close")
rex.bind("ctrl+shift+s", "session.new")
rex.bind("ctrl+shift+r", "session.rename")
rex.bind("ctrl+shift+k", "sessionizer")

rex.bind("ctrl+1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+9", "client.tab.goto", { index = 9 })

rex.bind("ctrl+shift+n", "toggle_app", { app = "nvim" })
rex.bind("ctrl+shift+a", "toggle_app", { app = "opencode" })
rex.bind("ctrl+shift+g", "toggle_app", { app = "lazygit" })
