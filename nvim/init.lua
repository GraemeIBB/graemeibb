vim.cmd [[
  call plug#begin()
  Plug 'preservim/nerdtree'
  Plug 'gcmt/taboo.vim'
  Plug 'hrsh7th/nvim-cmp'
  Plug 'hrsh7th/cmp-buffer'
  Plug 'hrsh7th/cmp-path'
  Plug 'hrsh7th/cmp-nvim-lsp'
  Plug 'hrsh7th/cmp-cmdline'
  Plug 'neovim/nvim-lspconfig'
  Plug 'nvim-treesitter/nvim-treesitter'
  Plug 'nvimtools/none-ls.nvim'
  Plug 'nvim-lua/plenary.nvim'
  Plug 'thedenisnikulin/vim-cyberpunk'
  Plug 'tomasr/molokai'
  Plug 'vim-airline/vim-airline'
  Plug 'vim-airline/vim-airline-themes'

  " LSP Enhancement
  Plug 'williamboman/mason.nvim'
  Plug 'williamboman/mason-lspconfig.nvim'

  " Python
  Plug 'nvim-neotest/neotest'
  Plug 'nvim-neotest/neotest-python'
  Plug 'mfussenegger/nvim-dap'
  Plug 'mfussenegger/nvim-dap-python'

  " C++
  Plug 'p00f/clangd_extensions.nvim'

  " Frontend
  Plug 'windwp/nvim-autopairs'
  Plug 'mattn/emmet-vim'

  " General Productivity
  Plug 'nvim-telescope/telescope.nvim'
  Plug 'lewis6991/gitsigns.nvim'
  Plug 'tpope/vim-surround'
  Plug 'numToStr/Comment.nvim'
  Plug 'folke/which-key.nvim'
  Plug 'nvim-tree/nvim-web-devicons'
  Plug 'akinsho/bufferline.nvim', {'tag': '*'}

  " IM Client (using local development version)
  Plug '/home/graeme/cli-im', {'rtp': 'nvim-plugin'}
  call plug#end()
]]

vim.api.nvim_create_autocmd("VimEnter", {
  pattern = "*",
  callback = function()
    vim.cmd("NERDTree")
    vim.cmd("wincmd p")
    -- Open IM client below NERDTree
    vim.cmd("wincmd h")  -- Go to NERDTree
    vim.cmd("IMOpen")
    vim.cmd("wincmd p")  -- Go back to main window
  end
})

vim.api.nvim_create_autocmd("TabNew", {
  pattern = "*",
  command = "NERDTree | wincmd p"
})

vim.api.nvim_create_autocmd("BufEnter", {
  pattern = "*",
  command = [[if tabpagenr('$') == 1 && winnr('$') == 1 && exists('b:NERDTree') && b:NERDTree.isTabTree() | quit | endif]]
})

vim.g.NERDTreeDirArrowExpandable = '▸'
vim.g.NERDTreeDirArrowCollapsible = '▾'

-- GENERAL EDITOR SETTINGS

vim.o.termguicolors = true
vim.cmd("syntax enable")
vim.cmd("filetype plugin indent on")
vim.opt.mouse = 'a'
vim.opt.clipboard:append { 'unnamed', 'unnamedplus' }
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.hlsearch = false
vim.opt.laststatus = 2  -- enable status line for airline
vim.opt.fillchars = "horiz:_,horizup:_,horizdown:_,vert:│"  -- use underscore for horizontal separators

-- TERMINAL MODE ESC MAPPING
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]])

-- COLORSCHEME SETUP
vim.opt.termguicolors = true
vim.cmd("colorscheme cyberpunk")
vim.g.airline_theme = 'cyberpunk'
vim.opt.cursorline = false


-- syntax highlighting

require'nvim-treesitter.configs'.setup {
  ensure_installed = { "cpp", "python", "javascript", "typescript", "html", "css", "json", "lua" },
  highlight = {
    enable = false,
    additional_vim_regex_highlighting = true,
  },
}

-- formatting

local null_ls = require("null-ls")

null_ls.setup({
  sources = {
    null_ls.builtins.formatting.clang_format,
    null_ls.builtins.formatting.black.with({
      extra_args = { "--fast" }
    }),
    null_ls.builtins.formatting.prettier.with({
      filetypes = { "javascript", "typescript", "css", "html", "json" }
    }),
  },
  on_attach = function(client, bufnr)
    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.format({ bufnr = bufnr, async = false })
        end,
      })
    end
  end,
})

-- autocomplete

local cmp = require('cmp')

