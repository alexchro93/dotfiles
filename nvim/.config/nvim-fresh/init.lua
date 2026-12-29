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

-- Let lualine show the current mode without Neovim repeating it below
vim.opt.showmode = false

-- Show line numbers
vim.o.number = true

-- Enable mouse support, including split resizing
vim.o.mouse = "a"

-- Use PowerShell 7 for terminals and shell commands on Windows
if vim.fn.has("win32") == 1 then
  -- Hack: resolve Windows app execution aliases that Neovim doesn't recognize.
  vim.o.shell = "pwsh.exe"
  if vim.fn.executable(vim.o.shell) == 0 then
    for _, directory in ipairs(vim.split(vim.env.PATH or "", ";", { plain = true, trimempty = true })) do
      local executable = vim.uv.fs_readlink(vim.fs.joinpath(directory, "pwsh.exe"))
      if executable and vim.fn.executable(executable) == 1 then
        vim.o.shell = '"' .. executable .. '"'
        break
      end
    end
    if vim.o.shell == "pwsh.exe" then
      vim.notify("Could not resolve PowerShell 7 from PATH", vim.log.levels.ERROR)
    end
  end

  -- Set terminal shell to PowerShell, and don't provide any statup messages
  vim.o.shell = vim.o.shell .. " -NoLogo"

  -- Set shell used for commands, such as :!
  vim.o.shellcmdflag = "-NoProfile -ExecutionPolicy RemoteSigned -Command "
    .. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();"
    .. "$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
    .. "$PSStyle.OutputRendering='PlainText';"
  vim.o.shellpipe = "> %s 2>&1"
  vim.o.shellquote = ""
  vim.o.shellxquote = ""
  vim.o.shelltemp = false
end

-- Highlight the line containing the cursor
vim.o.cursorline = true

-- Keep long code lines on one screen line
vim.o.wrap = false

-- Keep at least 10 lines visible above and below the cursor
vim.o.scrolloff = 10

-- Show whitespace characters
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", space = "⋅" }

-- Automatically reload files when they change outside Neovim
vim.o.autoread = true

-- Trigger CursorHold events sooner for LSP document highlights
vim.o.updatetime = 300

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

-- Move between tabpages with Alt-h/l
vim.keymap.set("n", "<S-h>", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
vim.keymap.set("n", "<S-l>", "<cmd>tabnext<cr>", { desc = "Next tab" })

-- Install LSP, Tree-sitter, and picker plugins
vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/seblyng/roslyn.nvim",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/mrcjkb/rustaceanvim",
  "https://github.com/saecki/crates.nvim",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/saghen/blink.cmp",
  "https://github.com/saghen/blink.lib",
  "https://github.com/j-hui/fidget.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/petertriho/nvim-scrollbar",
  "https://github.com/NeogitOrg/neogit",
  "https://github.com/dlyongemallo/diffview-plus.nvim",
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
})

-- Provide file and directory icons for Snacks and compatible plugins
local devicons = require("nvim-web-devicons")
devicons.setup()

-- Use Catppuccin's Mocha flavor
require("catppuccin").setup({ flavour = "mocha" })
vim.cmd.colorscheme("catppuccin-nvim")

-- Show the current mode, file, diagnostics, Git status, and cursor position
require("lualine").setup({
  options = {
    theme = "catppuccin-mocha",
    globalstatus = true,
  },
  sections = {
    -- Work around lualine branch detection occasionally missing in worktrees on Windows.
    lualine_b = {
      {
        function()
          local branch = require("lualine.components.branch.git_branch").get_branch()
          if branch ~= "" then
            return branch
          end
          return vim.b.gitsigns_head or ""
        end,
        icon = "",
      },
      "diff",
      "diagnostics",
    },
    lualine_c = { { "filename", path = 1 } },
  },
  tabline = {
    lualine_a = {
      {
        "tabs",
        mode = 1,
        use_mode_colors = true,

        -- Allow stretching to full width of screen (tabline) => else limited to half of scrolls
        max_length = vim.o.columns - 1,

        -- Add icon in tab before filename
        fmt = function(name, tab)
          return devicons.get_icon_by_filetype(tab.filetype, { default = true }) .. " " .. name
        end,
      },
    },
  },
})

require("which-key").setup({
  preset = "helix",
  plugins = { registers = false } -- Disable for now as which-key tries reading register via OSC 52 and Rex blocks it
})

