-- Handle treesitter build on install/update
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(info)
    if info.data.plugin == 'nvim-treesitter' then
      vim.cmd('TSUpdate')
    end
  end
})

vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/hoob3rt/lualine.nvim',
  { src = 'https://github.com/mrcjkb/rustaceanvim', version = vim.version.range('8.x') },
  { src = 'https://github.com/folke/tokyonight.nvim', version = vim.version.range('*') },
  'https://github.com/kyazdani42/nvim-web-devicons',
  'https://github.com/akinsho/bufferline.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/folke/trouble.nvim',
  'https://github.com/tpope/vim-repeat',
  'https://github.com/nvim-telescope/telescope-ui-select.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/j-hui/fidget.nvim',
  'https://github.com/smjonas/inc-rename.nvim',
  { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('1.x') },
  { src = 'https://github.com/Saghen/blink.pairs', version = vim.version.range('0.x') },
  'https://github.com/Saghen/blink.download',
  { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim', version = vim.version.range('8.x') },
  'https://github.com/mhinz/vim-crates',
  'https://github.com/folke/snacks.nvim',
  { src = 'https://github.com/nvim-mini/mini.icons', version = vim.version.range('*') },
  { src = 'https://github.com/coder/claudecode.nvim', version = vim.version.range('0.x') },
  'https://github.com/pablopunk/pi.nvim',
  'https://github.com/carlos-algms/agentic.nvim'
})

vim.opt.mouse = ""
vim.opt.tabstop = 4
vim.opt.softtabstop = 0
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.smarttab = true

vim.api.nvim_create_autocmd("FileType", {
  pattern = {"typescript", "javascript", "json", "lua", "javascriptreact", "typescriptreact"},
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 0
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.smarttab = true
  end
})

vim.opt.number = true
vim.opt.termguicolors = true

vim.cmd [[colorscheme tokyonight-night]]
vim.cmd [[syntax on]]

vim.opt.cursorline = true
vim.opt.completeopt = "menu,menuone,noselect"
vim.opt.shortmess:append("c")
vim.opt.spell = true

require'nvim-treesitter'.install { 'rust', 'javascript', 'tsx', 'json', 'yaml', 'html', 'scss', 'markdown', 'markdown_inline', 'latex', 'python' }

-- Enable treesitter highlighting for all file types (required for render-markdown.nvim)
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- In your config (after treesitter is available)
vim.treesitter.language.register("tsx", {
  "javascript",
  "typescript.tsx",
})

require("bufferline").setup{}
require('gitsigns').setup()

require"fidget".setup{
  notification = {
    override_vim_notify = true,
  }
}
require('trouble').setup()

vim.diagnostic.config({
  severity_sort = true,
})

require('render-markdown').setup {
  file_types = { "markdown" },
  latex = { enabled = false }
}

vim.keymap.set('n', '<C-]>', ':BufferLineCycleNext<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<C-[>', ':BufferLineCyclePrev<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<esc>', ':BufferLineCyclePrev<CR>', { noremap = true, silent = true })
vim.keymap.set('n', 'gt', ':Trouble diagnostics toggle filter.severity={vim.diagnostic.severity.ERROR,vim.diagnostic.severity.WARN,vim.diagnostic.severity.INFO}<CR>', { noremap = true, silent = true })

-- views can only be fully collapsed with the global statusline
vim.opt.laststatus = 3

require('blink.cmp').setup {
    keymap = {
        preset = 'enter'
    },
    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 500,  
        },
        ghost_text = { enabled = true },
    },
    cmdline = {
        sources = {}
    },
    sources = {
        default = {
            "lsp",
            "path",
            "snippets",
            "buffer",
        },
    },
    signature = { enabled = false }
}

require('blink.pairs').build()

require('blink.pairs').setup {
  highlights = {
    enabled = false,
  }
}

local capabilities = require("blink.cmp").get_lsp_capabilities()

-- Typescript
vim.lsp.config('ts_ls', {
    capabilities = capabilities,
})

vim.lsp.enable('ts_ls')

vim.lsp.config("eslint", {
  on_attach = function(client, bufnr)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "LspEslintFixAll",
    })
  end,
})

vim.lsp.enable('eslint')

-- Mappings.
local opts = { noremap=true, silent=true }

-- RUST
local on_attach = function(client, bufnr)
    for _, method in ipairs({ 'textDocument/diagnostic', 'workspace/diagnostic' }) do
        local default_diagnostic_handler = vim.lsp.handlers[method]
        vim.lsp.handlers[method] = function(err, result, context, config)
            if err ~= nil and err ~= vim.NIL and err.code == -32802 then
                return
            end
            return default_diagnostic_handler(err, result, context, config)
        end
    end