cmp.setup({
  mapping = {
    ['<Tab>'] = function(fallback)
      if cmp.visible() then
        cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
      else
        fallback()
      end
    end,

    ['<S-Tab>'] = function(fallback)
      if cmp.visible() then
        cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
      else
        fallback()
      end
    end,

    ['<CR>'] = cmp.mapping.confirm({ select = true }),
  },

  sources = {
    { name = 'nvim_lsp' },
    { name = 'buffer' },
    { name = 'path' },
  }
})

-- CUSTOM COMMANDS
-- Claude
vim.api.nvim_create_user_command("Claude", function()
  vim.cmd("terminal")
  vim.cmd("TabooRename Claude")
  vim.fn.chansend(vim.b.terminal_job_id, "claude\n")
end, {})

-- startup command
vim.api.nvim_create_user_command("Start", function()
  vim.cmd("TabooRename Editor")
  vim.cmd("tabnew")
  vim.cmd("Claude")
  vim.cmd("tabnew")
  vim.cmd("TabooRename notes")
end, {})

--close everything command
vim.api.nvim_create_user_command('Nuke', function()
  vim.cmd('wa')
  vim.cmd([[silent! bufdo if &buftype == 'terminal' | bd! | endif]])
  vim.cmd('NERDTreeClose')
  vim.cmd('xa')
end, {})

-- treesitter toggle command
vim.api.nvim_create_user_command('Tst', function()
  vim.cmd('TSToggle highlight')
end, {})


-- theme cycling command
local theme_state = 2  -- start at 2 so first :Theme switches to silverhand
vim.api.nvim_create_user_command('Theme', function()
  if theme_state == 1 then
    -- Cyberpunk theme
    vim.cmd("colorscheme cyberpunk")
    vim.g.airline_theme = 'cyberpunk'
    vim.cmd("AirlineRefresh")  -- force airline refresh
    vim.cmd("syntax sync fromstart")  -- force syntax refresh
    vim.cmd("redrawstatus!")  -- refresh status and tab line
    vim.cmd("redrawtabline")  -- refresh tab line specifically
    vim.cmd("redraw!")  -- force complete redraw
    theme_state = 2
  else
    -- Silverhand theme
    vim.cmd("colorscheme silverhand")
    vim.g.airline_theme = 'silverhand'
    vim.cmd("AirlineRefresh")  -- force airline refresh
    vim.cmd("syntax sync fromstart")  -- force syntax refresh
    vim.cmd("redrawstatus!")  -- refresh status and tab line
    vim.cmd("redrawtabline")  -- refresh tab line specifically
    vim.cmd("redraw!")  -- force complete redraw
    theme_state = 1
  end
end, {})

-- PLUGIN CONFIGURATIONS

-- Mason setup
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "clangd", "ts_ls", "html", "cssls", "jdtls" },
  automatic_installation = true,
})

-- LSP configuration
local lspconfig = require('lspconfig')

-- Setup LSP servers individually
lspconfig.pyright.setup{}
lspconfig.clangd.setup{}
lspconfig.ts_ls.setup{}
lspconfig.html.setup{}
lspconfig.cssls.setup{}
lspconfig.jdtls.setup{}

-- Telescope setup
require('telescope').setup{}
vim.keymap.set('n', '<leader>ff', require('telescope.builtin').find_files, {})
vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep, {})
vim.keymap.set('n', '<leader>fb', require('telescope.builtin').buffers, {})

-- Comment setup
require('Comment').setup()

-- Autopairs setup
require('nvim-autopairs').setup{
  check_ts = true,
  ts_config = {
    lua = {'string', 'source'},
    javascript = {'string', 'template_string'},
    java = false,
  },
  disable_filetype = { "TelescopePrompt", "spectre_panel" },
  fast_wrap = {
    map = '<M-e>',
    chars = { '{', '[', '(', '"', "'" },
    pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], '%s+', ''),
    offset = 0,
    end_key = '$',
    keys = 'qwertyuiopzxcvbnmasdfghjkl',
    check_comma = true,
    highlight = 'PmenuSel',
    highlight_grey = 'LineNr'
  },
}

-- Integrate with nvim-cmp
local cmp_autopairs = require('nvim-autopairs.completion.cmp')
local cmp = require('cmp')
cmp.event:on(
  'confirm_done',
  cmp_autopairs.on_confirm_done()
)

-- Which-key setup
require("which-key").setup{}

-- Gitsigns setup
require('gitsigns').setup()

-- Bufferline setup
require("bufferline").setup{}

-- IM Client setup
require('im-client').setup({
  serverIp = "5.78.72.148",  -- IM server IP
  messagePort = 1251           -- Local port for receiving messages
})