-- Set up Snacks picker and file explorer
require("snacks").setup({
  indent = { enabled = true },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  picker = {
    enabled = true,
    sources = {
      explorer = {
        win = {
          list = {
            keys = {
              -- snacks' explorer source binds plain H/I (shift keys); remove them
              -- so <S-h>/<S-l> tab maps aren't swallowed when the explorer is focused.
              -- Toggling stays on <a-h>/<a-i> (snacks picker defaults).
              ["H"] = false,
              ["I"] = false,
            },
          },
        },
      },
      lsp_references = {
        auto_confirm = false,
      },
    },
    win = {
      input = {
        keys = {
          ["<c-b>"] = { "list_scroll_up", mode = { "i", "n" } },
          ["<c-d>"] = { "preview_scroll_down", mode = { "i", "n" } },
          ["<c-f>"] = { "list_scroll_down", mode = { "i", "n" } },
          ["<c-u>"] = { "preview_scroll_up", mode = { "i", "n" } },
          ["s"] = { "edit_split", mode = "n", desc = "Open in horizontal split" },
          ["v"] = { "edit_vsplit", mode = "n", desc = "Open in vertical split" },
          ["t"] = { "tab", mode = "n", desc = "Open in tab" },
        },
      },
      list = {
        keys = {
          ["<c-b>"] = "list_scroll_up",
          ["<c-d>"] = "preview_scroll_down",
          ["<c-f>"] = "list_scroll_down",
          ["<c-u>"] = "preview_scroll_up",
          ["s"] = { "edit_split", desc = "Open in horizontal split" },
          ["v"] = { "edit_vsplit", desc = "Open in vertical split" },
          ["t"] = { "tab", desc = "Open in tab" },
        },
      },
    },
  },
  explorer = { enabled = true, replace_netrw = false },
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
      { icon = " ", title = "Recent Files", section = "recent_files", cwd = true, limit = 5, indent = 2, padding = 1 },
    },
  },
})

-- Setup Snacks explorer
vim.keymap.set("n", "<leader>fe", function() Snacks.explorer() end, { desc = "File explorer" })
vim.keymap.set("n", "-", function() Snacks.explorer() end, { desc = "Open file explorer" })

-- Setup Snacks picker
vim.keymap.set("n", "<leader>:", function() Snacks.picker.command_history() end, { desc = "Command history" })
vim.keymap.set("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete current buffer" })
vim.keymap.set("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete other buffers" })
vim.keymap.set("n", "<leader>sb", function() Snacks.picker.lines() end, { desc = "Search buffer lines" })
vim.keymap.set("n", "<leader>sg", function() Snacks.picker.grep() end, { desc = "Live grep" })
vim.keymap.set({ "n", "x" }, "<leader>sw", function() Snacks.picker.grep_word() end, { desc = "Grep word or selection" })
vim.keymap.set("n", "<leader>sd", function() Snacks.picker.diagnostics() end, { desc = "Workspace diagnostics" })
vim.keymap.set("n", "<leader>se", function() Snacks.picker.diagnostics_buffer() end, { desc = "Buffer diagnostics" })
vim.keymap.set("n", "<leader>sm", function() Snacks.picker.marks() end, { desc = "Search marks" })
vim.keymap.set("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>nh", function() Snacks.notifier.show_history() end, { desc = "Notification history" })
vim.keymap.set("n", "<leader>lh", "<cmd>Fidget history<cr>", { desc = "LSP progress history" })

vim.keymap.set("n", "<leader>tt", function() Snacks.terminal.toggle() end, { desc = "Toggle terminal" })

-- Show working-tree changes and provide hunk review actions
require("gitsigns").setup({
  current_line_blame_opts = { delay = 150 }
})

-- Show a draggable scrollbar with diagnostics and Git changes in file buffers
require("scrollbar").setup({
  exclude = {
    when = function(context) return context.buftype ~= "" end,
  },
  providers = { gitsigns = true, marks = false },
  scrollbar = { preset = "intellij", unit = "screenline" },
})

-- Show LSP progress with Fidget while retaining progress history
require("fidget").setup({
  progress = {
    display = {
      skip_history = false,
    },
  },
  notification = {
    override_vim_notify = false,
  },
})