end

vim.g.rustaceanvim = {
  -- Plugin configuration
  tools = {
    autoSetHints = true,
  },
  -- LSP configuration
  server = {
    on_attach = on_attach,
    capabilities = capabilities,
    
    default_settings = {
      -- rust-analyzer language server configuration
      ['rust-analyzer'] = {
        files = {
            excludeDirs = {
                ".git",
                "build",
                "target",
            }
        },
        cargo = {
            features = "all",
        },
        check = {
            features = "all",
            command = "clippy",
        },
      },
    },
  },
}

-- Toggle crates for Cargo.toml
if vim.fn.has('nvim') == 1 then
  vim.api.nvim_create_autocmd({"BufRead"}, {
    pattern = {"Cargo.toml"},
    callback = function()
      vim.fn['crates#toggle']()
    end
  })
end

local format_sync_grp = vim.api.nvim_create_augroup("Format", {})

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.rs",
  callback = function()
      vim.lsp.buf.format({ timeout_ms = 500 })
  end,
  group = format_sync_grp,
})

-- C/C++
vim.lsp.config('ccls', {})
vim.lsp.enable('ccls')


-- Spell suggestion
vim.keymap.set('n', 'gs', 'z=', { noremap = true, silent = true })

-- Hover Doc
vim.keymap.set('n', 'K', vim.lsp.buf.hover, { noremap = true, silent = true })

-- LSP Find Usage
vim.keymap.set('n', 'gh', function()
    require('telescope.builtin').lsp_definitions({jump_type = "never"})
end, { noremap = true, silent = true })
vim.keymap.set('n', 'gu', function()
    require('telescope.builtin').lsp_references({jump_type = "never"})
end, { noremap = true, silent = true })

-- Rust run tests
vim.keymap.set('n', 'gb', function()
    vim.cmd.RustLsp('runnables')
end, { noremap = true, silent = true })

-- LSP Code Action
vim.keymap.set('n', 'ga', vim.lsp.buf.code_action, { noremap = true, silent = true })

-- Vertical Split
vim.keymap.set('n', '<C-t>', ':vsp<CR>', { noremap = true, silent = true })

-- Line diagnostics
vim.keymap.set('n', 'gd', vim.diagnostic.open_float, { noremap = true, silent = true })

-- Telescope Bindings
vim.keymap.set('n', 'ff', '<cmd>Telescope find_files<cr>', { noremap = true, silent = true })
vim.keymap.set('n', 'fg', '<cmd>Telescope live_grep<cr>', { noremap = true, silent = true })
vim.keymap.set('n', 'fd', '<cmd>Telescope current_buffer_fuzzy_find<cr>', { noremap = true, silent = true })

-- Toggle inlay hints
vim.keymap.set('n', '<C-i>', function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { noremap = true, silent = true })

-- Set signcolumn
vim.opt.signcolumn = "yes"

require('telescope').setup{ 
    extensions = {
        ["ui-select"] = {
          require("telescope.themes").get_dropdown {}
        }
    },
    defaults = { 
        file_ignore_patterns = {"node_modules", "build/.*", "target/.*"},
        vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
        }
    },
}

require('snacks').setup {
    input = { enabled = true },
}

require("inc_rename").setup {
    input_buffer_type = "snacks",
}

require('telescope').load_extension("ui-select")

vim.keymap.set("n", "gr", function()
  return ":IncRename " .. vim.fn.expand("<cword>")
end, { expr = true })

-- Floating Terminal (using snacks.nvim)
vim.keymap.set("n", "tt", function()
  Snacks.terminal.toggle(nil, {
    -- any other per-call options like cmd, cwd, etc.
    win = {
      height = 0.95,
      width = 0.75,

      -- floating 
      relative = "editor",
      position = "float",
      border = "rounded",
      style = "terminal",

      keys = {
        -- disable the built‑in double-<Esc> behavior for this terminal
        term_normal = false,

        -- make <Esc> hide this terminal
        ["<esc>"] = {
          function(self)
            self:hide()
          end,
          mode = "t",
          desc = "Hide Snacks terminal",
        },
      },
    },
  })
end, { desc = "Toggle Snacks terminal" })

local actions = require('telescope.actions')
require('telescope').setup{
  defaults = {
    mappings = {
      n = {
        ["q"] = actions.close
      },
    },
  }
}

