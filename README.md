# Neovim

A fast, quiet Neovim 0.12 configuration. ~40 ms startup, 37 plugins of which only 7 load eagerly.

**[KEYBINDINGS.md](./KEYBINDINGS.md)** has every mapping and how to change them.

---

## Languages

Twelve languages, each with syntax highlighting, a language server, diagnostics, and format-on-save.

| Language | Server | Diagnostics from | Formatter |
|---|---|---|---|
| Python | `basedpyright` + `ruff` | both (venv-aware) | `ruff` (fix, format, organise imports) |
| TypeScript / JS | `vtsls` | tsserver + `eslint_d`¹ | `biome` if the project uses it, else `prettierd` |
| Rust | `rust-analyzer` (rustaceanvim) | rust-analyzer + clippy | `rustfmt` |
| Go | `gopls` | gopls + `golangci-lint` | `goimports` + `gofumpt` |
| C / C++ | `clangd` | clangd + clang-tidy | `clang-format` |
| Lua | `lua_ls` + lazydev | lua_ls | `stylua` |
| YAML | `yamlls` + SchemaStore | yamlls + `yamllint` | `prettierd` |
| Docker | `dockerls`, `docker-compose-langserver` | `hadolint` | — |
| CSS / SCSS / Sass | `cssls` | cssls + `stylelint`¹ | `prettierd` |
| Bash / sh | `bashls` | `shellcheck` | `shfmt` |
| Fish | `fish-lsp` | `fish -n` | `fish_indent` |
| JSON / TOML | `jsonls` + SchemaStore, `taplo` | schema validation | `prettierd` / `taplo` |

¹ Only runs when the project actually has that tool's config file — so it never errors in a repo
that doesn't use it.

---

## Layout

```
~/.config/nvim/
├── init.lua                 Entry point. Enables vim.loader, then requires core/*.
├── lua/
│   ├── core/
│   │   ├── env.lua          Environment detection (venv, node_modules, profile, project root)
│   │   ├── options.lua      Editor options, diagnostics config, leader key
│   │   ├── filetypes.lua    Filetype detection Neovim doesn't cover (Dockerfile.*, compose.*)
│   │   ├── keymaps.lua      Global, plugin-independent keymaps
│   │   ├── autocmds.lua     Bigfile guard, treesitter start, LSP keymaps, QoL
│   │   ├── util.lua         Shared helpers (git default-branch resolution, human sizes)
│   │   └── lazy.lua         lazy.nvim bootstrap + performance settings
│   ├── profiles/            Machine/context profiles — see "Profiles" below
│   └── plugins/             One file per concern; every file returns a lazy.nvim spec list
├── lsp/                     One file per language server (Neovim 0.12 reads these automatically)
├── after/ftplugin/          Per-filetype options (indent width, colorcolumn, …)
├── snippets/                Your own snippets, VSCode JSON format
├── KEYBINDINGS.md
└── README.md
```

Load order: `vim.loader` → `core.env` → `core.options` → `core.filetypes` → `core.keymaps` →
`core.autocmds` → `core.lazy` (which loads the profile, then plugin specs).

---

## Environment detection

`lua/core/env.lua` works out what environment you're in and adapts. Nothing in it runs at startup;
each lookup happens the first time something asks and is then cached per project root (invalidated
on `:cd`).

### Python interpreter

Resolved in this order, then handed to `basedpyright` and `ruff`:

`$VIRTUAL_ENV` → `$CONDA_PREFIX` → `<root>/.venv` → `<root>/venv` → `<root>/.env` → `uv python find`
→ `poetry env info -p` → `pyenv which python` → system `python3`

The first five are filesystem checks; the shell-outs only run if those come up empty. Check what
it picked with:

```vim
:lua =require("core.env").python()
```

### Node tools

`env.node_bin("prettier")` walks up from the current file looking for `node_modules/.bin/prettier`
before falling back to the global one. Both conform and nvim-lint route through it, so a repo's
pinned prettier/eslint/biome always wins — the editor formats the way CI does.

### Per-project config (`exrc`)

`vim.o.exrc` is on. A repo can ship a `.nvim.lua` with its own overrides:

```lua
-- .nvim.lua in a project root
vim.b.disable_autoformat = true                  -- this repo formats in CI, not the editor
vim.lsp.config("basedpyright", {
  settings = { basedpyright = { analysis = { typeCheckingMode = "strict" } } },
})
```

Neovim 0.12 prompts once per file and remembers your answer, so this is safe in cloned repos.

### Profiles

