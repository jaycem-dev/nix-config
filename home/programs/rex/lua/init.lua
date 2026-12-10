-- Shared by sessionizer (creates the window) and toggle_app (finds
-- the marker block): label of the window whose first block carries
-- the sessionizer project-root marker.
SESSIONIZER_TERMINAL_WINDOW = "terminal"

require("hosts")
require("toggle_app")
require("sessionizer")

-- builtin
rex.bind("ctrl+shift+left", "client.tab.previous")
rex.bind("ctrl+shift+right", "client.tab.next")
rex.bind("ctrl+shift+up", "session.previous")
rex.bind("ctrl+shift+down", "session.next")
rex.bind("ctrl+shift+x", "session.close")
rex.bind("ctrl+shift+s", "session.new")
rex.bind("ctrl+shift+r", "session.rename")
-- custom
rex.bind("ctrl+shift+k", "sessionizer")
rex.bind("ctrl+shift+n", "toggle_app", { app = "nvim" })
rex.bind("ctrl+shift+a", "toggle_app", { app = "opencode" })
rex.bind("ctrl+shift+g", "toggle_app", { app = "lazygit" })

for index = 1, 9 do
    rex.bind("ctrl+" .. index, "client.tab.goto", { index = index })
end
