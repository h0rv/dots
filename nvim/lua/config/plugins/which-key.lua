require("which-key").setup({
    spec = {
        { "<leader>f", group = "Find" },
        { "<leader>b", group = "Buffer" },
        { "<leader>g", group = "Git" },
        { "<leader>q", group = "Session" },
        { "<leader>d", group = "Diagnostics" },
        { "<leader>r", group = "Refactor" },
        { "<leader>c", group = "Code" },
        { "<leader>j", group = "Jupyter" },
    },
})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ClojureWhichKey", { clear = true }),
    pattern = "clojure",
    callback = function(args)
        require("which-key").add({
            { "<leader>c", group = "Clojure / jank", buffer = args.buf, mode = { "n", "x" } },
            { "<leader>cc", group = "REPL connection", buffer = args.buf },
            { "<leader>ce", group = "Evaluate", buffer = args.buf, mode = { "n", "x" } },
            { "<leader>cl", group = "REPL output", buffer = args.buf },
            {
                "<leader>cp",
                buffer = args.buf,
                desc = function()
                    return "Parinfer: " .. (vim.g.parinfer_enabled == 0 and "off" or "on") .. " (toggle)"
                end,
            },
        })
    end,
})
