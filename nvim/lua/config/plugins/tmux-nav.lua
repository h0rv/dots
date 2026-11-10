-- Ctrl+h/j/k/l moves between nvim splits, and past the edge into the
-- surrounding multiplexer pane: tmux when inside tmux, Rex when inside Rex.

local keys = { h = "left", j = "down", k = "up", l = "right" }

if vim.env.TMUX then
    local nav = require("nvim-tmux-navigation")
    nav.setup({ disable_when_zoomed = true })
    vim.keymap.set("n", "<C-h>", nav.NvimTmuxNavigateLeft, { desc = "Navigate left" })
    vim.keymap.set("n", "<C-j>", nav.NvimTmuxNavigateDown, { desc = "Navigate down" })
    vim.keymap.set("n", "<C-k>", nav.NvimTmuxNavigateUp, { desc = "Navigate up" })
    vim.keymap.set("n", "<C-l>", nav.NvimTmuxNavigateRight, { desc = "Navigate right" })
    return
end

for key, direction in pairs(keys) do
    vim.keymap.set("n", "<C-" .. key .. ">", function()
        local before = vim.api.nvim_get_current_win()
        vim.cmd("wincmd " .. key)
        if vim.api.nvim_get_current_win() == before and vim.env.REX_SESSION then
            vim.system({
                "rex", "api", "call", "-s", vim.env.REX_SESSION, "session.focus_direction",
                vim.json.encode({ direction = direction }),
            })
        end
    end, { desc = "Navigate " .. direction })
end
