local api = require("mastery.api")
local ui = require("mastery.ui")
local editor = require("mastery.utils.editor")

local M = {}

function M.execute()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    local word = editor.get_cursor_word()
    local filetype = vim.bo.filetype

    if word == "" then
        vim.notify("Mastery: カーソル下に単語がありません", vim.log.levels.WARN)
        return
    end

    -- UX: Show Loading (reusing scaffold loading for simplicity, or we can make a custom one)
    local loading_id = ui.show_loading(bufnr, row, "scaffold")

    local system_prompt = [[
役割: シニアエンジニア
タスク: カーソル下の関数/ライブラリを説明する
出力形式:
1. 概要: （1行の要約）
2. 落とし穴: （よくある罠を箇条書きで）
簡潔にまとめること。
言語: 日本語
]]
    
    local user_content = string.format("コンテキスト: %s 言語\n対象: %s", filetype, word)

    local messages = {
        { role = "system", content = system_prompt },
        { role = "user", content = user_content }
    }

    api.chat_completion(messages, function(response)
        ui.clear_extmark(bufnr, loading_id)
        if response then
            ui.show_wisdom_window(word, response)
        end
    end)
end

return M
