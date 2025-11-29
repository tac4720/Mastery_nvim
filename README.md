# Mastery.nvim

AI-powered coding assistant for Neovim that helps you write better code faster.

## Features

Mastery.nvim provides three powerful AI-assisted modes:

### 🏗️ Scaffold Mode
Generate boilerplate code from comments. Write a comment describing what you want, and let AI create the structure for you.

- Generates production-ready code scaffolds
- Preserves indentation automatically
- Places cursor at the optimal position with `$CURSOR` marker
- Language-aware code generation

### 🧙 Mentor Mode
Passive code review that monitors your code as you write and provides hints about potential issues.

- Real-time code analysis
- Detects bugs, performance issues, and safety concerns
- Non-intrusive virtual text hints
- Auto-dismisses after cursor movement

### 📚 Wisdom Mode
Instant documentation lookup for any function or library under your cursor.

- Concise explanations of functions and APIs
- Common pitfalls and gotchas
- Context-aware for your programming language
- Beautiful floating window UI

## Requirements

- Neovim >= 0.8.0
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)
- OpenAI API Key

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "yourusername/mastery.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("mastery").setup({
      api_key = "your-openai-api-key", -- or set OPENAI_API_KEY env variable
      model = "gpt-4o-mini", -- or "gpt-4", "gpt-3.5-turbo"
      default_keymaps = true,
      mentor_enabled = true,
    })
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "yourusername/mastery.nvim",
  requires = { "nvim-lua/plenary.nvim" },
  config = function()
    require("mastery").setup({
      api_key = "your-openai-api-key",
    })
  end
}
```

### Using [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'nvim-lua/plenary.nvim'
Plug 'yourusername/mastery.nvim'

lua << EOF
require("mastery").setup({
  api_key = "your-openai-api-key",
})
EOF
```

## Configuration

### Default Configuration

```lua
require("mastery").setup({
  -- Your OpenAI API key (or set OPENAI_API_KEY environment variable)
  api_key = os.getenv("OPENAI_API_KEY"),

  -- Model to use (gpt-4o-mini is fast and affordable)
  model = "gpt-4o-mini",

  -- Enable default keymaps
  default_keymaps = true,

  -- Enable mentor mode by default
  mentor_enabled = true,

  -- UI customization
  ui = {
    scaffold_icon = "",
    mentor_icon = "",
    wisdom_border = "single", -- "none", "single", "double", "rounded", "solid", "shadow"
  }
})
```

### Setting up API Key

**Option 1: Environment Variable (Recommended)**

```bash
export OPENAI_API_KEY="sk-..."
```

**Option 2: In Configuration**

```lua
require("mastery").setup({
  api_key = "sk-...",
})
```

**Option 3: Using a Secret Manager**

```lua
local function get_api_key()
  -- Read from a file, keychain, or secret manager
  local f = io.open(vim.fn.expand("~/.config/openai/key"), "r")
  if f then
    local key = f:read("*a"):gsub("%s+", "")
    f:close()
    return key
  end
end

require("mastery").setup({
  api_key = get_api_key(),
})
```

## Usage

### Commands

| Command | Description |
|---------|-------------|
| `:MasteryScaffold` | Generate code scaffold from current line comment |
| `:MasteryWisdom` | Show documentation for word under cursor |
| `:MasteryMentorToggle` | Toggle mentor mode on/off |

### Default Keymaps

If `default_keymaps = true`:

| Keymap | Command | Description |
|--------|---------|-------------|
| `<Leader>ms` | `:MasteryScaffold` | Generate code scaffold |
| `<Leader>mw` | `:MasteryWisdom` | Show wisdom for cursor word |
| `<Leader>mt` | `:MasteryMentorToggle` | Toggle mentor mode |

### Custom Keymaps

Disable default keymaps and define your own:

```lua
require("mastery").setup({
  default_keymaps = false,
})

-- Define custom keymaps
vim.keymap.set("n", "<C-g>s", ":MasteryScaffold<CR>", { desc = "AI Scaffold" })
vim.keymap.set("n", "<C-g>w", ":MasteryWisdom<CR>", { desc = "AI Wisdom" })
vim.keymap.set("n", "<C-g>m", ":MasteryMentorToggle<CR>", { desc = "Toggle AI Mentor" })
```

## Examples

### Scaffold Mode Example

1. Write a comment describing what you want:
   ```python
   # Create a function that validates email addresses using regex
   ```

2. Press `<Leader>ms` (or run `:MasteryScaffold`)

3. AI generates the scaffold:
   ```python
   def validate_email(email: str) -> bool:
       """Validate email address using regex pattern."""
       import re
       pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
       $CURSOR
   ```

4. Cursor automatically positioned at `$CURSOR` in insert mode

### Wisdom Mode Example

1. Place cursor on any function or keyword (e.g., `useState`)
2. Press `<Leader>mw` (or run `:MasteryWisdom`)
3. See documentation in a floating window:
   ```
   # useState

   What: React hook for managing local component state

   Trap:
   - Don't call inside loops or conditions
   - State updates are asynchronous
   - Avoid storing derived values - compute them instead
   ```

### Mentor Mode Example

Mentor mode runs automatically in the background when enabled:

1. Write some code
2. Leave insert mode
3. If AI detects an issue, you'll see a hint:
   ```python
   result = data / count  💡 Mentor: Hint: Check for division by zero
   ```

## Troubleshooting

### "API Key is missing" warning

Make sure you've set your OpenAI API key either:
- As an environment variable: `export OPENAI_API_KEY="sk-..."`
- In the setup configuration: `api_key = "sk-..."`

### "plenary.nvim is required" error

Install plenary.nvim using your plugin manager:

```lua
-- For lazy.nvim, add to dependencies:
dependencies = { "nvim-lua/plenary.nvim" }

-- For packer.nvim:
use "nvim-lua/plenary.nvim"
```

### API request fails

- Check your internet connection
- Verify your API key is valid
- Check OpenAI API status: https://status.openai.com
- Review API usage limits on your OpenAI account

### Mentor mode is too noisy

Disable or toggle it:
```lua
require("mastery").setup({
  mentor_enabled = false, -- Disabled by default
})

-- Or toggle on demand with:
:MasteryMentorToggle
```

## Cost Considerations

Mastery.nvim uses OpenAI's API, which has usage costs:

- **gpt-4o-mini** (default): ~$0.15-$0.60 per 1M tokens (very affordable)
- **gpt-4o**: ~$2.50-$10 per 1M tokens
- **gpt-4**: ~$30-$60 per 1M tokens

Each request uses approximately 100-500 tokens depending on context.

**Tip**: Use `gpt-4o-mini` for daily work and switch to `gpt-4` only when you need maximum quality.

## Performance Tips

1. **Disable Mentor mode** if you don't need passive monitoring - it makes API calls on every `InsertLeave`
2. Use **gpt-4o-mini** for faster responses
3. Set a reasonable `max_tokens` in `api.lua` if needed

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Built with [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)
- Powered by [OpenAI](https://openai.com)
