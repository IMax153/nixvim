{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.typescript;

  oxlintWrapper = pkgs.writeShellScript "oxlint-wrapper" ''
    # Check for local oxlint installation
    LOCAL_OXLINT="$PWD/node_modules/.bin/oxlint"

    if [ -x "$LOCAL_OXLINT" ]; then
      exec "$LOCAL_OXLINT" "$@"
    else
      exec ${lib.getExe pkgs.unstable.oxlint} "$@"
    fi
  '';

  tsgoWrapper = pkgs.writeShellScript "tsgo-wrapper" ''
    SEARCH_DIR="$PWD"

    while [ "$SEARCH_DIR" != "/" ]; do
      LOCAL_BIN="$SEARCH_DIR/node_modules/.bin"

      # Prefer the project's own type checker: tsrs, then the Effect-patched
      # tsc, then tsgo, then the bundled typescript-go.
      if [ -x "$LOCAL_BIN/tsrs" ]; then
        exec "$LOCAL_BIN/tsrs" "$@"
      elif [ -x "$LOCAL_BIN/effect-tsgo" ] && [ -x "$LOCAL_BIN/tsc" ]; then
        exec "$LOCAL_BIN/tsc" "$@"
      elif [ -x "$LOCAL_BIN/tsgo" ]; then
        exec "$LOCAL_BIN/tsgo" "$@"
      fi

      SEARCH_DIR="$(${lib.getExe' pkgs.coreutils "dirname"} "$SEARCH_DIR")"
    done

    exec ${lib.getExe pkgs.typescript-go} "$@"
  '';
in
{
  options.typescript.backend = lib.mkOption {
    type = lib.types.enum [
      "typescript-tools"
      "tsgo"
    ];
    default = "typescript-tools";
    description = "Select the TypeScript LSP backend.";
  };

  config = {
    autoGroups = {
      oxlint_fix = {
        clear = true;
      };
    };

    autoCmd = [
      {
        desc = "Run oxlint --fix on save";
        event = [ "BufWritePost" ];
        group = "oxlint_fix";
        pattern = [
          "*.js"
          "*.jsx"
          "*.ts"
          "*.tsx"
          "*.mjs"
          "*.cjs"
          "*.mts"
          "*.cts"
        ];
        callback = {
          __raw =
            # lua
            ''
              function(args)
                if vim.g.disable_oxlint_fix or vim.b[args.buf].disable_oxlint_fix then
                  return
                end

                local filepath = vim.api.nvim_buf_get_name(args.buf)
                if filepath == "" then return end

                vim.fn.jobstart(
                  { "${oxlintWrapper}", "--fix", filepath },
                  {
                    on_exit = function(_, exit_code)
                      if exit_code == 0 then
                        vim.schedule(function()
                          if vim.api.nvim_buf_is_valid(args.buf) then
                            vim.api.nvim_buf_call(args.buf, function()
                              vim.cmd("checktime")
                            end)
                          end
                        end)
                      end
                    end,
                  }
                )
              end
            '';
        };
      }
    ];

    userCommands = {
      "OxlintFixEnable" = {
        desc = "Enable oxlint fix on save";
        command = {
          __raw =
            # lua
            ''
              function()
                vim.b.disable_oxlint_fix = false
                vim.g.disable_oxlint_fix = false
              end
            '';
        };
      };
      "OxlintFixDisable" = {
        desc = "Disable oxlint fix on save";
        bang = true;
        command = {
          __raw =
            # lua
            ''
              function(args)
                if args.bang then
                  vim.b.disable_oxlint_fix = true
                else
                  vim.g.disable_oxlint_fix = true
                end
              end
            '';
        };
      };
    };

    extraPackages = with pkgs; [
      nodejs_24
      typescript
    ];

    typescript = {
      backend = "tsgo";
    };

    plugins.lsp.servers = {
      biome = {
        enable = true;
      };

      dprint = {
        enable = true;
        extraOptions.workspace_required = true;
      };

      eslint = {
        enable = true;
      };

      oxlint = {
        enable = true;
        package = pkgs.unstable.oxlint;
        cmd = [
          "${oxlintWrapper}"
          "--lsp"
        ];
      };
    }
    // lib.optionalAttrs (cfg.backend == "tsgo") {
      tsgo = {
        enable = true;
        package = pkgs.typescript-go;
        # Start the wrapper from the LSP root (not Neovim's cwd) so it finds
        # the project's node_modules.
        cmd = null;
        extraOptions.cmd = lib.nixvim.mkRaw ''
          function(dispatchers, config)
            return vim.lsp.rpc.start(
              { "${tsgoWrapper}", "--lsp", "--stdio" },
              dispatchers,
              { cwd = config.root_dir }
            )
          end
        '';
        extraOptions.root_dir = lib.nixvim.mkRaw ''
          function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, {
              { "tsconfig.json", "jsconfig.json" },
              { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" },
              { ".git" },
            })

            on_dir(root or vim.fn.getcwd())
          end
        '';
        settings = {
          javascript.inlayHints = {
            enumMemberValues.enabled = false;
            functionLikeReturnTypes.enabled = false;
            parameterNames = {
              enabled = "literals";
              suppressWhenArgumentMatchesName = false;
            };
            parameterTypes.enabled = false;
            propertyDeclarationTypes.enabled = false;
            variableTypes = {
              enabled = false;
              suppressWhenTypeMatchesName = false;
            };
          };

          typescript.inlayHints = {
            enumMemberValues.enabled = false;
            functionLikeReturnTypes.enabled = false;
            parameterNames = {
              enabled = "literals";
              suppressWhenArgumentMatchesName = false;
            };
            parameterTypes.enabled = false;
            propertyDeclarationTypes.enabled = false;
            variableTypes = {
              enabled = false;
              suppressWhenTypeMatchesName = false;
            };
          };
        };
        onAttach.function = ''
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
        '';
      };
    };

    plugins.typescript-tools = lib.mkIf (cfg.backend == "typescript-tools") {
      enable = true;
      settings = {
        on_attach = {
          __raw =
            # lua
            ''
              function(client)
                client.server_capabilities.documentFormattingProvider = false
                client.server_capabilities.documentRangeFormattingProvider = false
              end
            '';
        };

        settings = {
          separate_diagnostic_server = true;
          publish_diagnostic_on = "insert_leave";
          complete_function_calls = true;
          include_completions_with_insert_text = true;
          code_lens = "off";
          disable_member_code_lens = true;
          jsx_close_tag = {
            enable = true;
            filetypes = [
              "javascriptreact"
              "typescriptreact"
            ];
          };

          tsserver_max_memory = 12288;
          tsserver_file_preferences = {
            includeInlayParameterNameHints = "literals";
            includeInlayParameterNameHintsWhenArgumentMatchesName = false;
            includeInlayVariableTypeHints = false;
            includeInlayVariableTypeHintsWhenTypeMatchesName = false;
            includeInlayPropertyDeclarationTypeHints = false;
            includeInlayFunctionParameterTypeHints = false;
            includeInlayEnumMemberValueHints = false;
            includeInlayFunctionLikeReturnTypeHints = false;
          };
          tsserver_format_options = {
            insertSpaceAfterOpeningAndBeforeClosingEmptyBraces = true;
            semicolons = "ignore";
          };
        };
      };
    };
  };
}
