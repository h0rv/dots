local M = {}

function M.init()
    vim.g.parinfer_enabled = 1
    vim.g.parinfer_mode = "smart"
    vim.g.parinfer_force_balance = 0

    vim.api.nvim_create_autocmd("PackChanged", {
        group = vim.api.nvim_create_augroup("ParinferBuild", { clear = true }),
        callback = function(ev)
            local data = ev.data or {}
            if not data.spec or data.spec.name ~= "parinfer-rust"
                or (data.kind ~= "install" and data.kind ~= "update") then
                return
            end
            local cargo = vim.fn.exepath("cargo")
            if cargo == "" then cargo = vim.fn.expand("~/.cargo/bin/cargo") end
            if vim.fn.executable(cargo) == 0 then
                vim.g.parinfer_enabled = 0
                vim.notify("Parinfer needs Cargo to build its native library", vim.log.levels.ERROR)
                return
            end
            local separator = vim.fn.has("win32") == 1 and ";" or ":"
            local result = vim.system({ cargo, "build", "--release", "--locked" }, {
                cwd = data.path,
                env = { PATH = vim.fs.dirname(cargo) .. separator .. (vim.env.PATH or "") },
                text = true,
            }):wait(120000)
            if result.code ~= 0 then
                vim.g.parinfer_enabled = 0
                vim.notify("Parinfer build failed: " .. (result.stderr or "unknown error"), vim.log.levels.ERROR)
            end
        end,
    })
    -- vim.pack loads Vimscript plugins after init.lua. Apply this after each load.
    vim.api.nvim_create_autocmd("SourcePost", {
        group = vim.api.nvim_create_augroup("ParinferLoad", { clear = true }),
        pattern = "*/parinfer-rust/plugin/parinfer.vim",
        callback = M.setup,
    })
end

function M.setup()
    -- Keep the plugin's script-local handlers, but limit attachment to Clojure.
    for _, autocmd in ipairs(vim.api.nvim_get_autocmds({ group = "Parinfer", event = "FileType" })) do
        if autocmd.pattern ~= "clojure" then
            vim.api.nvim_clear_autocmds({ group = "Parinfer", event = "FileType", pattern = autocmd.pattern })
        end
    end

    local function toggle()
        vim.cmd(vim.g.parinfer_enabled == 0 and "ParinferOn" or "ParinferOff")
        if vim.g.parinfer_enabled ~= 0 then
            -- Re-enter in paren mode so edits made while disabled keep their structure.
            vim.api.nvim_exec_autocmds("BufEnter", { group = "Parinfer", buffer = 0 })
        end
        vim.notify("Parinfer " .. (vim.g.parinfer_enabled == 0 and "disabled" or "enabled (smart mode)"))
    end
    vim.api.nvim_create_user_command("ParinferToggle", toggle, { force = true, desc = "Toggle Parinfer for Clojure buffers" })

    local function configure_buffer(buf)
        local name = vim.fs.basename(vim.api.nvim_buf_get_name(buf))
        local is_log = name:match("^conjure%-log%-") ~= nil
        if vim.bo[buf].filetype ~= "clojure" or vim.bo[buf].buftype ~= "" or is_log then
            vim.api.nvim_clear_autocmds({ group = "Parinfer", buffer = buf })
            if vim.b[buf].parinfer_toggle_mapped then
                pcall(vim.keymap.del, "n", "<leader>cp", { buffer = buf })
                vim.b[buf].parinfer_toggle_mapped = nil
            end
            return
        end
        vim.keymap.set("n", "<leader>cp", toggle, { buffer = buf, desc = "Toggle Parinfer" })
        vim.b[buf].parinfer_toggle_mapped = true
    end
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("ParinferConfig", { clear = true }),
        callback = function(ev) configure_buffer(ev.buf) end,
    })
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do configure_buffer(buf) end
end

return M
