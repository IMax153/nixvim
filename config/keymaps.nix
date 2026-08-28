let
  inherit (import ./utilities.nix) nnoremap vnoremap;
in
{
  keymaps = [
    ##########################################################################
    # General
    ##########################################################################

    # Disabled Keys
    (nnoremap "<space>" "<nop>" "Disable Space Bar")

    # Movement
    (nnoremap "L" "$" "Jump End of [L]ine")
    (nnoremap "H" "^" "Jump Start of [L]ine")
    (nnoremap "j" "jzz" "Vertically Center Cursor Down")
    (nnoremap "k" "kzz" "Vertically Center Cursor Up")
    (nnoremap "gg" "ggzz" "Vertically Center Cursor Start Of File")
    (nnoremap "G" "Gzz" "Vertically Center Cursor End Of File")

    # Redo
    (nnoremap "U" "<C-r>" "Redo")

    # Save Buffer
    (nnoremap "<C-s>" "<cmd>w<cr>" "Save Current Buffer")

    # Turn off highlighted results
    (nnoremap "<leader>no" "<cmd>noh<cr>" "[N]o Highlight")

    # Rebind Escape
    {
      mode = "i";
      key = "jj";
      action = "<Esc>";
      options = {
        desc = "Exit Insert Mode";
        nowait = true;
      };
    }

    # Save and Quit
    {
      mode = "n";
      key = "<leader>w";
      action = "<cmd>w<cr>";
      options = {
        desc = "[W]rite Buffer";
        silent = false;
      };
    }
    {
      mode = "n";
      key = "<leader>q";
      action = "<cmd>q<cr>";
      options = {
        desc = "[Q]uit Buffer";
        silent = false;
      };
    }
    {
      mode = "n";
      key = "<leader>z";
      action = "<cmd>wq<cr>";
      options = {
        desc = "[W]rite [Q]uit Buffer";
        silent = false;
      };
    }

    (vnoremap "<" "<gv" "Visual Mode Outdent")
    (vnoremap ">" ">gv" "Visual Mode Indent")

    ##########################################################################
    # Window Management
    ##########################################################################

    (nnoremap "<leader>w-" "<C-w>s" "Split [W]indow Vertical")
    (nnoremap "<leader>w|" "<C-w>v" "Split [W]indow Horizontal")
    (nnoremap "<leader>wd" "<C-w>c" "Delete [W]indow")
    (nnoremap "<leader>wr" "<C-w>c" "Rotate [W]indow")
    (nnoremap "<leader>=" "<C-w>=" "Resize Windows Equal")
    (nnoremap "<C-j>" {
      __raw =
        # lua
        ''
          function()
            if vim.env.HERDR_ENV == "1" and not vim.env.TMUX then
              require("herdr-splits").move_cursor_down()
            elseif vim.fn.exists(":TmuxNavigateDown") ~= 0 then
              vim.cmd.TmuxNavigateDown()
            else
              vim.cmd.wincmd("j")
            end
          end
        '';
    } "Navigate Window Down")
    (nnoremap "<C-k>" {
      __raw =
        # lua
        ''
          function()
            if vim.env.HERDR_ENV == "1" and not vim.env.TMUX then
              require("herdr-splits").move_cursor_up()
            elseif vim.fn.exists(":TmuxNavigateUp") ~= 0 then
              vim.cmd.TmuxNavigateUp()
            else
              vim.cmd.wincmd("k")
            end
          end
        '';
    } "Navigate Window Up")
    (nnoremap "<C-h>" {
      __raw =
        # lua
        ''
          function()
            if vim.env.HERDR_ENV == "1" and not vim.env.TMUX then
              require("herdr-splits").move_cursor_left()
            elseif vim.fn.exists(":TmuxNavigateLeft") ~= 0 then
              vim.cmd.TmuxNavigateLeft()
            else
              vim.cmd.wincmd("h")
            end
          end
        '';
    } "Navigate Window Left")
    (nnoremap "<C-l>" {
      __raw =
        # lua
        ''
          function()
            if vim.env.HERDR_ENV == "1" and not vim.env.TMUX then
              require("herdr-splits").move_cursor_right()
            elseif vim.fn.exists(":TmuxNavigateRight") ~= 0 then
              vim.cmd.TmuxNavigateRight()
            else
              vim.cmd.wincmd("l")
            end
          end
        '';
    } "Navigate Window Right")

    ##########################################################################
    # Tab Management
    ##########################################################################
    (nnoremap "<leader><tab><tab>" "<cmd>tabnew<cr>" "Open new tab")
    (nnoremap "<leader><tab>d" "<cmd>tabclose<cr>" "Close current tab")
    (nnoremap "<leader>tl" {
      __raw =
        # lua
        ''
          function()
            local current = vim.fn.tabpagenr()
            local total = vim.fn.tabpagenr("$")
            if current == total then
              vim.cmd("tabfirst")
            else
              vim.cmd("tabnext")
            end
          end
        '';
    } "Move to next tab (wraps around)")
    (nnoremap "<leader>th" {
      __raw =
        # lua
        ''
          function()
            local current = vim.fn.tabpagenr()
            if current == 1 then
              vim.cmd("tablast")
            else
              vim.cmd("tabprevious")
            end
          end
        '';
    } "Move to previous tab (wraps around)")

    ##########################################################################
    # Terminal Management
    ##########################################################################
    {
      mode = "t";
      key = "<Esc>";
      action = "<C-\\><C-n>";
      options = {
        desc = "Enter normal mode";
      };
    }
    {
      mode = "t";
      key = "jj";
      action = "<C-\\><C-n>";
      options = {
        desc = "Enter normal mode";
      };
    }
    {
      mode = "t";
      key = "<C-h>";
      action = "<cmd>TmuxNavigateLeft<cr>";
      options = {
        desc = "Move to left window";
      };
    }
    {
      mode = "t";
      key = "<C-l>";
      action = "<cmd>TmuxNavigateRight<cr>";
      options = {
        desc = "Move to right window";
      };
    }
    {
      mode = "t";
      key = "<C-k>";
      action = "<cmd>TmuxNavigateUp<cr>";
      options = {
        desc = "Move to top window";
      };
    }
    {
      mode = "t";
      key = "<C-j>";
      action = "<cmd>TmuxNavigateDown<cr>";
      options = {
        desc = "Move to bottom window";
      };
    }
    {
      mode = "t";
      key = "<Space>";
      action = "<Space>";
      options = {
        desc = "Remove input delay on space in terminal";
      };
    }

    ##########################################################################
    # Plugin Keymaps
    ##########################################################################
    # Conform
    (nnoremap "<leader>f" {
      __raw =
        # lua
        ''
          function()
            require("conform").format({
              async = true,
              timeout_ms = 500,
              lsp_format = "fallback",
            })
          end
        '';
    } "[F]ormat Current Buffer")
  ];
}
