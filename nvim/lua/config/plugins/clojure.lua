-- jank speaks nREPL, so use Conjure's existing Clojure client.
-- Start the project's REPL (for example, `mise run repl`), then Conjure finds .nrepl-port.
vim.g["conjure#filetypes"] = { "clojure" }
vim.g["conjure#client_on_load"] = true
-- Keep the everyday jank commands together; omit unsupported CIDER actions.
local mappings = {
    prefix = "<leader>c",
    enable_defaults = false,
    eval_current_form = "ee",
    eval_root_form = "er",
    eval_file = "ef",
    eval_buf = "eb",
    eval_word = "ew",
    eval_visual = "ev",
    eval_motion = "em",
    eval_previous = "ep",
    doc_word = "h",
    log_toggle = false,
    log_split = false,
    log_vsplit = false,
    log_close_visible = "lq",
    log_reset_soft = "lc",
}
for name, key in pairs(mappings) do vim.g["conjure#mapping#" .. name] = key end
vim.g["conjure#client#clojure#nrepl#mapping#connect_port_file"] = "cf"
vim.g["conjure#client#clojure#nrepl#mapping#disconnect"] = "cd"
vim.g["conjure#client#clojure#nrepl#connection#auto_repl#enabled"] = false
vim.g["conjure#client#clojure#nrepl#eval#auto_require"] = false
vim.g["conjure#client#clojure#nrepl#eval#pretty_print"] = false
vim.g["conjure#client#clojure#nrepl#eval#raw_out"] = true
vim.g["conjure#log#treesitter"] = false
vim.g["conjure#log#hud#enabled"] = false
vim.g["conjure#log#botright"] = false
vim.g["conjure#log#split#height"] = 0.25
vim.g["conjure#log#jump_to_latest#enabled"] = true
vim.g["conjure#log#jump_to_latest#cursor_scroll_position"] = "last"
vim.g["conjure#eval#inline_results"] = false

local function open_output(direction)
    local log = require("conjure.log")
    local below, right = vim.o.splitbelow, vim.o.splitright
    local source
    local ok, err = pcall(function()
        log["close-visible"]()
        source = vim.api.nvim_get_current_win()
        vim.o.splitbelow = direction == "below"
        vim.o.splitright = direction == "right"
        if direction == "left" or direction == "right" then log.vsplit() else log.split() end
    end)
    vim.o.splitbelow, vim.o.splitright = below, right
    if source and vim.api.nvim_win_is_valid(source) then vim.api.nvim_set_current_win(source) end
    if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
end

local function toggle_output()
    local log = require("conjure.log")
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if log["log-buf?"](vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))) then
            log["close-visible"]()
            return
        end
    end
    open_output("below")
end

local group = vim.api.nvim_create_augroup("JankConjure", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "clojure",
    callback = function(args)
        vim.keymap.set("n", "<leader>clt", toggle_output,
            { buffer = args.buf, desc = "Toggle REPL output (below)" })
        for key, direction in pairs({ h = "left", j = "below", k = "above", l = "right" }) do
            vim.keymap.set("n", "<leader>cl" .. key, function() open_output(direction) end,
                { buffer = args.buf, desc = "REPL output " .. direction })
        end
    end,
})

-- Preserve save-to-evaluate without owning jobs, sockets or output buffers.
vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = "*.jank",
    callback = function(args)
        if not vim.fs.root(args.buf, "project.clj") then return end
        if require("conjure.client.clojure.nrepl.server")["connected?"]() then
            vim.api.nvim_buf_call(args.buf, function() vim.cmd("ConjureEvalFile") end)
        end
    end,
})
