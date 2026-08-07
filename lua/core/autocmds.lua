-- Autocommands: LSP attach, treesitter enable, the bigfile guard, and small QoL.

local function augroup(name)
  return vim.api.nvim_create_augroup("core_" .. name, { clear = true })
end

-- ---------------------------------------------------------------------------
-- Bigfile guard
-- ---------------------------------------------------------------------------
-- The single most effective fix for "Neovim gets stuck opening a file".
-- A large or minified file gets no treesitter, no LSP, no syntax, no undo.
-- snacks.bigfile does something similar, but this runs at BufReadPre -- before
-- any plugin has a chance to attach -- and is the authoritative flag other
-- parts of the config check via vim.b.bigfile.

local BIGFILE_BYTES = 1.5 * 1024 * 1024 -- 1.5 MB
local LONGLINE_COLS = 10000

vim.api.nvim_create_autocmd("BufReadPre", {
  group = augroup("bigfile"),
  callback = function(ev)
    local path = vim.api.nvim_buf_get_name(ev.buf)
    if path == "" then
      return
    end

    local stat = vim.uv.fs_stat(path)
    local big = stat and stat.size > BIGFILE_BYTES or false

    -- A 200 KB single-line minified bundle is worse than a 2 MB source file.
    if not big and stat and stat.size > 64 * 1024 then
      local f = io.open(path, "r")
      if f then
        local chunk = f:read(LONGLINE_COLS + 1) or ""
        f:close()
        if #chunk > LONGLINE_COLS and not chunk:find("\n") then
          big = true
        end
      end
    end

    if not big then
      return
    end

    vim.b[ev.buf].bigfile = true
    vim.b[ev.buf].disable_autoformat = true

    -- Syntax has to be turned off on FileType, not BufReadPost: the syntax
    -- ftplugin runs *after* BufReadPost and would switch it straight back on.
    vim.api.nvim_create_autocmd("FileType", {
      buffer = ev.buf,
      once = true,
      callback = function()
        vim.bo[ev.buf].syntax = "off"
      end,
    })

    vim.api.nvim_create_autocmd("BufReadPost", {
      buffer = ev.buf,
      once = true,
      callback = function()
        vim.bo[ev.buf].swapfile = false
        vim.bo[ev.buf].undolevels = -1
        vim.wo.foldmethod = "manual"
        vim.wo.list = false
        vim.wo.wrap = false
        vim.wo.spell = false
        vim.notify(
          ("Large file (%s) -- treesitter, LSP and syntax disabled"):format(
            stat and require("core.util").human_size(stat.size) or "?"
          ),
          vim.log.levels.WARN
        )
      end,
    })
  end,
})

-- ---------------------------------------------------------------------------
-- Treesitter: enable per-buffer, skipping bigfiles
-- ---------------------------------------------------------------------------
-- Neovim 0.12 has treesitter in core, but nothing turns it on automatically for
-- languages beyond the bundled few. nvim-treesitter's `main` branch only
-- installs parsers/queries -- starting the highlighter is on us.

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("treesitter"),
  callback = function(ev)
    if vim.b[ev.buf].bigfile then
      return
    end

    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then
      return
    end

    -- Returns nil (not an error) in 0.12 when no parser is installed.
    local ok = pcall(vim.treesitter.start, ev.buf, lang)
    if not ok then
      return
    end

    -- Treesitter-aware indentation, where the language ships an indents query.
    if vim.treesitter.query.get(lang, "indents") then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- ---------------------------------------------------------------------------
-- LSP: buffer-local keymaps and capability-gated features
-- ---------------------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
  group = augroup("lsp_attach"),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end

    -- Never let a server attach to a bigfile buffer.
    if vim.b[ev.buf].bigfile then
      vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
      return
    end

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = "LSP: " .. desc })
    end

    map("n", "gd", vim.lsp.buf.definition, "Goto definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
    map("n", "gr", vim.lsp.buf.references, "References")
    map("n", "gI", vim.lsp.buf.implementation, "Goto implementation")
    map("n", "gy", vim.lsp.buf.type_definition, "Goto type definition")
    map("n", "K", function()
      vim.lsp.buf.hover({ border = "rounded" })
    end, "Hover")
    map({ "n", "i" }, "<C-s>", function()
      vim.lsp.buf.signature_help({ border = "rounded" })
    end, "Signature help")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>cA", function()
      vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
    end, "Source action")

    -- Highlight other references to the symbol under the cursor.
    if client:supports_method("textDocument/documentHighlight") then
      local hl_group = vim.api.nvim_create_augroup("lsp_highlight_" .. ev.buf, { clear = true })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        group = hl_group,
        buffer = ev.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = hl_group,
        buffer = ev.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end

    -- Inlay hints off by default (they shift text around); toggle with <leader>uh.
    if client:supports_method("textDocument/inlayHint") then
      map("n", "<leader>uh", function()
        local on = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
        vim.lsp.inlay_hint.enable(not on, { bufnr = ev.buf })
      end, "Toggle inlay hints")
    end

    -- Folding from the language server, where available (0.11+).
    if client:supports_method("textDocument/foldingRange") then
      vim.wo[vim.api.nvim_get_current_win()][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
    end
  end,
})

-- Tidy up the per-buffer highlight groups when a client goes away.
vim.api.nvim_create_autocmd("LspDetach", {
  group = augroup("lsp_detach"),
  callback = function(ev)
    pcall(vim.api.nvim_del_augroup_by_name, "lsp_highlight_" .. ev.buf)
    vim.lsp.buf.clear_references()
  end,
})

-- ---------------------------------------------------------------------------
-- Quality of life
-- ---------------------------------------------------------------------------

-- Briefly highlight what was yanked.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("yank_highlight"),
  callback = function()
    vim.hl.on_yank({ higroup = "Visual", timeout = 120 })
  end,
})

-- Reopen a file at the line you left it on.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_position"),
  callback = function(ev)
    if vim.b[ev.buf].restored or vim.bo[ev.buf].buftype ~= "" then
      return
    end
    vim.b[ev.buf].restored = true
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
      vim.cmd("normal! zz")
    end
  end,
})

-- Close throwaway windows with plain `q`.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "help",
    "man",
    "qf",
    "checkhealth",
    "lspinfo",
    "startuptime",
    "notify",
    "query",
    "grug-far-help",
    "fugitiveblame",
    "gitsigns-blame",
  },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end,
})

-- Create missing parent directories on :w.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("mkdir"),
  callback = function(ev)
    if ev.match:match("^%w%w+://") then
      return
    end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(ev.match) or ev.match, ":p:h"), "p")
  end,
})

-- Wrap + spell in prose buffers only.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("prose"),
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.linebreak = true
  end,
})

-- Pick the file back up if it changed on disk (git checkout, formatter, etc).
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- Resize splits when the terminal window changes size.
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize"),
  callback = function()
    local tab = vim.api.nvim_get_current_tabpage()
    vim.cmd("tabdo wincmd =")
    vim.api.nvim_set_current_tabpage(tab)
  end,
})
