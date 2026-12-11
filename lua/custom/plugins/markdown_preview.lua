-- Live Markdown preview in the browser, with updates as the buffer changes.
-- Ask Firefox to open a separate window instead of reusing an existing tab.
vim.g.mkdp_browser = { 'firefox', '--new-window' }

vim.pack.add { 'https://github.com/sammaji/markdown-preview.nvim' }

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-markdown-preview', { clear = true }),
  pattern = 'markdown',
  callback = function(ev)
    vim.keymap.set('n', '<leader>mp', '<cmd>MarkdownPreviewToggle<CR>', {
      buffer = ev.buf,
      desc = 'Toggle Markdown [P]review',
    })
  end,
})
