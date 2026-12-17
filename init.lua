--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = false

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: You can change these options as you wish!
  --  For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  --  Experiment for yourself to see if you like it!
  -- vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  -- vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Use xclip (via Xwayland) for the + and * registers instead of wl-clipboard. On GNOME,
  -- wl-copy/wl-paste open a brief invisible window that Pop Shell tiles, so the screen flickers
  -- on every clipboard access (including which-key's register preview when pressing ").
  vim.g.clipboard = 'xclip'

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
  -- Global defaults only (vim.go), inherited by new buffers. vim.opt/vim.o would also overwrite the
  -- current buffer's value, so every :source $MYVIMRC reset the open file to 4 spaces.
  vim.go.expandtab = true
  vim.go.tabstop = 4
  vim.go.shiftwidth = 4
  vim.go.softtabstop = 4

  -- Per-language indentation (spaces), matching what each language's formatter/linter expects:
  -- R: lintr's indentation_linter and styler's tidyverse style use 2; Lua: stylua (.stylua.toml) uses 2;
  -- Python: PEP 8 / black / pyright use 4. Languages not listed keep the 4-space default above.
  -- guess-indent still takes precedence when an existing file is already indented consistently.
  -- stylua: ignore
  local indent_by_filetype = {
    r = 2, rmd = 2, quarto = 2, -- R, R Markdown, Quarto
    lua = 2,
    python = 4,
    c = 2, cpp = 2, cmake = 2, -- clang-format (LLVM style) default
    sh = 2, bash = 2, zsh = 2,
    yaml = 2, json = 2, jsonc = 2, toml = 2,
    html = 2, css = 2, javascript = 2, typescript = 2,
    markdown = 2,
  }
  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Set indentation per language',
    group = vim.api.nvim_create_augroup('indent-by-filetype', { clear = true }),
    pattern = vim.tbl_keys(indent_by_filetype),
    callback = function(ev)
      local width = indent_by_filetype[ev.match]
      vim.bo[ev.buf].expandtab = true
      vim.bo[ev.buf].shiftwidth = width
      vim.bo[ev.buf].tabstop = width
      vim.bo[ev.buf].softtabstop = width
      -- FileType fires after guess-indent's own BufReadPost hook, so re-run it here to let an
      -- existing file's indentation win over the language default (no-op on empty buffers)
      pcall(function() require('guess-indent').set_from_buffer(ev.buf, true, true) end)
    end,
  })

  -- Add case-specific file extension aliases or overrides here. Keys omit the dot;
  -- values are Neovim filetypes. For example, `.MD` files should use Markdown rules.
  vim.filetype.add {
    extension = {
      MD = 'markdown',
    },
  }

  -- Filetype detection only runs when a file is read or created under its name. A buffer that gets
  -- its name later (e.g. :enew + :saveas, some file-manager actions) is left with no filetype, so none
  -- of the language rules above apply. Detect again when entering or saving such a buffer; this also
  -- catches new extensionless scripts once a shebang (#!/bin/bash, #!/usr/bin/env python3) is saved.
  vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost' }, {
    desc = 'Detect filetype of named buffers that have none',
    group = vim.api.nvim_create_augroup('redetect-filetype', { clear = true }),
    callback = function(ev)
      local bo = vim.bo[ev.buf]
      if bo.filetype == '' and bo.buftype == '' and vim.api.nvim_buf_get_name(ev.buf) ~= '' then
        vim.api.nvim_buf_call(ev.buf, function() vim.cmd 'filetype detect' end)
      end
    end,
  })

  -- Suggestive character limit for new lines
  vim.opt.textwidth = 90
  vim.opt.colorcolumn = '90'

  -- Don't soft-wrap long lines on screen; they extend past the window edge (scroll sideways with zl / zh)
  vim.o.wrap = false

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true
end

