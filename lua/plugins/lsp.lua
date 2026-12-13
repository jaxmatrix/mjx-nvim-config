-- LSP.
--
-- Neovim 0.12 reads ~/.config/nvim/lsp/<server>.lua automatically as a
-- vim.lsp.config entry. So there is no lspconfig.setup{} anywhere here --
-- nvim-lspconfig is present only for the default `cmd` / `root_markers` /
-- `filetypes` data its own lsp/ directory provides, which ours extends.
--
-- Enabling is explicit per server (below) rather than via mason-lspconfig's
-- automatic_enable, so that a stray Mason install never silently starts
-- attaching a server to your buffers.
--
-- Buffer-local LSP keymaps live in lua/core/autocmds.lua (LspAttach).

-- Servers to enable, mapped to the Mason package that provides them.
local SERVERS = {
  basedpyright = "basedpyright",
  ruff = "ruff",
  vtsls = "vtsls",
  yamlls = "yaml-language-server",
  dockerls = "dockerfile-language-server",
  docker_compose_language_service = "docker-compose-language-service",
  cssls = "css-lsp",
  bashls = "bash-language-server",
  gopls = "gopls",
  lua_ls = "lua-language-server",
  clangd = "clangd", -- C / C++ / CUDA
  jsonls = "json-lsp",
  taplo = "taplo",
  -- rust_analyzer is deliberately absent: rustaceanvim owns it (plugins/lang.lua)
  -- fish_lsp is installed globally via npm, not Mason (see below)
}

-- Linters and formatters Mason should provide. Anything already on $PATH from
-- the system (shellcheck, prettierd, biome, stylua, rustfmt) is not repeated.
local TOOLS = {
  "hadolint", -- Dockerfile lint; not packaged in apt
  "shfmt", -- shell format
  "gofumpt", -- stricter gofmt
  "goimports",
  "golangci-lint",
  "yamllint",
  -- C/C++ formatting. clangd's built-in formatter is disabled so that this
  -- and CI agree; clang-tidy diagnostics come from clangd itself.
  "clang-format",
}

return {
  -- Config data source only. Never call .setup() on this.
  { "neovim/nvim-lspconfig", event = { "BufReadPre", "BufNewFile" } },

  {
    "mason-org/mason.nvim",
    version = "^2", -- v2 is the Neovim 0.11+ line; v1 does not understand vim.lsp.config
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason (LSP installer)" } },
    build = ":MasonUpdate",
    opts = {
      ui = { border = "rounded", backdrop = 100 },
      -- Prefer the system binary when one exists (rust-analyzer, prettierd).
      PATH = "append",
    },
  },

  {
    "mason-org/mason-lspconfig.nvim",
    version = "^2",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    opts = {
      ensure_installed = vim.tbl_filter(function(pkg)
        -- Mason has no linux-arm64 clangd build; those machines use the distro
        -- package (apt clangd), which Mason's PATH = "append" already prefers.
        local u = vim.uv.os_uname()
        return not (pkg == "clangd" and u.sysname == "Linux" and (u.machine == "aarch64" or u.machine == "arm64"))
      end, vim.tbl_values(SERVERS)),
      -- We enable servers ourselves, below.
      automatic_enable = false,
    },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)

      require("mason-tool-installer").setup({
        ensure_installed = TOOLS,
        run_on_start = true,
        start_delay = 3000, -- let the UI settle before any download begins
        auto_update = false,
      })

      -- Advertise blink.cmp's richer completion capabilities if it is loaded.
      local ok, blink = pcall(require, "blink.cmp")
      if ok then
        vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities({}, true) })
      end

      -- Common defaults for every server.
      vim.lsp.config("*", {
        root_markers = { ".git" },
      })

      -- IMPORTANT: Neovim merges every `lsp/<name>.lua` it finds on the
      -- runtimepath in rtp *order*, with later entries winning. ~/.config/nvim
      -- comes before plugins, so nvim-lspconfig's own lsp/<name>.lua silently
      -- overwrites ours -- our `cmd`, `on_attach` and `before_init` would just
      -- vanish. Explicit vim.lsp.config() calls outrank every rtp file, so
      -- re-apply our files here to make ours authoritative.
      local config_dir = vim.fn.stdpath("config") .. "/lsp/"
      for _, path in ipairs(vim.fn.glob(config_dir .. "*.lua", false, true)) do
        local name = vim.fn.fnamemodify(path, ":t:r")
        local ok, cfg = pcall(dofile, path)
        if ok and type(cfg) == "table" then
          vim.lsp.config(name, cfg)
        elseif not ok then
          vim.notify(("lsp/%s.lua failed to load: %s"):format(name, cfg), vim.log.levels.ERROR)
        end
      end

      local servers = vim.tbl_keys(SERVERS)
      if vim.fn.executable("fish-lsp") == 1 then
        table.insert(servers, "fish_lsp")
      end
      vim.lsp.enable(servers)
    end,
  },

  -- Full Neovim API types and lazy-loaded plugin sources for lua_ls. Only
  -- attaches inside Lua files, so it costs nothing elsewhere.
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
        { path = "lazy.nvim", words = { "LazyVim" } },
      },
    },
  },
}
