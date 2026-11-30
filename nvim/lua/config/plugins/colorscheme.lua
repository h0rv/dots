-- The colorscheme comes from the active dots theme (~/.dots/themes/current),
-- set with `theme <name>`. Each theme has its own nvim.lua.
-- Running nvims are repainted by the switcher calling DotsThemeReload().

local themes_dir = vim.fn.fnamemodify(vim.fn.resolve(vim.fn.stdpath("config")), ":h") .. "/themes"

function _G.DotsThemeReload()
    local file = themes_dir .. "/current/nvim.lua"
    if vim.uv.fs_stat(file) == nil then
        file = themes_dir .. "/gruvbox-material/nvim.lua"
    end
    vim.cmd("hi clear")
    dofile(file)
end

DotsThemeReload()

-- Follow the macOS system appearance. Themes with a light variant repaint;
-- dark-only themes (nordic) set background back to dark themselves.
require("auto-dark-mode").setup({
    update_interval = 3000,
    set_dark_mode = function()
        vim.o.background = "dark"
        DotsThemeReload()
    end,
    set_light_mode = function()
        vim.o.background = "light"
        DotsThemeReload()
    end,
})