`env.profile` is `$NVIM_PROFILE`, or `ssh` when `$SSH_TTY`/`$SSH_CONNECTION` is set, or `default`.
It loads `lua/profiles/<name>.lua`, which can disable plugins and override options:

```lua
-- lua/profiles/work.lua
local M = {}
M.disable = { "octo.nvim" }          -- plugin names to skip entirely
function M.setup()
  vim.opt.colorcolumn = "100"
end
return M
```

Then `NVIM_PROFILE=work nvim`, or export it in your shell rc. The bundled `ssh` profile turns off
cursorline and relative numbers (each repaints on every cursor move, which is expensive over a
remote link), raises `updatetime`, drops octo and emoji, and switches the clipboard to OSC 52.

The `pvm` profile (dev box, set via `NVIM_PROFILE=pvm` in its fish host file) keeps the full
feature set even over SSH; only the OSC 52 clipboard, which follows `$SSH_TTY`, still applies.

### Filetype-lazy loading

Every language's server, linter and formatter is bound to lazy.nvim's `ft` key. Opening a `.py`
file loads only the Python chain — nothing Rust or TypeScript related is ever read.

---

## Adding a language

Six places, all small. Using Ruby as the example:

**1. Parser** — `lua/plugins/treesitter.lua`, add `"ruby"` to the `PARSERS` list, then `:TSInstall ruby`.

**2. Language server** — create `lsp/ruby_lsp.lua`:

```lua
return {
  cmd = { "ruby-lsp" },
  filetypes = { "ruby" },
  root_markers = { "Gemfile", ".git" },
  settings = {},
}
```

**3. Enable it** — `lua/plugins/lsp.lua`, add to the `SERVERS` table
(`ruby_lsp = "ruby-lsp"` — key is the server name, value is the Mason package).

**4. Formatter** — `lua/plugins/format.lua`, add to `formatters_by_ft`:
`ruby = { "rubocop" }`.

**5. Linter** — `lua/plugins/lint.lua`, add to `linters_by_ft` if the server doesn't already
report the diagnostics you want. If the linter needs project config to make sense, add it to the
`conditional` table instead so it stays quiet in repos that don't use it.

**6. Indentation** — `after/ftplugin/ruby.lua` if the defaults are wrong.

Restart, then `:Mason` to confirm the server installed.

### C/C++ note

`clangd` needs a compilation database to be accurate. Generate one:

- **CMake** — `cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -B build` and symlink
  `build/compile_commands.json` to the project root
- **Make** — `bear -- make`
- **Anything else** — a `compile_flags.txt` with one flag per line

Without one, clangd guesses. To make standard headers resolve anyway, `lsp/clangd.lua` generates
`~/.config/clangd/config.yaml` from your system compiler's real include paths on first use. Delete
that file to regenerate it; a project's own `.clangd` always overrides it.

On Linux arm64 Mason has no clangd build, so `lsp.lua` skips it there; install the distro package
(`apt install clangd`) instead.

---

## Adding a plugin

Create or edit a file under `lua/plugins/`. Anything that file returns is picked up automatically.

```lua
return {
  {
    "owner/plugin.nvim",
    -- Pick ONE trigger. Never leave a plugin eager without a reason.
    keys = { { "<leader>xx", "<cmd>Thing<cr>", desc = "Do the thing" } },
    -- cmd = "Thing",                      -- load when the command is run
    -- ft = { "python" },                  -- load for a filetype
    -- event = "BufReadPost",              -- load on an event
    opts = {},                             -- passed to require("plugin").setup(opts)
  },
}
```

`opts = {}` is preferred over `config = function()`: lazy.nvim merges `opts` across specs, so you
can override one setting elsewhere without copying the whole config.

Then `:Lazy sync`. To check you didn't just make startup worse: `:Lazy profile` (`<leader>uP`).

**Do not add:** `noice.nvim`, `nvim-notify`, `dressing.nvim`, `bufferline.nvim`, or a dashboard.
Each was in the previous config and each contributed to the startup stalls and UI clutter this
setup exists to avoid. `snacks.nvim` already provides lighter equivalents of the useful parts, and
the buffer bar is covered by lualine (below).

### The buffer bar

The bar across the top is lualine's `buffers` component, not a separate bufferline plugin — it
shares the colorscheme and costs nothing extra, since lualine is loaded either way. Open buffers
sit on the left; tab pages appear on the right *only* once you have more than one.

The number beside each buffer is its **position** in the bar, and `<A-1>`…`<A-9>` jump by that same
position, so what you see is what you press (`<A-0>` goes to the last one). Buffers are also
clickable with the mouse.

