return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        html = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        less = { "prettier" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        vue = { "prettier" },
      },
      formatters = {
        -- Conform's built-in formatter prefers node_modules/.bin/prettier,
        -- then falls back to prettier on PATH (provided by Mason).
        prettier = {
          cwd = function(self, ctx)
            return require("conform.formatters.prettier").cwd(self, ctx)
              or vim.fs.root(ctx.dirname, { ".prettierignore", "package.json", ".git" })
              or ctx.dirname
          end,
          prepend_args = function(_, ctx)
            -- Keep ignores effective when Neovim was started outside the
            -- project or a nested Prettier config changes the formatter cwd.
            local ignore = vim.fs.find(".prettierignore", { path = ctx.dirname, upward = true, type = "file" })[1]
            return ignore and { "--ignore-path", ignore } or {}
          end,
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = { ensure_installed = { "prettier" } },
  },
  {
    "AstroNvim/astrolsp",
    optional = true,
    opts = function(_, opts)
      -- mason-lspconfig v2+ enables `vue_ls` (whose nvim-lspconfig default already
      -- forwards `tsserver/request` to `vtsls` with retries); drop the stale `volar` entry.
      if opts.config then opts.config.volar = nil end
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    optional = true,
    opts = function(_, opts)
      -- Replace the removed `volar` server name from the pinned Vue pack with `vue_ls`
      -- so setup checks and mason-lspconfig mappings resolve `vue-language-server`.
      local servers, seen = {}, {}
      for _, server in ipairs(opts.ensure_installed or {}) do
        local normalized = server == "volar" and "vue_ls" or server
        if not seen[normalized] then
          seen[normalized] = true
          servers[#servers + 1] = normalized
        end
      end
      opts.ensure_installed = servers
    end,
  },
}
