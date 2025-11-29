local api = require("mastery.api")
local ui = require("mastery.ui")
local editor = require("mastery.utils.editor")
local config = require("mastery.config")

local M = {}

function M.toggle()
    config.options.mentor_enabled = not config.options.mentor_enabled
    local status = config.options.mentor_enabled and "有効" or "無効"
    vim.notify("Mastery Mentor: " .. status, vim.log.levels.INFO)
end

function M.on_insert_leave()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    
    -- UX: Background processing (No loading UI for Mentor)

    local code_snippet = editor.get_context_around_cursor(bufnr, 5) -- Analyze +/- 5 lines
    local filetype = vim.bo.filetype

    local system_prompt = [[
役割: 厳格なコードレビュアー
タスク: コードスニペットのバグ、パフォーマンス、安全性の問題を分析する
出力: "ヒント:" で始まる1文
制約: コードが問題ない場合は "null" を返す。コードの修正は行わない。
言語: 日本語
プログラミング言語: ]] .. filetype

    local messages = {
        { role = "system", content = system_prompt },
        { role = "user", content = code_snippet }
    }

    api.chat_completion(messages, function(response)
        if not response then return end
        
        -- Clean response
        local clean_resp = response:gsub("[\r\n]", ""):gsub("^%s*", "")
        
        if clean_resp == "null" or clean_resp == "" then
            return
        end

        -- Filter: Must start with "ヒント:" or "Hint:" or be a relevant warning
        if not clean_resp:match("^ヒント:") and not clean_resp:match("^Hint:") and not clean_resp:match("^Warning:") and not clean_resp:match("^警告:") then
             -- Sometimes AI chats, ignore if not structured correctly to reduce noise
             -- But for now, let's display it if it's short.
        end

        -- Show Virtual Text
        ui.show_mentor_hint(bufnr, row, clean_resp)
    end)
end

return M