Configured in the `tabline` block of `lua/plugins/ui.lua`. Useful knobs:

- `mode` — `0` name only · `1` position only · `2` position + name (current) · `3`/`4` use the raw
  buffer number instead, which will *not* match the `<A-n>` keys
- `show_filename_only = false` shows the relative path — handy in a repo with five `index.ts`
- `always_show_tabline = false` (in `options`) hides the bar until a second buffer is open

> `showtabline` is deliberately not set in `lua/core/options.lua`. lualine owns it via
> `always_show_tabline`; setting it up front just paints an empty bar for the few milliseconds
> before lualine renders into it.

---

## Performance

Startup is ~40 ms warm, ~50 ms cold. Seven plugins load eagerly: lazy.nvim, tokyonight,
nvim-treesitter, snacks, oil, mini.icons, rustaceanvim — about 16 ms between them.

What keeps it there:

- **`vim.loader.enable()`** on line 1 of `init.lua` — Lua bytecode cache
- **Providers disabled** — `python3`, `ruby`, `perl`, `node` providers off, removing four subprocess
  probes from startup
- **`defaults.lazy = true`** — a plugin loads on a key, command, filetype or event, never "just in case"
- **Bigfile guard** (`lua/core/autocmds.lua`) — files over 1.5 MB, or with a line over 10 000
  characters, get no treesitter, no LSP, no syntax, no undo. A 3.5 MB file opens in 0.39 s.
- **Diagnostics stay quiet** — `virtual_text = false` (it reflows your code as you type), replaced by
  `virtual_lines` on the current line only; `update_in_insert = false`
- **Linting on write and `InsertLeave` only** — never `TextChanged`, which would spawn a linter
  subprocess per keystroke
- **`prettierd` over `prettier`** — a persistent daemon instead of ~300 ms of Node startup per save
- **Only the parsers we use** — 42 installed, not the 200+ a distro would pull
- **`snacks.quickfile`** — paints the file before plugins finish loading
- **`lazyredraw` is deliberately not set.** It reads like a performance option but breaks redraw
  with async plugins and causes exactly the "frozen editor" behaviour this config was built to fix.

---

## Treesitter — read this before you touch it

`nvim-treesitter` was **archived on 2026-04-03**. Neovim 0.12 has treesitter in core, but ships
queries for only `c, lua, markdown, markdown_inline, query, vim, vimdoc` and has **no built-in
`:TSInstall`**.

So this config uses nvim-treesitter's `main` branch — a 0.12-native rewrite — purely as a parser
and query *installer*, pinned to its final commit (it will never move again). Highlighting itself
is started by Neovim core, from the `FileType` autocmd in `lua/core/autocmds.lua`.

The old `master` branch does not work on 0.12 at all. If you copy a treesitter snippet from a
tutorial and it calls `require("nvim-treesitter.configs").setup{}`, it is for the dead branch.

Parsers live in `~/.local/share/nvim/site/parser/`.

| | |
|---|---|
| `:TSInstall <lang>` | install a parser |
| `:TSUpdateAll` | update all parsers |
| `:InspectTree` | see the parse tree for the current buffer |
| `:Inspect` | see which highlight group is under the cursor |

