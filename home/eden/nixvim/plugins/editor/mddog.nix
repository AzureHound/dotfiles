{
  keymaps = [
    {
      mode = "n";
      key = "<leader>mp";
      action = "<cmd>Mddog<cr>";
      options.desc = "Toggle mddog preview";
    }
  ];

  extraConfigLua = ''
        local mddog_win_id = nil

        local function run(cmd)
          local result = vim.system(cmd, { text = true }):wait()
          if result.code ~= 0 then
            error(result.stderr ~= "" and result.stderr or (cmd[1] .. " failed"), 0)
          end
          return result.stdout
        end

        local function kitty_cmd(args)
          local env = vim.env
          local cmd = { "kitten", "@" }
          if env.KITTY_LISTEN_ON and env.KITTY_LISTEN_ON ~= "" then
            vim.list_extend(cmd, { "--to", env.KITTY_LISTEN_ON })
          end
          return vim.list_extend(cmd, args)
        end

        local function close_existing()
          if vim.env.KITTY_WINDOW_ID and mddog_win_id then
            local id = mddog_win_id
            mddog_win_id = nil
            return pcall(run, kitty_cmd({ "close-window", "--match", "id:" .. id }))
          end
          return false
        end

        local function open_split(file)
          local env = vim.env
          if env.KITTY_WINDOW_ID then
            run(kitty_cmd({ "goto-layout", "splits" }))
            local out = run(kitty_cmd({ "launch", "--location=vsplit", "--keep-focus", "mdd", file }))
            mddog_win_id = vim.trim(out):match("^(%d+)$")
          elseif env.TMUX then
            run({ "tmux", "split-window", "-h", "-d", "mdd", file })
          elseif vim.fn.has("mac") == 1 and env.TERM_PROGRAM == "ghostty" then
            local q = '"' .. ("mdd " .. vim.fn.shellescape(file)):gsub("\\", "\\\\"):gsub('"', '\\"') .. '"'
            run({
              "osascript",
              "-e",
              ([[
    tell application "Ghostty"
      set t to focused terminal of selected tab of front window
      set c to new surface configuration
      set command of c to %s
      split t direction right with configuration c
      focus t
    end tell]]):format(q),
            })
          else
            error("run Neovim inside kitty, tmux, or Ghostty on macOS", 0)
          end
        end

        vim.api.nvim_create_user_command("Mddog", function()
          if close_existing() then
            return
          end
          local file = vim.api.nvim_buf_get_name(0)
          if file == "" then
            return vim.notify("Mddog: save the buffer to a file first", vim.log.levels.WARN)
          end
          vim.cmd("silent! update")
          local ok, err = pcall(open_split, file)
          if not ok then
            vim.notify("Mddog: " .. err, vim.log.levels.ERROR)
          end
        end, {})
  '';
}
