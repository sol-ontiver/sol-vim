-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- :terminal fails inside the neo-tree window, so run it from the previous window instead
vim.api.nvim_create_autocmd("FileType", {
  pattern = "neo-tree",
  callback = function()
    for _, cmd in ipairs({ "term", "terminal" }) do
      vim.cmd(
        ([[cnoreabbrev <buffer> <expr> %s getcmdtype() ==# ':' && getcmdline() ==# '%s' ? 'wincmd p \| %s' : '%s']]):format(
          cmd,
          cmd,
          cmd,
          cmd
        )
      )
    end
  end,
})