**If a parser breaks:** delete its `.so` from `~/.local/share/nvim/site/parser/` and `:TSInstall` it
again. **If the plugin itself becomes a problem**, the fallback is
[`tree-sitter-manager.nvim`](https://github.com/romus204/tree-sitter-manager.nvim), which vendors
the same queries out of the nvim-treesitter archive. Swap the spec in
`lua/plugins/treesitter.lua`; the `FileType` autocmd that starts highlighting needs no change.

---

## LSP — a gotcha worth knowing

Neovim 0.12 reads `lsp/<name>.lua` from **everything** on the runtimepath and merges them in rtp
order, with **later entries winning**. `~/.config/nvim` comes *before* plugins, so nvim-lspconfig's
own `lsp/clangd.lua` silently overwrites yours — your `cmd`, `on_attach` and `before_init` just
vanish, with no error.

`lua/plugins/lsp.lua` works around this: after mason-lspconfig sets up, it re-applies every file in
`~/.config/nvim/lsp/` through `vim.lsp.config(name, cfg)`, which outranks all rtp files. **If you
add a server config, it is picked up automatically** — no change needed. But if you ever see your
settings ignored, this is why.

`rust_analyzer` is deliberately absent from the `SERVERS` list: `rustaceanvim` owns it, and
enabling both starts two servers on the same buffer.

| | |
|---|---|
| `:lsp` | interactively manage clients (0.12 built-in) |
| `:checkhealth vim.lsp` | what's attached and why |
| `:Mason` (`<leader>cm`) | install/update servers and tools |
| `:ConformInfo` | which formatters will run on this buffer |

---

## Forks: which repo do PRs come from?

Octo picks a GitHub repo by walking a list of git remotes and taking the **first one that exists**.
Its shipped default is `{ "upstream", "origin" }` — so in any repo with an `upstream` remote (any
fork), it targets *upstream* and never looks at origin. Nothing in the UI tells you which it chose,
which makes it look like a bug in the repo rather than a default.

This config flips it to `{ "origin", "upstream" }` — the repo you actually pushed to wins.

`:OctoRepo` shows what it resolved:

```
Octo target: jaxmatrix/myfork (github.com)
remote order: origin -> upstream
```

If a particular project genuinely wants upstream — you fork, and your PRs are opened against the
parent — override it in that project's `.nvim.lua`:

```lua
vim.g.octo_default_remote = { "upstream", "origin" }
```

> Two related things that are **not** the same setting:
> - `gh repo set-default` controls what the `gh` CLI targets in your terminal. Octo resolves the
>   repo itself, so setting it does not change what Octo shows.
> - `<leader>gdb` (the PR diff) resolves the default branch from `origin/HEAD` specifically. If your
>   PRs target upstream, diff against it explicitly with `<leader>gdc` and enter
>   `upstream/main...HEAD`.

---

## Troubleshooting

**Diagnostics aren't appearing.** Check a server is attached — the statusline shows attached
clients on the right. `:checkhealth vim.lsp` for detail. If nothing is attached, the server may not
be installed (`:Mason`) or the project may be missing a root marker.

**Formatting isn't running on save.** `:ConformInfo` lists the formatters for the buffer and whether
each is available. Format-on-save is skipped in `node_modules/`, `.venv/`, `site-packages/`,
`target/` and `vendor/`, on bigfiles, and when `<leader>uf` has turned it off.

**Rust does nothing.** `rust-analyzer` on `$PATH` may be a rustup *shim* rather than the real
binary. Check with `rust-analyzer --version`; if it errors, run `rustup component add rust-analyzer`.

**C++ says `'string' file not found`.** Delete `~/.config/clangd/config.yaml` and reopen a C++ file
to regenerate it, or add a compile database (see the C/C++ note above).

**Neovim feels slow on a specific file.** It is probably a bigfile — you'll have seen a notification.
`:lua =vim.b.bigfile` confirms it.

**Startup feels slow.** `<leader>uP` (`:Lazy profile`) sorts plugins by load time. Anything loading
at startup that shouldn't be needs a `keys`/`cmd`/`ft`/`event` trigger.

**Something is broken after an update.** `git -C ~/.local/share/nvim/lazy/<plugin> log` shows what
changed. `lazy-lock.json` pins every plugin — `:Lazy restore` rolls everything back to it. Commit
that file if you keep this config in git.

**Full reset.** The config regenerates from scratch:

```bash
rm -rf ~/.local/share/nvim ~/.cache/nvim ~/.local/state/nvim
nvim   # reinstalls plugins, Mason tools and parsers (2-4 minutes)
```

> Note: Neovim itself lives in `~/.local/opt/neovim`, deliberately separate from
> `~/.local/share/nvim`. It used to be installed *inside* the data directory, which meant the reset
> above would have uninstalled the editor.

### Toolchain locations

Two toolchains are installed outside the system package manager, symlinked into `~/.local/bin`
(which is first on `$PATH`). Both are reversible by deleting the symlink.

| | Path | Falls back to |
|---|---|---|
| Neovim | `~/.local/opt/neovim` | — |
| Go | `~/.local/opt/go` | apt's `golang-1.22-go` at `/usr/lib/go-1.22` |

To upgrade Go later: download the new tarball, replace `~/.local/opt/go`, and the symlinks keep
working. `gopls` comes from Mason and is rebuilt against whichever Go is on `$PATH`.

---

## Health checks

`:checkhealth` should be clean apart from the providers that are intentionally disabled and the
`snacks.nvim` modules turned off in `lua/plugins/ui.lua` (image, picker, scroll, dashboard, …) —
those report warnings simply because they are off.

---

# Why this config looks the way it does

This replaced a LazyVim setup (kept at `~/.config/nvim.bkup.1`) that had become slow, cluttered and
prone to hanging. Understanding *why* it failed explains most of the decisions above — and the
failure modes are worth recognising, because **almost every one of them was silent**. Nothing
printed an error. Things simply did not happen.

## 1. The version cliff

The old config was written for Neovim 0.9/0.10 and was running on **0.12**. In between, Neovim
absorbed three responsibilities that used to belong to plugins:

| | Old world | Neovim 0.12 |
|---|---|---|
| Treesitter | `nvim-treesitter` (`master` branch) | in core — and the plugin was **archived 2026-04-03** |
| LSP setup | `lspconfig.setup{}` | `vim.lsp.config` / `vim.lsp.enable` |
| Diagnostic signs | `sign_define()` | `vim.diagnostic.config` — the old API was **removed** |

The `master`-branch parsers left in the data directory were compiled against an ABI that 0.12's
core parser does not speak. That mismatch does not fail cleanly — it stalls inside the highlighter,
which is the most likely source of the "editor gets stuck" behaviour.

> **Catch it with:** `:checkhealth` after every Neovim upgrade, and `:h news` — Neovim ships a
> breaking-changes document each release. A major Neovim upgrade is a config event, not a binary swap.

## 2. Plugin count, and `noice.nvim` specifically

Around 50 plugins from 19 LazyVim extras: a debugger, a test runner, *two* pickers (telescope and
snacks), three separate git UIs, `dressing`, `bufferline`, `render-markdown`. Every plugin is a
maintainer whose bad release day becomes yours.

`noice.nvim` deserves singling out. It replaces the command line, the message area and the popup
menu with floating windows. When it hits an edge case it does not crash — it **swallows the message
that would have told you what broke**. A config running noice actively hides its own errors, which
is why "too much UI" and "buggy" showed up together.

> **Catch it with:** `<leader>uP` (`:Lazy profile`) sorts plugins by load time. Then ask of each
> one: *have I used this in the last month?*

## 3. Two bugs that were undiscoverable by reading config

Both were found by *running* things, not by inspecting files.

**`rust-analyzer` had never worked on this machine.** `~/.cargo/bin/rust-analyzer` existed and was
on `$PATH` — but it was a rustup *shim*, and the actual component had never been installed. Every
check you would normally run reports "installed". It only fails when something executes it, and
rustaceanvim fails silently: no client, no error, no message. Fixed with
`rustup component add rust-analyzer`.

> **Catch it with:** never trust `which`. Run `<tool> --version`. A broken shim fails there and
> nowhere else.

**Per-server LSP overrides were being silently discarded.** Neovim 0.12 merges every
`lsp/<name>.lua` found on the runtimepath in rtp order, with **later entries winning** — and plugins
come *after* `~/.config/nvim`. So nvim-lspconfig's own files overwrote this config's `cmd`,
`on_attach` and `before_init` with no error at all; `clangd` was being launched with zero flags.
See [LSP — a gotcha worth knowing](#lsp--a-gotcha-worth-knowing) for the workaround now in place.

## 4. Two problems that were never about Neovim

- **Neovim was installed inside its own data directory.** `~/.local/share/nvim/{bin,lib,share}` was
  the editor itself, and that same path is `stdpath("data")`. The standard advice — "delete your data
  directory and start fresh" — would have uninstalled the editor. Now separated into
  `~/.local/opt/neovim`.
- **1.2 GB of accumulated state**, mostly Mason packages for tools no longer in use, plus dead parsers.

---

## Diagnostic habits

Because these failures are silent, the useful skill is not reading configs — it is **asking the
editor what it currently believes**:

| Question | How to ask |
|---|---|
| Is a language server actually attached? | The statusline lists attached clients on the right; `:checkhealth vim.lsp` for detail |
| Is treesitter really on for this buffer? | `:InspectTree` — an empty tree means no parser |
| Which highlight group is under the cursor? | `:Inspect` |
| Will formatting run here, and with what? | `:ConformInfo` |
| What is slow at startup? | `<leader>uP` (`:Lazy profile`) |
| Where did this keybinding come from? | `:verbose map <key>`, or `<leader>sk` |
| Which Python/prettier is being used? | `:lua =require("core.env").python()` · `:lua =require("core.env").node_bin("prettier")` |
| Is this tool real, or a broken shim? | `<tool> --version` — **never** `which` |
| Is this file being treated as a bigfile? | `:lua =vim.b.bigfile` |
| Which GitHub repo will Octo talk to? | `:OctoRepo` |

The statusline shows attached LSP clients on purpose: it makes "no diagnostics because nothing is
running" immediately distinguishable from "no diagnostics because the code is fine". That ambiguity
is what made the old setup hard to debug.
