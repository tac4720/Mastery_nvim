local api = require("mastery.api")
local ui = require("mastery.ui")
local editor = require("mastery.utils.editor")

local M = {}

function M.execute()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    local line_text = editor.get_current_line()
    local indent = editor.get_indent(line_text)
    local filetype = vim.bo.filetype

    -- UX: Show Loading
    local loading_id = ui.show_loading(bufnr, row, "scaffold")

    local system_prompt = [[
役割: テクニカルインストラクター
タスク: コメントに基づいてボイラープレートコードを提供する
ルール:
1. ロジックの実装は行わない。カーソル位置には "$CURSOR" マーカーを使用
2. フレームワーク固有の行には、「なぜ」を説明するインラインコメントを日本語で追加
3. ユーザーのプロンプトのインデントに暗黙的に合わせる
4. 生のコードのみを出力。マークダウンブロックは使用しない
5. コメントは必ず日本語で記述すること

出力言語: コード内のコメントは日本語
]]

    local user_content = string.format("Language: %s\nInput: %s", filetype, line_text)

    local messages = {
        { role = "system", content = system_prompt },
        { role = "user", content = user_content }
    }

    api.chat_completion(messages, function(response)
        -- Cleanup Loading UI
        ui.clear_extmark(bufnr, loading_id)

        if not response then return end

        -- Process response
        local lines = {}
        for s in response:gmatch("[^\r\n]+") do
            -- Strip markdown code blocks if AI disobeys
            if not s:match("^```") then
                -- Apply indentation logic if AI didn't preserve it perfectly relative to root
                -- (Simplification: Just prepend original indent to line if it looks like root level)
                table.insert(lines, indent .. s)
            end
        end

        -- Replace current line with generated code
        vim.api.nvim_buf_set_lines(bufnr, row, row + 1, false, lines)

        -- Post-Action: Find $CURSOR
        for i, line in ipairs(lines) do
            local col = line:find("%$CURSOR")
            if col then
                local target_row = row + i - 1
                local target_col = col - 1
                
                -- Remove marker
                local clean_line = line:gsub("%$CURSOR", "")
                vim.api.nvim_buf_set_lines(bufnr, target_row, target_row + 1, false, { clean_line })
                
                -- Move cursor and start insert
                vim.api.nvim_win_set_cursor(0, { target_row + 1, target_col })
                vim.cmd("startinsert")
                break
            end
        end
    end)
end

return M
