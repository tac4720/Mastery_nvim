local config = require("mastery.config")

-- Check for plenary.nvim dependency
local has_plenary, curl = pcall(require, "plenary.curl")
if not has_plenary then
    vim.notify(
        "Mastery.nvim: plenary.nvim is required but not installed.\n" ..
        "Please install it using your plugin manager.",
        vim.log.levels.ERROR
    )
    return {}
end

local M = {}

--- Call OpenAI Chat Completions API
--- @param messages table The conversation history
--- @param callback function(text: string|nil) The callback function to handle the response
function M.chat_completion(messages, callback)
    if not config.options.api_key then
        vim.notify("Mastery.nvim: API Key not configured", vim.log.levels.ERROR)
        return
    end

    local url = "https://api.openai.com/v1/chat/completions"
    
    local payload = {
        model = config.options.model,
        messages = messages,
        temperature = 0.3,
        max_tokens = 1000,
    }

    -- Non-blocking curl request
    curl.post(url, {
        headers = {
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. config.options.api_key,
        },
        body = vim.fn.json_encode(payload),
        callback = vim.schedule_wrap(function(response)
            if response.status ~= 200 then
                vim.notify("Mastery.nvim API Error: " .. response.status, vim.log.levels.ERROR)
                callback(nil)
                return
            end

            local success, decoded = pcall(vim.fn.json_decode, response.body)
            if not success then
                vim.notify("Mastery.nvim: Failed to decode JSON", vim.log.levels.ERROR)
                callback(nil)
                return
            end

            local content = decoded.choices[1].message.content
            callback(content)
        end),
    })
end

return M
