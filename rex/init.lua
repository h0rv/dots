-- Rex config. Reload after editing: rex config reload
--
--   ctrl+h/j/k/l    panes (seamless with nvim splits)
--   cmd+shift+h/l   tabs     (cmd+1..9 jumps, Rex default)
--   cmd+shift+j/k   sessions
--
-- Nothing on alt: AeroSpace owns it.

local terminal = "com.superlogical.terminal"

-- Programs that handle ctrl+hjkl themselves (same list as tmux's is_vim).
local function is_vim(block_id)
  if not block_id then return false end
  local p = rex.block.call(terminal, "process", { block_id = block_id })
  local fg = p and p.foreground
  if not fg then return false end
  local name = (fg.argv0 or fg.name or ""):match("([^/]+)$") or ""
  return name:match("^g?n?vim?x?$") ~= nil
      or name:match("^g?view$") ~= nil
      or name == "fzf"
end

local function smart_nav(direction)
  return function(ctx, ev)
    if is_vim(ctx.block_id) then
      return false -- nvim moves between its splits, then calls back into Rex at the edge
    end
    rex.session.focus_direction{ direction = direction }
    return true
  end
end

rex.bind("ctrl+h", smart_nav("left"))
rex.bind("ctrl+j", smart_nav("down"))
rex.bind("ctrl+k", smart_nav("up"))
rex.bind("ctrl+l", smart_nav("right"))

rex.bind("cmd+shift+h", "client.tab.previous")
rex.bind("cmd+shift+l", "client.tab.next")
rex.bind("cmd+shift+k", "session.previous")
rex.bind("cmd+shift+j", "session.next")