vim.keymap.set("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next Git hunk" })
vim.keymap.set("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous Git hunk" })
vim.keymap.set("n", "<leader>hp", function() require("gitsigns").preview_hunk() end, { desc = "Preview Git hunk" })
vim.keymap.set("n", "<leader>hs", function() require("gitsigns").stage_hunk() end, { desc = "Stage Git hunk" })
vim.keymap.set("n", "<leader>hr", function() require("gitsigns").reset_hunk() end, { desc = "Reset Git hunk" })
vim.keymap.set("n", "<leader>hb", "<cmd>Gitsigns blame_line<cr>", { desc = "Blame current line" })
vim.keymap.set("n", "<leader>hB", "<cmd>Gitsigns toggle_current_line_blame<cr>", { desc = "Toggle line blame" })

require("neogit").setup({
  mappings = {
    popup = {
      L = false, -- Let Shift+L switch tabs in the status buffer.
    },
  },
})

-- Open Neogit's repo-wide Git status and diff view
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit" })

-- Review Git changes and file history in Diffview
-- diffview-plus is a maintained fork of sindrets/diffview.nvim, which has been inactive since mid-2024;
-- it adds upstream fixes and extra features but keeps the same `diffview` module and :Diffview* commands
--
-- Diffview still calls the deprecated vim.F.if_nil; on Neovim 0.14+ its deprecation warning
-- crashes :DiffviewFileHistory because it fires in a fast event context, so skip the warning
if vim.nonnil then
  vim.F.if_nil = vim.nonnil
end

require("diffview").setup({
  view = {
    -- Add the inline layout to the layouts g<C-x> cycles through
    cycle_layouts = {
      default = { "diff2_horizontal", "diff2_vertical", "diff1_inline" },
    },
    -- Fold unchanged code in the inline layout, like the side-by-side layouts do
    inline = {
      fold_unchanged = true,
    },
  },
})

vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Open Git diff" })
vim.keymap.set("n", "<leader>gD", "<cmd>DiffviewClose<cr>", { desc = "Close Git diff" })
vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Current file Git history" })

-- Configure Bicep file support
vim.filetype.add({
  extension = {
    bicep = "bicep",
    bicepparam = "bicep-params",
  },
})

vim.treesitter.language.register("bicep", "bicep-params")

-- Set up Tree-sitter and install parsers for the configured languages
require("nvim-treesitter").setup()
require("nvim-treesitter").install({ "lua", "rust", "go", "gomod", "gowork", "gosum", "c_sharp", "bicep", "markdown", "markdown_inline" })

-- Enable Tree-sitter highlighting for the configured languages
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "lua", "rust", "go", "gomod", "gowork", "gosum", "cs", "bicep", "bicep-params", "markdown" },
  callback = function()
    vim.treesitter.start()
  end,
})

require("render-markdown").setup({
  completions = {
    lsp = { enabled = true },
  },
})

-- Wrap prose at word boundaries in Markdown and plain text
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Use Go's tab-based indentation in Go source files
vim.api.nvim_create_autocmd("FileType", {
  pattern = "go",
  callback = function()
    vim.bo.expandtab = false
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
    vim.bo.softtabstop = 4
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
require("mason").setup({
  registries = {
    "github:mason-org/mason-registry",
    "github:Crashdummyy/mason-registry",
  },
})

-- Install language servers and formatters through Mason
local function install_go_tools()
  return vim.fn.has("win32") == 0
end

-- Use x64 tools via emulation on Windows ARM64; auto-detect on other platforms.
local windows_target = vim.fn.has("win32") == 1 and "win_x64" or nil

require("mason-tool-installer").setup({
  ensure_installed = {
    { "lua-language-server", target = windows_target },
    { "stylua", target = windows_target },
    { "gopls", condition = install_go_tools },
    { "goimports", condition = install_go_tools },
    "bicep-lsp",
    "roslyn",
  },
})

-- Use the Bicep language server for Bicep and parameter files
vim.lsp.config("bicep", {
  cmd = { "bicep-lsp" },
})
vim.lsp.enable("bicep")

-- Use Roslyn for C# projects and solutions
local default_log_handler = vim.lsp.handlers["window/logMessage"]

vim.lsp.config("roslyn", {
  cmd = {
    require("roslyn.utils").get_roslyn_lsp_path(),
    "--stdio",
    "--clientProcessId",
    tostring(vim.uv.os_getpid()),
    "--extensionLogDirectory",
    vim.fs.joinpath(vim.fn.stdpath("log"), "roslyn"),
  },
  settings = {
    ["csharp|code_lens"] = {
      dotnet_enable_references_code_lens = true
    }
  },
  handlers = {
    ["window/logMessage"] = function(err, params, ctx, config)
      -- Preserve Neovim's normal LSP logging.
      default_log_handler(err, params, ctx, config)

      if params then
        local levels = {
          [vim.lsp.protocol.MessageType.Error] = vim.log.levels.ERROR,
          [vim.lsp.protocol.MessageType.Warning] = vim.log.levels.WARN,
        }
        local level = levels[params.type]

        if level then
          local summary = vim.split(params.message, "\n", { plain = true })[1]:gsub("\r$", "")
          vim.schedule(function()
            vim.notify(summary, level, { title = "Roslyn" })
          end)
        end
      end
    end,
  },
})

require("roslyn").setup({ filewatching = "roslyn" })

-- Configure Rust projects through rust-analyzer in rustup
vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ["rust-analyzer"] = {
        check = {
          command = "clippy",
        },
      },
    },
  },
}

