-- gruvbox-material reads &background, so light mode gives the light variant.
require("gruvbox-material").setup({
    contrast = "medium", -- "hard", "medium", "soft"
})
vim.cmd.colorscheme("gruvbox-material")
