local M = {}

--- Get indentation string of the current line
function M.get_indent(line_text)
    return line_text:match("^%s*") or ""
end

--- Get text of the current line
function M.get_current_line()
    return vim.api.nvim_get_current_line()
end

--- Get the word under cursor
function M.get_cursor_word()
    return vim.fn.expand("<cword>")
end

--- Get a block of code around the cursor for context
function M.get_context_around_cursor(bufnr, radius)
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    local start_line = math.max(0, row - radius)
    local end_line = math.min(vim.api.nvim_buf_line_count(bufnr), row + radius)
    
    local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, end_line, false)
    return table.concat(lines, "\n")
end

return M
