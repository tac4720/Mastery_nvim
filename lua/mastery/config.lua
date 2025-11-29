local M = {}

-- Default configuration
local defaults = {
    api_key = os.getenv("OPENAI_API_KEY"), -- Fallback to env variable
    model = "gpt-4o-mini", -- Fast and capable
    default_keymaps = true,
    mentor_enabled = true,
    ui = {
        scaffold_icon = "",
        mentor_icon = "",
        wisdom_border = "single",
    }
}

M.options = {}

function M.setup(user_opts)
    M.options = vim.tbl_deep_extend("force", defaults, user_opts or {})
    
    if not M.options.api_key then
        vim.notify("Mastery.nvim: OpenAI API Key is missing. Please set it in setup() or OPENAI_API_KEY env.", vim.log.levels.WARN)
    end
end

return M
