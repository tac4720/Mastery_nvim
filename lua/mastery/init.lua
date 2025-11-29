local config = require("mastery.config")
local scaffold = require("mastery.modes.scaffold")
local mentor = require("mastery.modes.mentor")
local wisdom = require("mastery.modes.wisdom")

local M = {}

--- Setup function for the plugin
--- @param args table|nil User configuration
function M.setup(args)
    -- Initialize configuration
    config.setup(args)

    -- Create User Commands
    vim.api.nvim_create_user_command("MasteryScaffold", function()
        scaffold.execute()
    end, {})

    vim.api.nvim_create_user_command("MasteryWisdom", function()
        wisdom.execute()
    end, {})

    vim.api.nvim_create_user_command("MasteryMentorToggle", function()
        mentor.toggle()
    end, {})

    -- Setup Keymaps (if defaults are enabled)
    if config.options.default_keymaps then
        vim.keymap.set("n", "<Leader>ms", ":MasteryScaffold<CR>", { desc = "Mastery: Scaffold", silent = true })
        vim.keymap.set("n", "<Leader>mw", ":MasteryWisdom<CR>", { desc = "Mastery: Wisdom", silent = true })
        vim.keymap.set("n", "<Leader>mt", ":MasteryMentorToggle<CR>", { desc = "Mastery: Toggle Mentor", silent = true })
    end

    -- Setup Auto-commands for Mentor Mode (Passive monitoring)
    local group = vim.api.nvim_create_augroup("MasteryMentor", { clear = true })
    
    vim.api.nvim_create_autocmd("InsertLeave", {
        group = group,
        pattern = "*",
        callback = function()
            if config.options.mentor_enabled then
                mentor.on_insert_leave()
            end
        end,
    })
end

return M
