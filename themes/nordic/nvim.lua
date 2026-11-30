vim.o.background = "dark"
require("nordic").setup({
    reduced_blue = true,
    bright_border = true,
    italic_comments = true,
    cursorline = { theme = "dark", blend = 0.85, bold_number = true },
})
require("nordic").load()
