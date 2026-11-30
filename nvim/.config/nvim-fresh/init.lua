-- Set <space> as the leader key for custom keybindings
vim.g.mapleader = " "

-- Set <space> as the local leader key for buffer-local keybindings
vim.g.maplocalleader = " "

-- Enable nerd font icons in plugins (requires a patched font in your terminal)
vim.g.have_nerd_font = true

-- Make searches case-insensitive unless the query contains an uppercase letter
vim.o.ignorecase = true

-- Switch to case-sensitive searching when the query contains uppercase letters
vim.o.smartcase = true

-- Enable 24-bit RGB colors in the terminal
vim.opt.termguicolors = true

-- Show line numbers
vim.o.number = true

-- Enable mouse support, including split resizing
vim.o.mouse = "a"

-- Highlight the line containing the cursor
vim.o.cursorline = true

-- Keep at least 10 lines visible above and below the cursor
vim.o.scrolloff = 10

-- Show whitespace characters
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", space = "⋅" }

-- Automatically reload files when they change outside Neovim
vim.o.autoread = true

-- Set the number of spaces represented by a Tab character
vim.opt.tabstop = 2

-- Set the number of spaces used for each indentation step
vim.opt.shiftwidth = 2

-- Set the number of spaces inserted or removed by pressing Tab or Backspace
vim.opt.softtabstop = 2

-- Convert tabs to spaces when indenting
vim.opt.expandtab = true

-- Automatically add indentation based on the current line
vim.opt.smartindent = true

-- Make Tab use the configured indentation width
vim.opt.smarttab = true

-- Move between windows with Ctrl-h/j/k/l
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Install LSP, Tree-sitter, and picker plugins
vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/NeogitOrg/neogit",
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
})

-- Provide file and directory icons for Snacks and compatible plugins
require("mini.icons").setup()

-- Use Catppuccin's Mocha flavor
require("catppuccin").setup({ flavour = "mocha" })
vim.cmd.colorscheme("catppuccin-nvim")

-- Set up Snacks picker and file explorer
require("snacks").setup({
  picker = {
    enabled = true,
    win = {
      input = {
        keys = {
          ["s"] = { "edit_split", mode = "n", desc = "Open in horizontal split" },
          ["v"] = { "edit_vsplit", mode = "n", desc = "Open in vertical split" },
          ["t"] = { "tab", mode = "n", desc = "Open in tab" },
        },
      },
      list = {
        keys = {
          ["s"] = { "edit_split", desc = "Open in horizontal split" },
          ["v"] = { "edit_vsplit", desc = "Open in vertical split" },
          ["t"] = { "tab", desc = "Open in tab" },
        },
      },
    },
  },
  explorer = { enabled = true, replace_netrw = true },
  dashboard = {
    enabled = true,
    preset = {
      keys = {
        { icon = " ", key = "f", desc = "Find file", action = ":lua Snacks.picker.files()" },
        { icon = " ", key = "g", desc = "Search text", action = ":lua Snacks.picker.grep()" },
        { icon = "󰙅 ", key = "e", desc = "File explorer", action = ":lua Snacks.explorer()" },
        { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
      {
        icon = " ",
        title = "Git Status",
        section = "terminal",
        cmd = "git status --short --branch",
        enabled = function() return Snacks.git.get_root() ~= nil end,
        height = 6,
        padding = 1,
        ttl = 5 * 60,
        indent = 2,
      },
    },
  },
})

vim.keymap.set("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>fe", function() Snacks.explorer() end, { desc = "File explorer" })
vim.keymap.set("n", "-", function() Snacks.explorer() end, { desc = "Open file explorer" })
vim.keymap.set("n", "<leader>sg", function() Snacks.picker.grep() end, { desc = "Live grep" })

-- Show working-tree changes and provide hunk review actions
require("gitsigns").setup()

vim.keymap.set("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next Git hunk" })
vim.keymap.set("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous Git hunk" })
vim.keymap.set("n", "<leader>hp", function() require("gitsigns").preview_hunk() end, { desc = "Preview Git hunk" })
vim.keymap.set("n", "<leader>hs", function() require("gitsigns").stage_hunk() end, { desc = "Stage Git hunk" })
vim.keymap.set("n", "<leader>hr", function() require("gitsigns").reset_hunk() end, { desc = "Reset Git hunk" })
vim.keymap.set("n", "<leader>hb", "<cmd>Gitsigns blame_line<cr>", { desc = "Blame current line" })
vim.keymap.set("n", "<leader>hB", "<cmd>Gitsigns toggle_current_line_blame<cr>", { desc = "Toggle line blame" })

-- Open Neogit's repo-wide Git status and diff view
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit" })

-- Set up Tree-sitter and install the parser used for Lua files
require("nvim-treesitter").setup()
require("nvim-treesitter").install({ "lua" })

-- Enable Tree-sitter highlighting for Lua files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "lua" },
  callback = function()
    vim.treesitter.start()
  end,
})

-- Refresh parsers after updating the Tree-sitter plugin
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == "nvim-treesitter" and event.data.kind == "update" then
      vim.cmd("TSUpdate")
    end
  end,
})

-- Set up Mason to manage language servers and other development tools
require("mason").setup()

-- Install the Lua language server and formatter through Mason
require("mason-tool-installer").setup({
  ensure_installed = {
    "lua-language-server",
    "stylua",
  },
})

-- Tell lua_ls about Neovim's LuaJIT runtime and the vim global
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim", "Snacks" },
      },
      runtime = {
        version = "LuaJIT",
      },
      workspace = {
        library = { vim.env.VIMRUNTIME },
      },
    },
  },
})

-- Enable lua_ls for Lua files
vim.lsp.enable("lua_ls")

-- Add buffer-local shortcuts when an LSP server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }

    -- Jump to the definition of the symbol under the cursor
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))

    -- Jump to the declaration of the symbol under the cursor
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))

    -- Find references to the symbol under the cursor
    vim.keymap.set("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "Find references" }))

    -- Rename the symbol under the cursor
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename symbol" }))

    -- Show code actions for the current line or selection
    vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))

    -- Show diagnostics for the current line
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, vim.tbl_extend("force", opts, { desc = "Line diagnostics" }))
  end,
})
