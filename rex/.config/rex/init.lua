-- Rex configuration: tmux-like shortcuts.
-- Validate with:  rex config check
-- Apply with:     rex config reload
-- List available client actions:  rex -C <client-label> actions

-- Splits (tmux '"' and '%')
rex.bind("cmd+\\", "pane.split", { direction = "right" })
rex.bind("cmd+-", "pane.split", { direction = "down" })

-- Zoom pane (tmux prefix z)
rex.bind("cmd+z", "pane.zoom")

-- Resize panes (tmux prefix + arrows)
rex.bind("ctrl+alt+left",  "pane.resize", { direction = "left" })
rex.bind("ctrl+alt+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+alt+up",    "pane.resize", { direction = "up" })
rex.bind("ctrl+alt+down",  "pane.resize", { direction = "down" })
rex.bind("ctrl+alt+shift+left", "pane.resize", { direction = "left", amount = 15 })

-- hjkl pane navigation (tmux h/j/k/l)
-- If "pane.focus" is not the right action name, check: rex -C <client-label> actions
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- Tabs (tmux 'c' new-window, numbered access)
rex.bind("cmd+t", "client.tab.new")
rex.bind("cmd+1", "client.tab.goto", { index = 1 })
rex.bind("cmd+2", "client.tab.goto", { index = 2 })
rex.bind("cmd+3", "client.tab.goto", { index = 3 })

-- tmux-style leader (ctrl+b) sequences.
-- Keys are matched on the UNSHIFTED key: % is shift+5, so bind "5"; " is shift+', so bind '.
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>5", "pane.split", { direction = "right" })  -- tmux % (matched on unshifted key "5")
rex.bind("ctrl+b>'", "pane.split", { direction = "down" })   -- tmux " (matched on unshifted key ')
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>s", "session_picker")
-- send a literal ctrl+b to the terminal (e.g. for programs that use it)
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- fzf-style session picker: built-in "Change Session…" picker
rex.bind("ctrl+s", "session.switch")

-- cmd+l clears the screen (sends ctrl+l to the terminal)
rex.bind("cmd+l", "pane.send_key", { key = "ctrl+l" })

-- Custom fuzzy session picker in the command palette (alternative to ctrl+s).
-- Lists sessions via the CLI and filters them in the palette.
rex.action{
  name  = "session_picker",
  title = "Switch Session (fuzzy)…",
  run   = function(ctx, args)
    local r, err = rex.exec(
      { "sh", "-c", "rex ls --json | jq -r '.sessions[] | \\(.session_id)\\t\\(.label // .session_id)'" },
      { timeout = 10 })
    if r == nil then error(err, 0) end
    if not r.ok then error(r.stderr, 0) end

    local items = {}
    for line in r.stdout:gmatch("[^\n]+") do
      local id, label = line:match("^(.-)\t(.*)$")
      if id then
        table.insert(items, { id = id, title = label, icon = "terminal" })
      end
    end

    local choice = rex.ui.pick{
      title       = "Switch session",
      placeholder = "Filter sessions…",
      items       = items,
    }
    if choice == nil then return end

    -- Switch via the client; arg name per `rex -C <client-label> actions` (session.switch row)
    rex.client.queue("session.switch", { session = choice })
  end,
}
rex.bind("ctrl+shift+s", "session_picker")