-- Show crate versions and actions in Cargo.toml
require("crates").setup({
  lsp = {
    enabled = true,
  },
})

-- Format Rust and Go files
require("conform").setup({
  formatters_by_ft = {
    rust = { "rustfmt" },
    go = { "goimports" },
  },
  format_on_save = function(bufnr)
    if vim.bo[bufnr].filetype == "lua" then
      return
    end

    return {
      lsp_format = "fallback",
      timeout_ms = 1000,
    }
  end,
})

-- Add fast completion for rust-analyzer and other LSP servers
local blink_cmp = require("blink.cmp")
blink_cmp.build():pwait()
blink_cmp.setup({
  keymap = { preset = "default" },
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

-- Let gopls detect external workspace changes.
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      fileWatcher = "fsnotify",
    },
  },
})

vim.lsp.enable("gopls")

-- Add buffer-local shortcuts when an LSP server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if client and client:supports_method("textDocument/documentHighlight", event.buf) then
      local highlight_group = vim.api.nvim_create_augroup("nvim-fresh-lsp-highlight", {
        clear = false,
      })

      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buffer = event.buf,
        group = highlight_group,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd("CursorMoved", {
        buffer = event.buf,
        group = highlight_group,
        callback = vim.lsp.buf.clear_references,
      })
    end

    local opts = { buffer = event.buf, silent = true }

    -- Find the definition of the symbol under the cursor
    vim.keymap.set("n", "gd", function()
      Snacks.picker.lsp_definitions()
    end, vim.tbl_extend("force", opts, { desc = "Go to definition" }))

    -- Find the declaration of the symbol under the cursor
    vim.keymap.set("n", "gD", function()
      Snacks.picker.lsp_declarations()
    end, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))

    -- Find references to the symbol under the cursor
    vim.keymap.set("n", "gr", function()
      Snacks.picker.lsp_references()
    end, vim.tbl_extend("force", opts, { desc = "Find references", nowait = true }))

    -- Find implementations of the symbol under the cursor
    vim.keymap.set("n", "gI", function()
      Snacks.picker.lsp_implementations()
    end, vim.tbl_extend("force", opts, { desc = "Go to implementation" }))

    -- Find the type definition of the symbol under the cursor
    vim.keymap.set("n", "gy", function()
      Snacks.picker.lsp_type_definitions()
    end, vim.tbl_extend("force", opts, { desc = "Go to type definition" }))

    -- Find incoming or outgoing calls for the symbol under the cursor
    vim.keymap.set("n", "gai", function()
      Snacks.picker.lsp_incoming_calls()
    end, vim.tbl_extend("force", opts, { desc = "Find incoming calls" }))

    vim.keymap.set("n", "gao", function()
      Snacks.picker.lsp_outgoing_calls()
    end, vim.tbl_extend("force", opts, { desc = "Find outgoing calls" }))

    -- Find symbols in the whole current workspace
    vim.keymap.set("n", "<leader>sS", function()
      Snacks.picker.lsp_workspace_symbols()
    end, vim.tbl_extend("force", opts, { desc = "Workspace symbols" }))

    -- Rename the symbol under the cursor
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename symbol" }))

    -- Show code actions for the current line or selection
    vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action,
      vim.tbl_extend("force", opts, { desc = "Code action" }))

    -- Show documentation for the symbol under the cursor
    vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover documentation" }))

    -- Show parameter information for the call at the cursor
    vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, { desc = "Signature help" }))

    -- Toggle inlay hints in the current buffer
    vim.keymap.set("n", "<leader>uh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
    end, vim.tbl_extend("force", opts, { desc = "Toggle inlay hints" }))

    -- Show diagnostics for the current line
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float,
      vim.tbl_extend("force", opts, { desc = "Line diagnostics" }))
  end,
})