-- ============================================================
-- SECTION 2: KEYMAPS & AUTOCMDS
-- basic keymaps, basic autocmds
-- ============================================================
do
  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`

  -- Clear highlights on search when pressing <Esc> in normal mode
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- TIP: Disable arrow keys in normal mode
  -- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  -- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  -- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  -- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- Keybinds to make split navigation easier.
  --  Use CTRL+<hjkl> to switch between windows
  --
  --  See `:help wincmd` for a list of all window commands
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- Alt+<hjkl> does the same from any mode, including terminal mode (REPLs, :terminal), where
  -- <C-l> etc. must reach the program (e.g. <C-l> clears the console)
  for key, dir in pairs { h = 'left', j = 'lower', k = 'upper', l = 'right' } do
    vim.keymap.set({ 'n', 'i', 't' }, '<M-' .. key .. '>', '<C-\\><C-n><C-w>' .. key, {
      desc = 'Move focus to the ' .. dir .. ' window',
    })
  end

  -- Resize the current window with Ctrl+<arrows> (normal mode only: in insert and terminal mode they keep
  -- jumping by word)
  vim.keymap.set('n', '<C-Up>', '<cmd>resize +2<CR>', { desc = 'Increase window height' })
  vim.keymap.set('n', '<C-Down>', '<cmd>resize -2<CR>', { desc = 'Decrease window height' })
  vim.keymap.set('n', '<C-Left>', '<cmd>vertical resize -2<CR>', { desc = 'Decrease window width' })
  vim.keymap.set('n', '<C-Right>', '<cmd>vertical resize +2<CR>', { desc = 'Increase window width' })

  -- Start typing right away when entering a terminal window (REPL), instead of landing in normal mode
  vim.api.nvim_create_autocmd({ 'TermOpen', 'BufWinEnter', 'WinEnter' }, {
    desc = 'Enter terminal mode when focusing a terminal',
    group = vim.api.nvim_create_augroup('terminal-auto-insert', { clear = true }),
    pattern = 'term://*',
    callback = function() vim.cmd 'startinsert' end,
  })

  -- Give terminal windows a darker background (TermNormal, defined with the colorscheme) so it's clear
  -- where the code ends and the terminal begins
  vim.api.nvim_create_autocmd({ 'TermOpen', 'BufWinEnter' }, {
    desc = 'Darker background for terminal windows',
    group = vim.api.nvim_create_augroup('terminal-background', { clear = true }),
    pattern = 'term://*',
    callback = function()
      vim.wo.winhighlight = 'Normal:TermNormal,NormalNC:TermNormal,SignColumn:TermNormal,EndOfBuffer:TermNormal'
    end,
  })

  -- Desktop notification when a command finishes in a terminal buffer you aren't looking at (Neovim
  -- unfocused, or the terminal not shown in the current tab). Relies on the shell-integration escape codes
  -- that Fedora's /etc/profile.d/vte.sh makes the shell emit: OSC 133;B/C mark the command line and the
  -- start of the command, OSC 133;D;<exit> its end. Ptyxis would act on these itself, but Neovim's
  -- terminal swallows them.
  local nvim_focused = true
  vim.api.nvim_create_autocmd({ 'FocusGained', 'FocusLost' }, {
    desc = 'Track whether Neovim has focus',
    group = vim.api.nvim_create_augroup('terminal-notify-focus', { clear = true }),
    callback = function(ev) nvim_focused = ev.event == 'FocusGained' end,
  })
  vim.api.nvim_create_autocmd('TermRequest', {
    desc = 'Notify when a terminal command finishes out of sight',
    group = vim.api.nvim_create_augroup('terminal-notify', { clear = true }),
    callback = function(ev)
      local seq, buf = ev.data.sequence, ev.buf
      if seq == '\27]133;B' then
        vim.b[buf].term_cmd_pos = ev.data.cursor
      elseif seq == '\27]133;C' then
        vim.b[buf].term_cmd_running = true
      elseif seq:match '^\27%]133;D' and vim.b[buf].term_cmd_running then
        vim.b[buf].term_cmd_running = nil
        local exit, pos = seq:match '^\27%]133;D;(%d+)' or '0', vim.b[buf].term_cmd_pos
        local line = pos and vim.api.nvim_buf_get_lines(buf, pos[1] - 1, pos[1], false)[1]
        local cmd = line and vim.trim(line:sub(pos[2] + 1)) or ''
        local visible = vim.tbl_contains(vim.tbl_map(vim.api.nvim_win_get_buf, vim.api.nvim_tabpage_list_wins(0)), buf)
        if (nvim_focused and visible) or vim.fn.executable 'notify-send' == 0 then return end
        local title = exit == '0' and 'Command finished' or ('Command failed (exit ' .. exit .. ')')
        vim.system { 'notify-send', '-a', 'Neovim', '-i', 'nvim', title, cmd ~= '' and cmd or vim.b[buf].term_title or '' }
      end
    end,
  })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Highlight when yanking (copying) text
  --  Try it with `yap` in normal mode
  --  See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

end

-- ============================================================
-- SECTION 3: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
  -- [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  To inspect plugin state and pending updates, run
  --    :lua vim.pack.update(nil, { offline = true })
  --
  --  To update plugins, run
  --    :lua vim.pack.update()
  --
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
        return
      end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
          run_build(name, { 'make', 'install_jsregexp' }, ev.data.path)
        end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

--- Because most plugins are hosted on GitHub, you can use the helper
--- function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

-- R project helpers shared by the R language server and interactive REPL.
local rproject = require 'custom.rproject'

-- ============================================================
-- SECTION 4: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
  -- [[ Installing and Configuring Plugins ]]
  --
  -- To install a plugin simply call `vim.pack.add` with its git url.
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
  -- You can also have more advanced specs, which we will talk about later.
  --
  -- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
  --
  -- For example, lets say we want to install `guess-indent.nvim` - a plugin for
  -- automatically detecting and setting the indentation.
  -- We first install it from https://github.com/NMAC427/guess-indent.nvim
  -- and then call its `setup()` function to start it with default settings.
  vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  -- Here is a more advanced configuration example that passes options to `gitsigns.nvim`
  --
  -- See `:help gitsigns` to understand what each configuration key does.
  -- Adds git related signs to the gutter, as well as utilities for managing changes
  vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
  local gitsigns = require 'gitsigns'
  gitsigns.setup {
    signs = {
      add = { text = '+' }, ---@diagnostic disable-line: missing-fields
      change = { text = '~' }, ---@diagnostic disable-line: missing-fields
      delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
      topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
      changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
    },
    -- gitsigns.nvim's recommended keymaps:
    on_attach = function(bufnr)
      -- Navigation
      vim.keymap.set('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal { ']c', bang = true }
        else
          gitsigns.nav_hunk 'next'
        end
      end, { desc = 'Jump to next git [c]hange', buf = bufnr })

      vim.keymap.set('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal { '[c', bang = true }
        else
          gitsigns.nav_hunk 'prev'
        end
      end, { desc = 'Jump to previous git [c]hange', buf = bufnr })

      -- Visual mode actions
      vim.keymap.set(
        'v',
        '<leader>hs',
        function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end,
        { desc = 'git [s]tage hunk', buf = bufnr }
      )
      vim.keymap.set(
        'v',
        '<leader>hr',
        function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end,
        { desc = 'git [r]eset hunk', buf = bufnr }
      )
      -- Normal mode actions
      vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
      vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk', buf = bufnr })
      vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer', buf = bufnr })
      vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer', buf = bufnr })
      vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
      vim.keymap.set(
        'n',
        '<leader>hi',
        gitsigns.preview_hunk_inline,
        { desc = 'git preview hunk [i]nline', buf = bufnr }
      )
      vim.keymap.set(
        'n',
        '<leader>hb',
        function() gitsigns.blame_line { full = true } end,
        { desc = 'git [b]lame line', buf = bufnr }
      )
      vim.keymap.set('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index', buf = bufnr })
      vim.keymap.set(
        'n',
        '<leader>hD',
        function() gitsigns.diffthis '~' end,
        { desc = 'git [D]iff against last commit', buf = bufnr }
      )
      vim.keymap.set(
        'n',
        '<leader>hQ',
        function() gitsigns.setqflist 'all' end,
        { desc = 'git hunk [Q]uickfix list (all files in repo)', buf = bufnr }
      )
      vim.keymap.set(
        'n',
        '<leader>hq',
        gitsigns.setqflist,
        { desc = 'git hunk [q]uickfix list (all changes in this file)', buf = bufnr }
      )
      -- Toggles
      vim.keymap.set(
        'n',
        '<leader>tb',
        gitsigns.toggle_current_line_blame,
        { desc = '[T]oggle git show [b]lame line', buf = bufnr }
      )
      vim.keymap.set(
        'n',
        '<leader>tw',
        gitsigns.toggle_word_diff,
        { desc = '[T]oggle git intra-line [w]ord diff', buf = bufnr }
      )
      -- Text object
      vim.keymap.set(
        { 'o', 'x' },
        'ih',
        gitsigns.select_hunk,
        { desc = 'text object [i]nside [h]unk', buf = bufnr }
      )
    end,
  }

  -- Useful plugin to show you pending keybinds.
  vim.pack.add { gh 'folke/which-key.nvim' }
  require('which-key').setup {
    -- Delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },
    -- Document existing key chains
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>r', group = '[R]EPL' },
      { '<leader>rs', desc = '[S]tart/show REPL below' },
      { '<leader>rS', desc = '[S]tart/show REPL on the right' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
    },
  }

  -- [[ Colorscheme ]]
  -- You can easily change to a different colorscheme.
  -- Change the name of the colorscheme plugin below, and then
  -- change the command under that to load whatever the name of that colorscheme is.
  --
  -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
  vim.pack.add { gh 'folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    styles = {
      comments = { italic = false }, -- Disable italics in comments
    },
  }

  -- Load the colorscheme here.
  -- Like many other themes, this one has different styles, and you could load
  -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  vim.cmd.colorscheme 'tokyonight-night'
  -- Keep parameter/type inlay hints subdued, but make their text readable.
  local function set_inlay_hint_highlight()
    vim.api.nvim_set_hl(0, 'LspInlayHint', { fg = '#a9b1d6', bg = '#24283b', italic = true })
  end
  set_inlay_hint_highlight()
  vim.api.nvim_create_autocmd('ColorScheme', { callback = set_inlay_hint_highlight })
  -- Override the Comment group globally
  vim.api.nvim_set_hl(0, 'Comment', { fg = '#ff6b6b', italic = true })
  -- 2. NEW: High-contrast Visual Selection override (Electric Purple/White)
  vim.api.nvim_set_hl(0, 'Visual', { bg = '#3e4a5b', fg = '#ffffff', bold = true })
  -- Darker background for terminal windows (REPLs, :terminal), applied in the TermOpen autocmd below
  vim.api.nvim_set_hl(0, 'TermNormal', { bg = '#111118' })
  -- Lighter "bright black" in terminals: R packages (tibble, cli, ...) print dimmed text in this color, and
  -- tokyonight's #414868 is nearly invisible on the dark terminal background
  vim.g.terminal_color_8 = '#737aa2'
  -- Highlight todo, notes, etc in comments
  vim.pack.add { gh 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = false }
  -- [[ mini.nvim ]]
  --  A collection of various small independent plugins/modules
  vim.pack.add { gh 'nvim-mini/mini.nvim' }

  -- If a nerd font is available, load the icons module for pretty icons in various plugins.
  if vim.g.have_nerd_font then
    require('mini.icons').setup()
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
    MiniIcons.mock_nvim_web_devicons()
  end

  -- Better Around/Inside textobjects
  --
  -- Examples:
  --  - va)  - [V]isually select [A]round [)]paren
  --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
  --  - ci'  - [C]hange [I]nside [']quote
  require('mini.ai').setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12
    -- (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }

  -- Add/delete/replace surroundings (brackets, quotes, etc.)
  --
  -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
  -- - sd'   - [S]urround [D]elete [']quotes
  -- - sr)'  - [S]urround [R]eplace [)] [']
  require('mini.surround').setup()

  -- Simple and easy statusline.
  --  You could remove this setup call if you don't like it,
  --  and try some other statusline plugin
  local statusline = require 'mini.statusline'
  -- Set `use_icons` to true if you have a Nerd Font
  statusline.setup { use_icons = vim.g.have_nerd_font }

  -- You can configure sections in the statusline by overriding their
  -- default behavior. For example, here we set the section for
  -- cursor location to LINE:COLUMN
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  -- ... and there is more!
  --  Check out: https://github.com/nvim-mini/mini.nvim
end

-- ============================================================
-- SECTION 5: SEARCH & NAVIGATION
-- Telescope setup, keymaps, LSP picker mappings
-- ============================================================
do
  -- [[ Fuzzy Finder (files, lsp, etc) ]]
  --
  -- Telescope is a fuzzy finder that comes with a lot of different things that
  -- it can fuzzy find! It's more than just a "file finder", it can search
  -- many different aspects of Neovim, your workspace, LSP, and more!
  --
  -- There are lots of other alternative pickers (like snacks.picker, or fzf-lua)
  -- so feel free to experiment and see what you like!
  --
  -- The easiest way to use Telescope, is to start by doing something like:
  --  :Telescope help_tags
  --
  -- After running this command, a window will open up and you're able to
  -- type in the prompt window. You'll see a list of `help_tags` options and
  -- a corresponding preview of the help.
  --
  -- Two important keymaps to use while in Telescope are:
  --  - Insert mode: <c-/>
  --  - Normal mode: ?
  --
  -- This opens a window that shows you all of the keymaps for the current
  -- Telescope picker. This is really useful to discover what Telescope can
  -- do as well as how to actually do it!

  ---@type (string | vim.pack.Spec)[]
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then
    table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim')
  end

  -- NOTE: You can install multiple plugins at once
  vim.pack.add(telescope_plugins)

  -- See `:help telescope` and `:help telescope.setup()`
  require('telescope').setup {
    -- You can put your default mappings / updates / etc. in here
    --  All the info you're looking for is in `:help telescope.setup()`
    --
    -- defaults = {
    --   mappings = {
    --     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
    --   },
    -- },
    -- pickers = {}
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }

  -- Enable Telescope extensions if they are installed
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  -- See `:help telescope.builtin`
  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  -- Find files. Inside the picker, <M-h> (Alt+h) toggles showing hidden (dotfiles) and gitignored files
  -- (e.g. a gitignored scripts/tmp/) and reopens the search with the text typed so far.
  -- .git/ and bulky generated folders stay excluded even then.
  local function find_files(opts)
    opts = opts or {}
    local cmd = { 'fd', '--type', 'f', '--color', 'never' }
    if opts.hidden then
      vim.list_extend(cmd, { '--hidden', '--no-ignore-vcs' })
      for _, dir in ipairs { '.git', 'renv/library', 'renv/staging', '.venv', '__pycache__', 'node_modules' } do
        vim.list_extend(cmd, { '--exclude', dir })
      end
    end
    builtin.find_files {
      find_command = vim.fn.executable 'fd' == 1 and cmd or nil,
      hidden = opts.hidden,
      no_ignore = opts.hidden,
      default_text = opts.default_text,
      prompt_title = opts.hidden and 'Find Files (+hidden, +ignored)' or 'Find Files',
      attach_mappings = function(prompt_bufnr, map)
        map({ 'i', 'n' }, '<M-h>', function()
          local text = require('telescope.actions.state').get_current_line()
          require('telescope.actions').close(prompt_bufnr)
          find_files { hidden = not opts.hidden, default_text = text }
        end, { desc = 'Toggle hidden files' })
        return true
      end,
    }
  end
  vim.keymap.set('n', '<leader>sf', find_files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<C-p>', find_files, { desc = 'Search Files (same as <leader>sf)' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

  -- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
  -- If you later switch picker plugins, this is where to update these mappings.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf

      -- Find references for the word under your cursor.
      vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })

      -- Jump to the implementation of the word under your cursor.
      -- Useful when your language has ways of declaring types without an actual implementation.
      vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })

      -- Jump to the definition of the word under your cursor.
      -- This is where a variable was first declared, or where a function is defined, etc.
      -- To jump back, press <C-t>.
      vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })

      -- Fuzzy find all the symbols in your current document.
      -- Symbols are things like variables, functions, types, etc.
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })

      -- Fuzzy find all the symbols in your current workspace.
      -- Similar to document symbols, except searches over your entire project.
      vim.keymap.set(
        'n',
        'gW',
        builtin.lsp_dynamic_workspace_symbols,
        { buffer = buf, desc = 'Open Workspace Symbols' }
      )

      -- Jump to the type of the word under your cursor.
      -- Useful when you're not sure what type a variable is and you want to see
      -- the definition of its *type*, not where it was *defined*.
      vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
    end,
  })

  -- Override default behavior and theme when searching
  vim.keymap.set('n', '<leader>/', function()
    -- You can pass additional configuration to Telescope to change the theme, layout, etc.
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })

  -- It's also possible to pass additional configuration options.
  --  See `:help telescope.builtin.live_grep()` for information about particular keys
  vim.keymap.set(
    'n',
    '<leader>s/',
    function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end,
    { desc = '[S]earch [/] in Open Files' }
  )

  -- Shortcut for searching your Neovim configuration files
  vim.keymap.set(
    'n',
    '<leader>sn',
    function() builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true } end,
    { desc = '[S]earch [N]eovim files' }
  )
end

-- ============================================================
-- SECTION 6: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
  -- [[ LSP Configuration ]]
  -- Brief aside: **What is LSP?**
  --
  -- LSP is an initialism you've probably heard, but might not understand what it is.
  --
  -- LSP stands for Language Server Protocol. It's a protocol that helps editors
  -- and language tooling communicate in a standardized fashion.
  --
  -- In general, you have a "server" which is some tool built to understand a particular
  -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
  -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
  -- processes that communicate with some "client" - in this case, Neovim!
  --
  -- LSP provides Neovim with features like:
  --  - Go to definition
  --  - Find references
  --  - Autocompletion
  --  - Symbol Search
  --  - and more!
  --
  -- Thus, Language Servers are external tools that must be installed separately from
  -- Neovim. This is where `mason` and related plugins come into play.
  --
  -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
  -- and elegantly composed help section, `:help lsp-vs-treesitter`

  -- Useful status updates for LSP.
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- NOTE: Remember that Lua is a real programming language, and as such it is possible
      -- to define small helper and utility functions so you don't have to repeat yourself.
      --
      -- In this case, we create a function that lets us more easily define mappings specific
      -- for LSP related items. It sets the mode, buffer and description for us each time.
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      -- Rename the variable under your cursor.
      --  Most Language Servers support renaming across files, etc.
      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

      -- Execute a code action, usually your cursor needs to be on top of an error
      -- or a suggestion from your LSP for this to activate.
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

      -- WARN: This is not Goto Definition, this is Goto Declaration.
      --  For example, in C this would take you to the header.
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      -- The following code creates a keymap to toggle inlay hints in your
      -- code, if the language server you are using supports them. Enable them
      -- by default when the server advertises support.
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
        map(
          '<leader>th',
          function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end,
          '[T]oggle Inlay [H]ints'
        )
      end
    end,
  })

  -- Enable the following language servers
  --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
  --  See `:help lsp-config` for information about keys and how to configure
  ---@type table<string, vim.lsp.Config>
  local servers = {
    clangd = {}, -- C / C++
    neocmake = {}, -- CMakeLists.txt / *.cmake (`cmake` server is broken with pygls 2.x)
    bashls = {}, -- Bash / sh
    -- gopls = {},
    pyright = {}, -- Python
    -- R / R Markdown / Quarto. One server per project, run with the project's R (`.Rbinary`, else `R` on
    -- $PATH) and with the project's renv library first on the library path, so lintr and completion see
    -- the packages the project actually uses. renv's autoloader is skipped because it would hide the
    -- `languageserver` package installed in R's own library (the server would exit with code 1).
    r_language_server = {
      root_dir = function(bufnr, on_dir) on_dir(rproject.root(bufnr) or vim.uv.os_homedir()) end,
      cmd = function(dispatchers, config)
        local root = config.root_dir
        local r_binary = (root and rproject.binary(root)) or 'R'
        local env = { RENV_CONFIG_AUTOLOADER_ENABLED = 'false' }
        local renv_library = root and rproject.renv_library(root, r_binary)
        if renv_library then env.R_LIBS = renv_library end
        return vim.lsp.rpc.start(
          { r_binary, '--no-echo', '-e', 'languageserver::run()' },
          dispatchers,
          { cwd = root, env = env }
        )
      end,
    },
    -- tsc = {},
    --
    -- Some languages (like rust) have entire language plugins that can be useful:
    --    https://github.com/mrcjkb/rustaceanvim
    --
    -- But for many setups, the LSP (`rust_analyzer`) will work just fine
    -- rust_analyzer = {},

    stylua = {}, -- Used to format Lua code

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
      on_init = function(client)
        -- Disable formatting (formatting is done by stylua)
        client.server_capabilities.documentFormattingProvider = false

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if
            path ~= vim.fn.stdpath 'config'
            and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
          then
            return
          end
        end

        local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
    gh 'mason-org/mason-lspconfig.nvim',
    gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  }

  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup {}

  -- Translates between nvim-lspconfig server names and mason.nvim package names
  -- (e.g. lua_ls <-> lua-language-server)
  require('mason-lspconfig').setup {
    -- Change this to true if you want to automatically enable servers that are installed manually
    -- (e.g. via :Mason / :MasonInstall)
    automatic_enable = false,
  }

  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools, you can run
  --    :Mason
  --
  -- You can press `g?` for help in this menu.
  -- r_language_server uses the system R `languageserver` package, so Mason doesn't install it
  local ensure_installed = vim.tbl_filter(
    function(name) return name ~= 'r_language_server' end,
    vim.tbl_keys(servers or {})
  )
  vim.list_extend(ensure_installed, {
    -- You can add other tools here that you want Mason to install
    'markdownlint'
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

-- ============================================================
-- SECTION 7: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]

  local max_line_length = '100'

  vim.pack.add { gh 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = true, -- show why formatting failed instead of silently doing nothing
    format_on_save = function(bufnr)
      -- You can specify filetypes to autoformat on save here:
      local enabled_filetypes = {
        -- lua = true,
        -- python = true,
      }
      if enabled_filetypes[vim.bo[bufnr].filetype] then
        return { timeout_ms = 500 }
      else
        return nil
      end
    end,
    default_format_opts = {
      -- Use external formatters if configured below, otherwise use LSP formatting.
      -- Set to `false` to disable LSP formatting entirely.
      lsp_format = 'fallback',
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = {
      lua = { 'stylua' },
      python = { 'black' },
      r = { 'styler' },
      sh = { 'shfmt' },
    },

    formatters = {
      stylua = {
        prepend_args = { '--column-width', max_line_length },
      },
      black = {
        prepend_args = { '--line-length', max_line_length },
      },
      -- styler runs inside R, so its options go in the R call, not as command-line flags (styler has
      -- no line-length option). --no-init-file skips the project's .Rprofile: in renv projects it
      -- would switch to the renv library, which doesn't have styler.
      styler = {
        args = {
          '--no-init-file',
          '-s',
          '-e',
          'styler::style_file(commandArgs(TRUE), style = styler::tidyverse_style)',
          '--args',
          '$FILENAME',
        },
      },
    },
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
    local buf = vim.api.nvim_get_current_buf()
    require('conform').format({ async = true }, function(err)
      -- The formatter may change the file's indentation (e.g. 4 -> 2 spaces for R), but the indent
      -- width guessed when the file was opened stays the same; re-guess so new lines match
      if not err then pcall(function() require('guess-indent').set_from_buffer(buf, true, true) end) end
    end)
  end, { desc = '[F]ormat buffer' })
end

-- ============================================================
-- SECTION 8: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================
do
  -- [[ Snippet Engine ]]

  -- NOTE: You can also specify plugin using a version range for its git tag.
  --  See `:help vim.version.range()` for more info
  vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
  require('luasnip').setup {}

  -- `friendly-snippets` contains a variety of premade snippets.
  --    See the README about individual language/framework/plugin snippets:
  --    https://github.com/rafamadriz/friendly-snippets
  --
  -- vim.pack.add { gh 'rafamadriz/friendly-snippets' }
  -- require('luasnip.loaders.from_vscode').lazy_load()

  -- [[ Autocomplete Engine ]]
  vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
  require('blink.cmp').setup {
    keymap = {
      -- 'default' (recommended) for mappings similar to built-in completions
      --   <c-y> to accept ([y]es) the completion.
      --    This will auto-import if your LSP supports it.
      --    This will expand snippets if the LSP sent a snippet.
      -- 'super-tab' for tab to accept
      -- 'enter' for enter to accept
      -- 'none' for no mappings
      --
      -- For an understanding of why the 'default' preset is recommended,
      -- you will need to read `:help ins-completion`
      --
      -- No, but seriously. Please read `:help ins-completion`, it is really good!
      --
      -- All presets have the following mappings:
      -- <tab>/<s-tab>: move to right/left of your snippet expansion
      -- <c-space>: Open menu or open docs if already open
      -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
      -- <c-e>: Hide menu
      -- <c-k>: Toggle signature help
      --
      -- See `:help blink-cmp-config-keymap` for defining your own keymap
      -- super-tab: <Tab> accepts the highlighted (or first) item while the menu is open, otherwise jumps to
      -- the next snippet placeholder, otherwise inserts a tab/indent. <C-y> also accepts, as in 'default'
      preset = 'super-tab',
      ['<C-y>'] = { 'select_and_accept', 'fallback' },

      -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
      --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
    },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    completion = {
      -- By default, you may press `<c-space>` to show the documentation.
      -- Optionally, set `auto_show = true` to show the documentation after a delay.
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets' },
      providers = {
        -- Complete relative paths ("./", "data/") from Neovim's working directory (where it was opened, or
        -- :cd), not from the current file's folder. REPLs started by iron run there too, so the paths work
        -- when the line is sent to radian/ipython
        path = { opts = { get_cwd = function() return vim.fn.getcwd() end } },
      },
    },

    snippets = { preset = 'luasnip' },

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- By default, we use the Lua implementation instead, but you may enable
    -- the rust implementation via `'prefer_rust_with_warning'`
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'lua' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },
  }
end

-- ============================================================
-- SECTION 9: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  -- NOTE: You can also specify a branch or a specific commit
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  -- Ensure basic parsers are installed
  local parsers =
    { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if the buffer is valid (might not be after install completes)
    if not vim.api.nvim_buf_is_valid(buf) then return end

    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then return end

    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Treesitter based folds are enabled for all buffers below (see [[ Folding ]])

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  -- Quarto and R Markdown are Markdown with code chunks: parse them with the markdown parser
  -- (highlighting, heading/chunk folds, and the chunks' own language inside them)
  vim.treesitter.language.register('markdown', { 'quarto', 'rmd' })

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the
        -- installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })

  -- [[ Folding ]]
  -- Folds follow each language's structure via treesitter: functions, classes and blocks in
  -- Python/C++/bash/Lua, headings and code chunks in Markdown/Quarto/R Markdown, `{ }` blocks in R
  -- (queries/r/folds.scm). R scripts also fold RStudio/Positron-style sections: a comment ending in 4+
  -- dashes, `=` or `#` ("# Load data ----"), nested by the number of leading #s ("## Subsection ----").
  -- Keys: za toggle fold, zo / zc open / close, zR / zM open / close all. See `:help fold-commands`
  vim.o.foldmethod = 'expr'
  vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  vim.o.foldlevelstart = 99 -- open files with every fold open (unless a saved view says otherwise)
  vim.o.foldtext = '' -- show a closed fold as its first line, with syntax highlighting
  vim.opt.fillchars:append { fold = ' ' }

  -- Section level of each line of an R buffer: the level of the last section header above it.
  -- Header lines are stored negated. Recomputed only when the buffer changes.
  local r_sections = {}
  local function r_section_levels(buf)
    local tick = vim.b[buf].changedtick
    local cached = r_sections[buf]
    if cached and cached.tick == tick then return cached.levels end
    local levels, level = {}, 0
    for lnum, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      local hashes = line:match '^%s*(#+)%s*[^-=#%s].-[-=#][-=#][-=#][-=#]%s*$'
      if hashes then
        level = #hashes
        levels[lnum] = -level
      else
        levels[lnum] = level
      end
    end
    r_sections[buf] = { tick = tick, levels = levels }
    return levels
  end

  -- R fold level: section level plus the treesitter (`{ }` block) level inside the section
  function _G.r_foldexpr()
    local lnum = vim.v.lnum
    local section = r_section_levels(vim.api.nvim_get_current_buf())[lnum] or 0
    if section < 0 then return '>' .. -section end
    local prefix, level = vim.treesitter.foldexpr(lnum):match '^([<>]?)(%d+)$'
    if not level then return tostring(section) end
    return prefix .. (section + tonumber(level))
  end

  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Fold R sections and blocks',
    group = vim.api.nvim_create_augroup('r-folds', { clear = true }),
    pattern = 'r',
    callback = function(ev)
      vim.opt_local.foldexpr = 'v:lua.r_foldexpr()'
      vim.api.nvim_create_autocmd(
        'BufWipeout',
        { buffer = ev.buf, callback = function() r_sections[ev.buf] = nil end }
      )
    end,
  })

  -- Remember which folds are open/closed (and the cursor position) per file across sessions,
  -- stored as views in stdpath('state')/view
  vim.o.viewoptions = 'folds,cursor'
  local remember_folds = vim.api.nvim_create_augroup('remember-folds', { clear = true })
  local function is_file_buffer(buf)
    return vim.bo[buf].buftype == ''
      and vim.api.nvim_buf_get_name(buf) ~= ''
      and vim.fn.filereadable(vim.api.nvim_buf_get_name(buf)) == 1
  end
  vim.api.nvim_create_autocmd({ 'BufWinLeave', 'BufWritePost' }, {
    desc = 'Save folds of the file',
    group = remember_folds,
    callback = function(ev)
      if ev.buf == vim.api.nvim_get_current_buf() and is_file_buffer(ev.buf) then pcall(vim.cmd.mkview) end
    end,
  })
  vim.api.nvim_create_autocmd('BufWinEnter', {
    desc = 'Restore folds of the file',
    group = remember_folds,
    callback = function(ev)
      if is_file_buffer(ev.buf) then pcall(vim.cmd.loadview) end
    end,
  })
end

-- ============================================================
-- SECTION 10: OPTIONAL EXAMPLES / NEXT STEPS
-- kickstart.plugins.* examples
-- ============================================================
do
  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug'
  require 'kickstart.plugins.indent_line'
  require 'kickstart.plugins.lint'
  require 'kickstart.plugins.autopairs'
  require 'kickstart.plugins.neo-tree'

  -- Load personal plugin modules from lua/custom/plugins/.
  require 'custom.plugins'

  -- NOTE: You can add your own plugins, configuration, etc. in `lua/custom/plugins/*.lua`.
  --
  -- `custom.plugins` loads each Lua file in that directory. Their
  -- order is unspecified. If plugins depend on each other, keep them in the same
  -- file and put their `vim.pack.add()` and `setup()` calls in the required order.
  --
  -- If separate modules need a specific order, require them explicitly instead:
  -- require 'custom.plugins.colorscheme'
  -- require 'custom.plugins.ui'
  -- require 'custom.plugins.git'
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
