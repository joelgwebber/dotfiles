-- Rex config (macOS client). Managed by chezmoi: edit
-- ~/dotfiles/home/dot_config/rex/init.lua, then `chezmoi apply` and
-- `rex config reload`. Rex does not watch this file.
--
-- Goal (yak dots-c294): vim-style HJKL aliases so navigation stays on the home
-- row. These ADD to Rex's defaults; the arrow-key bindings keep working.
--
-- Precedence is client defaults < this file < shortcuts set in the app, so a
-- key recorded in Settings > Shortcuts silently beats anything here.
-- Debug with `rex config check`, then `rex keymap`.
--
-- Rex's defaults, for reference (mac-actions reference in the Rex docs):
--   pane focus  alt+cmd+arrows          pane move  alt+shift+cmd+arrows
--   pane split  shift+cmd+arrows (cmd+d right, shift+cmd+d down, cmd+enter auto)
--   tab move    ctrl+shift+up/down      tab next/prev  ctrl+tab, ctrl+shift+tab
--
-- Why these chords: plain ctrl+hjkl and alt+hjkl belong to vim and readline
-- inside panes; cmd+h is macOS Hide. ctrl+cmd+hjkl has no macOS or Rex default.
-- The pane family stacks modifiers on ctrl+cmd: +shift moves, +alt splits.
-- (shift+cmd+hjkl, Rex's split modifier, is taken: shift+cmd+j/k switch tabs.)

local dir = { h = "left", j = "down", k = "up", l = "right" }

for key, d in pairs(dir) do
  -- Pane focus: ctrl+cmd+h/j/k/l
  rex.bind("ctrl+cmd+" .. key, "pane.focus." .. d)
  -- Pane move: ctrl+shift+cmd+h/j/k/l
  rex.bind("ctrl+shift+cmd+" .. key, "pane.move." .. d)
  -- Pane split: ctrl+alt+cmd+h/j/k/l (cmd+d and shift+cmd+d still do right/down)
  rex.bind("ctrl+alt+cmd+" .. key, "pane.split." .. d)
end

-- Tabs are a vertical list, so j/k is the axis.
-- Move the tab (alias of ctrl+shift+down/up).
rex.bind("ctrl+shift+j", "client.tab.move.forward")
rex.bind("ctrl+shift+k", "client.tab.move.backward")
-- Switch tab, pairing with the default shift+cmd+] / shift+cmd+[.
rex.bind("shift+cmd+j", "client.tab.next")
rex.bind("shift+cmd+k", "client.tab.previous")
