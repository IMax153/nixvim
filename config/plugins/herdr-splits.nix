{ pkgs, ... }:
{
  extraPlugins = [
    pkgs.vimPlugins.herdr-splits-nvim
  ];

  extraConfigLua = ''
    if vim.env.HERDR_ENV == "1" then
      local splits = require("herdr-splits")

      splits.setup({
        auto_sync_herdr = true,
      })

      vim.keymap.set("n", "<C-h>", splits.move_cursor_left, {
        desc = "Navigate left",
      })
      vim.keymap.set("n", "<C-j>", splits.move_cursor_down, {
        desc = "Navigate down",
      })
      vim.keymap.set("n", "<C-k>", splits.move_cursor_up, {
        desc = "Navigate up",
      })
      vim.keymap.set("n", "<C-l>", splits.move_cursor_right, {
        desc = "Navigate right",
      })
    end
  '';
}
