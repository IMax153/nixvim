{
  userCommands = {
    "FormatEnable" = {
      desc = "Enable format on save";
      command = {
        __raw =
          # lua
          ''
            function()
              vim.b.disable_autoformat = false
              vim.g.disable_autoformat = false
            end
          '';
      };
    };
    "FormatDisable" = {
      desc = "Disable format on save";
      bang = true;
      command = {
        __raw =
          # lua
          ''
            function(args)
              if args.bang then
                -- FormatDisable! will disable formatting just for this buffer
                vim.b.disable_autoformat = true
              else
                vim.g.disable_autoformat = true
              end
            end
          '';
      };
    };
  };

  plugins.conform-nvim = {
    enable = true;
    settings = {
      log_level = "debug";
      notify_on_error = false;
      notify_no_formatters = false;
      format_after_save = {
        __raw =
          # lua
          ''
            function(bufnr)
              -- Disable with a global or buffer-local variable
              if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                return
              end
              return {
                lsp_format = "prefer",
                stop_after_first = true,
                timeout_ms = 500,
                async = true,
              }
            end
          '';
      };
      formatters_by_ft =
        let
          js_common = {
            __unkeyed-1 = "vite_plus";
            __unkeyed-2 = "oxfmt";
            __unkeyed-3 = "biome";
            stop_after_first = true;
          };
        in
        {
          javascript = js_common;
          javascriptreact = js_common;
          typescript = js_common;
          typescriptreact = js_common;
        };
      formatters = {
        # Only run oxfmt in projects with an oxfmt config. Conform's default
        # root markers also include vite.config.*, which vite_plus handles.
        oxfmt = {
          require_cwd = true;
          cwd = {
            __raw =
              # lua
              ''
                require("conform.util").root_file({
                  ".oxfmtrc.json",
                  ".oxfmtrc.jsonc",
                  "oxfmt.config.ts",
                })
              '';
          };
        };
        # Biome is on PATH via the biome LSP; without this it formats every
        # JS/TS project that has no other formatter using its own defaults.
        biome = {
          require_cwd = true;
        };
        vite_plus = {
          command = "vp";
          args = [
            "fmt"
            "$FILENAME"
            "--write"
          ];
          stdin = false;
          require_cwd = true;
          cwd = {
            __raw =
              # lua
              ''
                function(_, ctx)
                  return vim.fs.root(ctx.filename, {
                    "vite.config.ts",
                    "vite.config.mts",
                    "vite.config.js",
                    "vite.config.mjs",
                  })
                end
              '';
          };
          condition = {
            __raw =
              # lua
              ''
                function(_, ctx)
                  local root = vim.fs.root(ctx.filename, {
                    "vite.config.ts",
                    "vite.config.mts",
                    "vite.config.js",
                    "vite.config.mjs",
                  })

                  if root == nil then
                    return false
                  end

                  local package_json = root .. "/package.json"
                  if vim.fn.filereadable(package_json) == 1 then
                    local ok, lines = pcall(vim.fn.readfile, package_json)
                    if ok and table.concat(lines, "\n"):find('"vite%-plus"') then
                      return true
                    end
                  end

                  for _, config_file in ipairs({
                    "vite.config.ts",
                    "vite.config.mts",
                    "vite.config.js",
                    "vite.config.mjs",
                  }) do
                    local path = root .. "/" .. config_file
                    if vim.fn.filereadable(path) == 1 then
                      local ok, lines = pcall(vim.fn.readfile, path)
                      if ok and table.concat(lines, "\n"):find("vite%-plus") then
                        return true
                      end
                    end
                  end

                  return false
                end
              '';
          };
        };
      };
    };
  };
}