local status, lualine = pcall(require, "lualine")
if (not status) then return end
lualine.setup {
  options = {
    icons_enabled = true,
    theme = 'solarized_dark',
    section_separators = {'', ''},
    component_separators = {'', ''},
    disabled_filetypes = {}
  },
  sections = {
    lualine_a = {'mode'},
    lualine_b = {'branch'},
    lualine_c = {'filename'},
    lualine_x = {
      { 'diagnostics', sources = {"nvim_diagnostic"} },
      'encoding',
      'filetype'
    },
    lualine_y = {'progress'},
    lualine_z = {'location'}
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {'filename'},
    lualine_x = {'location'},
    lualine_y = {},
    lualine_z = {}
  },
  tabline = {},
  extensions = {'fugitive'}
}

-- Swift
vim.lsp.config('sourcekit', {
    capabilities = capabilities
})

vim.lsp.enable('sourcekit')

vim.api.nvim_create_autocmd({"FileType"}, {
  pattern = {"swift"},
  callback = function()
    vim.api.nvim_create_autocmd({"BufWritePost"}, {
      pattern = {"*.swift"},
      command = "silent !swiftformat %"
    })
  end
})

-- Python

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup('lsp_attach_disable_ruff_hover', { clear = true }),

  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client == nil then
      return
    end
    if client.name == 'ruff' then
      -- Disable hover in favor of Pyright
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = 'LSP: Disable hover capability from Ruff',
})

vim.lsp.config('pyright', {
  capabilities = capabilities,
  root_markers = { '.git' },
  init_options = {
    disablePullDiagnostics = true,
  },
  settings = {
    pyright = {
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        autoImportCompletions = true,
        diagnosticMode = 'workspace',
      },
    },
  },
})

vim.lsp.enable('pyright')

vim.lsp.config("ruff", {
  capabilities = capabilities,
  settings = {
      -- Ruff language server settings go here
  },
  on_attach = function(client, bufnr)
    -- Let Ruff handle formatting
    client.server_capabilities.documentFormattingProvider = true

    -- Apply autofixes and format on save
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      callback = function()
        vim.lsp.buf.code_action({
          context = { only = { "source.fixAll.ruff" }, diagnostics = {} },
          apply = true,
        })
        vim.lsp.buf.format({ bufnr = bufnr })
      end,
    })
  end,
})

vim.lsp.enable('ruff')

-- Claude Code
require('claudecode').setup({
  terminal = {
      ---@module "snacks"
      ---@type snacks.win.Config|{}
      snacks_win_opts = {
        keys = {
          claude_hide = {
            '<C-c>',
            function(self)
              self:hide()
            end,
            mode = "t",
            desc = "Hide",
          },
        },
      },
    },
})

require("agentic").setup {
  provider = "pi-acp",
  keymaps = {
    widget = {
      -- pi-acp can't switch modes, so disable the mode selector and use
      -- <S-Tab> (widget buffers only) to switch sessions instead
      change_mode = {},
      select_session = {
        { "<S-Tab>", mode = { "i", "n", "v" } },
        "<localLeader>l",
      },
    },
    prompt = {
      -- Submit: Shift-Enter in insert mode, plain Enter in normal mode
      submit = {
        { "<S-CR>", mode = { "i" } },
        "<CR>",
      },
    },
  },
}

-- <C-c> stops the current generation, but only inside agentic.nvim's widget windows
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "AgenticChat", "AgenticInput", "AgenticCode", "AgenticFiles", "AgenticDiagnostics", "AgenticTodos" },
  callback = function(args)
    vim.keymap.set({ "n", "v" }, "<C-c>", function()
      require("agentic").stop_generation()
    end, { buffer = args.buf, desc = "Stop generation" })
  end,
})

--- vim.keymap.set({'n','x'}, 'gc', '<cmd>ClaudeCodeFocus<cr>', { noremap = true, silent = true })
--- vim.keymap.set('n', 'gq', '<cmd>ClaudeCodeAdd %<cr>', { noremap = true, silent = true })

-- vim.keymap.set({'n','x'}, 'gq', '<cmd>PiAsk<CR>', { noremap = true, silent = true })
vim.keymap.set({'n','x'}, 'gq', ':lua require("agentic").toggle()<CR>', { noremap = true, silent = true })
vim.keymap.set({'n','x'}, 'gQ', ':lua require("agentic").new_session()<CR>', { noremap = true, silent = true })
vim.keymap.set({'n','x'}, '<C-d>', ':lua require("agentic").add_buffer_diagnostics()<CR>', { noremap = true, silent = true })
--vim.keymap.set({'v','x'}, 'gq', '<cmd>PiAskSelection<CR>', { noremap = true, silent = true })

