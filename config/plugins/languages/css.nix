let
  jsPatterns = [
    "clsx%(([^)]+)%)"
    "cn%(([^)]+)%)"
    "^(?:h|ih)\\.Class$"
  ];
in
{
  plugins.tailwind-tools = {
    enable = false;
    settings = {
      extension = {
        patterns = {
          javascript = jsPatterns;
          javascriptreact = jsPatterns;
          typescript = jsPatterns;
          typescriptreact = jsPatterns;
        };
      };
    };
  };

  plugins.lsp.servers = {
    tailwindcss = {
      enable = true;
      settings = {
        tailwindCSS = {
          classFunctions = jsPatterns;
        };
      };
    };
  };
}
