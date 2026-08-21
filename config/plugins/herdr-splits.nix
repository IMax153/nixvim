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
    end
  '';
}
