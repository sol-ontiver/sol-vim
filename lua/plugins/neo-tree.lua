return {
  "nvim-neo-tree/neo-tree.nvim",
  init = function()
    -- load neo-tree for `:e <dir>` so it can replace netrw
    vim.api.nvim_create_autocmd("BufEnter", {
      callback = function(ev)
        if vim.v.vim_did_enter == 1 and not package.loaded["neo-tree"] and vim.fn.isdirectory(ev.file) == 1 then
          require("neo-tree")
          require("neo-tree.setup.netrw").hijack()
        end
      end,
    })
    -- netrw defines :Explore at startup, so override it afterwards
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.api.nvim_create_user_command("Explore", function(opts)
          local dir = opts.args ~= "" and vim.fn.expand(opts.args) or LazyVim.root()
          if vim.fn.isdirectory(dir) ~= 1 then
            vim.notify("Explore: not a directory: " .. dir, vim.log.levels.ERROR)
            return
          end
          -- reuse the explorer tab if it still shows its tree
          local prev = vim.api.nvim_get_current_tabpage()
          local tree_win
          for _, t in ipairs(vim.api.nvim_list_tabpages()) do
            if vim.t[t].neo_tree_explore then
              for _, w in ipairs(vim.api.nvim_tabpage_list_wins(t)) do
                if vim.b[vim.api.nvim_win_get_buf(w)].neo_tree_position == "current" then
                  tree_win = w
                  break
                end
              end
              if not tree_win then
                vim.t[t].neo_tree_explore = nil
              end
            end
          end
          if tree_win then
            vim.api.nvim_set_current_win(tree_win)
          else
            vim.cmd.tabnew()
            vim.bo.bufhidden = "wipe"
            vim.t.neo_tree_explore = true
          end
          if prev ~= vim.api.nvim_get_current_tabpage() then
            vim.t.neo_tree_prev_tab = prev
          end
          require("neo-tree.command").execute({ dir = dir, position = "current" })
        end, { force = true, nargs = "?", complete = "dir", desc = "Neo-tree (Root Dir)" })
      end,
    })

    -- same as LazyVim's neo-tree extra: let neo-tree take over `nvim <dir>`
    if vim.fn.isdirectory(vim.fn.argv(0) --[[@as string]]) == 1 then
      vim.api.nvim_create_autocmd("BufEnter", {
        once = true,
        callback = function()
          require("neo-tree")
        end,
      })
    end
  end,
  opts = {
    event_handlers = {
      -- files opened from the :Explore tab go to the previous tab, keeping the tree
      {
        event = "file_open_requested",
        handler = function(args)
          if not vim.t.neo_tree_explore or vim.b.neo_tree_position ~= "current" or args.open_cmd ~= "edit" then
            return
          end
          local explorer = vim.api.nvim_get_current_tabpage()
          local prev = vim.t.neo_tree_prev_tab
          if prev and vim.api.nvim_tabpage_is_valid(prev) then
            vim.api.nvim_set_current_tabpage(prev)
            vim.cmd.edit(vim.fn.fnameescape(args.path))
          else
            vim.cmd.tabnew(vim.fn.fnameescape(args.path))
          end
          vim.t[explorer].neo_tree_prev_tab = vim.api.nvim_get_current_tabpage()
          return { handled = true }
        end,
      },
    },
    filesystem = {
      hijack_netrw_behavior = "open_current",
      filtered_items = {
        visible = true,
        hide_dotfiles = false,
        hide_gitignored = false,
      },
    },
  },
}
