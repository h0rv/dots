require('mini.surround').setup()

local pairs = require('nvim-autopairs')
pairs.setup({
    enabled = function(bufnr) return vim.bo[bufnr].filetype == 'clojure' end,
    map_cr = false, -- Leave Enter and completion behavior alone.
})
-- Parinfer owns bracket balancing; keep autopairs only for strings.
for _, bracket in ipairs({ '(', '[', '{' }) do
    pairs.remove_rule(bracket)
end
-- Apostrophes and backticks introduce quoted Lisp forms, not strings.
for _, quote in ipairs({ "'", '`' }) do
    for _, rule in ipairs(pairs.get_rules(quote)) do
        rule.not_filetypes = { 'clojure' }
    end
end
