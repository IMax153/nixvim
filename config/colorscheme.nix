{
  colorschemes = {
    catppuccin = {
      enable = true;
      settings = {
        flavour = "macchiato";
        no_bold = true;
        no_italic = true;
        custom_highlights.__raw = ''
          function(colors)
            return {
              DiagnosticUnderlineError = { sp = colors.red, style = { "undercurl" } },
              DiagnosticUnderlineWarn = { sp = colors.yellow, style = { "undercurl" } },
              DiagnosticUnderlineInfo = { sp = colors.sky, style = { "undercurl" } },
              DiagnosticUnderlineHint = { sp = colors.teal, style = { "undercurl" } },
              DiagnosticUnderlineOk = { sp = colors.green, style = { "undercurl" } },
            }
          end
        '';
        integrations = {
          blink_cmp = true;
          gitsigns = true;
          indent_blankline = {
            enabled = false;
            scope_color = "sapphire";
            colored_indent_levels = false;
          };
          symbols_outline = true;
          telescope = true;
          treesitter = true;
          treesitter_context = true;
        };
      };
    };
  };
}
