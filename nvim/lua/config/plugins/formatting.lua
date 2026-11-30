local function format_clojure(bufnr)
    local root = vim.fs.root(bufnr, "mise.toml")
    if not root then return end
    local view = vim.fn.winsaveview()
    local input = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n") .. "\n"
    local result = vim.system({ "mise", "exec", "--", "cljfmt", "fix", "-" }, {
        cwd = root, stdin = input, text = true,
    }):wait(3000)
    if result.code ~= 0 then
        vim.notify(result.stderr or "cljfmt failed; buffer left unchanged", vim.log.levels.ERROR)
        return
    end
    if result.stdout ~= input then
        local lines = vim.split(result.stdout:gsub("\n$", ""), "\n", { plain = true })
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
        vim.fn.winrestview(view)
    end
end

vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = { "*.jank", "*.clj", "*.cljc", "*.cljs" },
    callback = function(args) format_clojure(args.buf) end,
})
vim.api.nvim_create_autocmd("FileType", {
    pattern = "clojure",
    callback = function(args)
        vim.keymap.set("n", "<leader>cf", function() format_clojure(args.buf) end,
            { buffer = args.buf, desc = "Format Clojure" })
    end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.py",
    callback = function(args)
        local file = vim.api.nvim_buf_get_name(args.buf)
        if file:find("/%.venv/") then
            return
        end

        -- Only format if ruff is actually attached to this buffer
        local clients = vim.lsp.get_clients({ bufnr = args.buf, name = "ruff" })
        if #clients == 0 then return end

        vim.lsp.buf.format({
            bufnr = args.buf,
            timeout_ms = 2000,
            filter = function(c)
                return c.name == "ruff"
            end,
        })
    end,
})
