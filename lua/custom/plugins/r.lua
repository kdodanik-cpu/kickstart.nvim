-- R/Python/shell REPL integration and R project helpers.
local rproject = require 'custom.rproject'

vim.pack.add { 'https://github.com/Vigemus/iron.nvim' }

-- 2. Configure the REPL settings
local iron = require 'iron.core'

-- radian, started with the project's R binary. The choice made with <leader>rv is stored in
-- a `.Rbinary` file at the project root, so each project remembers its own R version.
-- Without one, radian uses the first `R` on $PATH.
local radian = {
  command = function(meta)
    local cmd = { 'radian' }
    local bufnr = meta and meta.current_bufnr or 0
    local r_binary = rproject.binary(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
    if r_binary then table.insert(cmd, '--r-binary=' .. r_binary) end
    return cmd
  end,
  format = require('iron.fts.common').bracketed_paste,
}

local function pick_r_binary()
  local bufnr = vim.api.nvim_get_current_buf()
  local candidates = rproject.installed_binaries()
  table.insert(candidates, 'Other path...')

  local current = rproject.binary(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
  local prompt = 'R binary for this project' .. (current and (' (now: ' .. current .. ')') or '')
  vim.ui.select(candidates, { prompt = prompt }, function(choice)
    if not choice then return end
    if choice == 'Other path...' then
      choice = vim.fn.input('Path to R: ', '', 'file')
      if choice == '' then return end
      choice = vim.fn.expand(choice)
    end
    local file = vim.fs.joinpath(rproject.root(bufnr) or vim.fn.getcwd(), '.Rbinary')
    vim.fn.writefile({ choice }, file)
    vim.notify('R binary saved to ' .. file)
    -- Restart the running R REPL with the new binary, or start one if there is none
    if not pcall(iron.repl_restart) then vim.cmd 'IronRepl' end
  end)
end

iron.setup {
  config = {
    -- Use iron's built-in definitions: they include the right `format` function
    -- (bracketed paste), so multi-line code arrives in radian/ipython intact.
    repl_definition = {
      sh = require('iron.fts.sh').bash,
      bash = require('iron.fts.sh').bash,
      python = require('iron.fts.python').ipython,
      r = radian,
      rmd = radian,
      quarto = radian,
    },
    -- Real splits (not iron's floating views), so Alt/Ctrl+hjkl can move into them. The first is the
    -- default for IronRepl; each gets a keymap below (toggle_repl_with_cmd_1 / _2)
    repl_open_cmd = {
      require('iron.view').split.horizontal.botright(15), -- 1: below, 15 lines high
      require('iron.view').split.vertical.botright '40%', -- 2: on the right, 40% of the width
    },
  },
  keymaps = {
    send_line = '<leader>sl',
    visual_send = '<leader>sl',
    send_paragraph = '<leader>sp',
    send_file = '<leader>rf',
    send_until_cursor = '<leader>ru',
    interrupt = '<leader>ri',
    exit = '<leader>rq',
    clear = '<leader>rc',
    toggle_repl_with_cmd_1 = '<leader>rs', -- start/show the REPL below
    toggle_repl_with_cmd_2 = '<leader>rS', -- start/show the REPL on the right
  },
}

-- 3. Define shortcuts to easily open or restart the REPL console
vim.keymap.set('n', '<leader>rr', '<cmd>IronRestart<cr>', { desc = 'Restart REPL' })
vim.keymap.set('n', '<leader>rF', '<cmd>IronFocus<cr>', { desc = 'Focus REPL' })
vim.keymap.set('n', '<leader>rh', '<cmd>IronHide<cr>', { desc = 'Hide REPL' })
vim.keymap.set('n', '<leader>rv', pick_r_binary, { desc = 'Pick R [V]ersion for radian' })

-- Open the full R help page in the browser. This uses the active R REPL so it follows
-- the same R version and package libraries as the current interactive session.
vim.keymap.set('n', '<leader>rH', function()
  local topic = vim.fn.expand '<cword>'
  if topic == '' then return vim.notify('No R help topic under the cursor', vim.log.levels.WARN) end
  iron.send('r', { ('utils::help(%q, help_type = "html")'):format(topic) })
end, { desc = 'Open R help for symbol in browser' })

vim.keymap.set('n', '<leader>rP', function()
  local package = vim.fn.input 'R package help: '
  if package == '' then return end
  iron.send('r', { ('utils::help(package = %q, help_type = "html")'):format(package) })
end, { desc = 'Open R package help in browser' })

-- 4. Send code like RStudio/Positron: <CR> (Enter) in normal mode sends the whole statement under the
-- cursor (a multi-line call, pipe chain, function definition, ...) and moves to the next statement;
-- in visual mode it sends the selection. Works in R, Python and shell scripts and in the R/Python
-- chunks of Quarto/R Markdown, which go to the REPL of the chunk's language. (RStudio's Ctrl+Enter
-- can't be used: the GNOME terminal sends it as a plain Enter.)
local repl_ft_for_lang = { r = 'r', python = 'python', bash = 'sh' }

-- Language tree (script or injected code chunk) at a buffer position, and the REPL filetype for it
local function repl_target(buf, row, col)
  local ok, parser = pcall(vim.treesitter.get_parser, buf)
  if not ok or not parser then return nil end
  parser:parse(true)
  local ltree = parser:language_for_range { row, col, row, col }
  return ltree, repl_ft_for_lang[ltree:lang()]
end

local function send_statement()
  local buf = vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local col = ((vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ''):find '%S' or 1) - 1
  local ltree, ft = repl_target(buf, row, col)
  local tree = ft and ltree:tree_for_range({ row, col, row, col }, { ignore_injections = true })
  if not tree then return vim.cmd 'normal! +' end -- not code: behave like a plain Enter

  -- Top-level statements of the script/chunk as {start_row, start_col, end_row}, without comments
  local statements = {}
  for node in tree:root():iter_children() do
    if node:named() and node:type() ~= 'comment' then
      local sr, sc, er, ec = node:range()
      if ec == 0 and er > sr then er = er - 1 end -- range ending at the start of the next line
      table.insert(statements, { sr, sc, er })
    end
  end

  -- The statement on the cursor line, or the next one below (on blank lines and comments)
  local current, next_statement
  for _, s in ipairs(statements) do
    if not current and s[3] >= row then
      current = s
    elseif current and s[1] > current[3] then
      next_statement = s
      break
    end
  end
  if not current then return vim.cmd 'normal! +' end

  local lines = vim.api.nvim_buf_get_lines(buf, current[1], current[3] + 1, false)
  pcall(require('iron.marks').set, {
    from_line = current[1],
    from_col = 0,
    to_line = current[3],
    to_col = math.max(#lines[#lines] - 1, 0),
  })
  iron.send(ft, lines)

  if next_statement then
    vim.api.nvim_win_set_cursor(0, { next_statement[1] + 1, next_statement[2] })
  else
    vim.api.nvim_win_set_cursor(0, { math.min(current[3] + 2, vim.api.nvim_buf_line_count(buf)), 0 })
  end
end

local function send_selection()
  local lines = iron.mark_visual() -- leaves visual mode and returns the selected text
  local start = vim.api.nvim_buf_get_mark(0, '<')
  local _, ft = repl_target(0, start[1] - 1, start[2])
  if lines and #lines > 0 then iron.send(ft, lines) end
end

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Send statement/selection to the REPL with Enter',
  group = vim.api.nvim_create_augroup('repl-send-enter', { clear = true }),
  pattern = { 'r', 'rmd', 'quarto', 'python', 'sh', 'bash' },
  callback = function(ev)
    vim.keymap.set('n', '<CR>', send_statement, { buffer = ev.buf, desc = 'Send statement to REPL and move on' })
    vim.keymap.set('x', '<CR>', send_selection, { buffer = ev.buf, desc = 'Send selection to REPL' })
  end,
})
