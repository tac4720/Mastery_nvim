local config = require("mastery.config")
local M = {}

local ns_id = vim.api.nvim_create_namespace("MasteryNvim")

-- 3.1 Loading State
function M.show_loading(bufnr, line, mode)
    local icon = mode == "scaffold" and config.options.ui.scaffold_icon or "..."
    local text = string.format(" %s Thinking...", icon)
    
    local opts = {
        virt_text = {{ text, "Comment" }},
        virt_text_pos = "eol",
        hl_mode = "combine",
    }
    
    -- Return the extmark id so we can delete it later
    return vim.api.nvim_buf_set_extmark(bufnr, ns_id, line, 0, opts)
end

function M.clear_extmark(bufnr, id)
    if id then
        vim.api.nvim_buf_del_extmark(bufnr, ns_id, id)
    end
end

-- Mentor UI
function M.show_mentor_hint(bufnr, line, message)
    local icon = config.options.ui.mentor_icon
    local text = string.format(" %s Mentor: %s", icon, message)

    -- Display Virtual Text
    vim.api.nvim_buf_set_extmark(bufnr, ns_id, line, 0, {
        virt_text = {{ text, "DiagnosticInfo" }}, -- or "Comment"
        virt_text_pos = "eol",
    })

    -- 3.2 Auto-dismiss logic for Mentor
    local group = vim.api.nvim_create_augroup("MasteryMentorDismiss_" .. line, { clear = true })
    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter" }, {
        group = group,
        buffer = bufnr,
        once = true, -- Fire once then self-destruct
        callback = function()
            vim.api.nvim_buf_clear_namespace(bufnr, ns_id, line, line + 1)
        end
    })
end

-- Wisdom UI
function M.show_wisdom_window(title, content)
    local buf = vim.api.nvim_create_buf(false, true)
    local lines = {}
    
    -- Format content
    table.insert(lines, "# " .. title)
    table.insert(lines, "")
    for line in content:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end
    
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    -- Markdown highlighting
    vim.bo[buf].filetype = 'markdown'

    -- Calculate size
    local width = math.min(80, vim.o.columns - 4)
    local height = math.min(#lines + 2, 20)

    local win_opts = {
        relative = "cursor",
        row = 1,
        col = 0,
        width = width,
        height = height,
        style = "minimal",
        border = config.options.ui.wisdom_border,
    }

    local win = vim.api.nvim_open_win(buf, false, win_opts)
    vim.wo[win].winblend = 15 -- Transparency

    -- 3.2 Auto-dismiss for Wisdom
    local group = vim.api.nvim_create_augroup("MasteryWisdomDismiss", { clear = true })
    vim.api.nvim_create_autocmd("CursorMoved", {
        group = group,
        once = true,
        callback = function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
        end
    })
end

return M
