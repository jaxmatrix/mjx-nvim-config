# Keybindings

`<leader>` is <kbd>Space</kbd>. `<localleader>` is <kbd>\\</kbd>.

**You do not need to memorise this file.** Press <kbd>Space</kbd> and wait 300 ms — which-key
shows every binding under that prefix. Two more ways to find a key:

| | |
|---|---|
| `<leader>?` | which-key, filtered to what applies to the **current buffer** (includes LSP maps) |
| `<leader>sk` | fzf-lua keymap picker — **fuzzy-search all keymaps**, and `<CR>` jumps to where it was defined |
| `:verbose map <key>` | tells you the exact file and line a binding came from |

---

## Prefix map

| Prefix | Group |
|---|---|
| `<leader>b` | buffer |
| `<leader>c` | code (LSP, format, lint) |
| `<leader>f` | file / find |
| `<leader>g` | git |
| `<leader>gd` | git diff (PR review) |
| `<leader>gh` | git hunk |
| `<leader>i` | insert (emoji) |
| `<leader>q` | session |
| `<leader>s` | search |
| `<leader>t` | terminal |
| `<leader>u` | UI toggles |
| `<leader>x` | diagnostics / quickfix |

---

## Essentials

| Key | Action |
|---|---|
| `<leader><leader>` | **Find files** |
| `<leader>/` | **Live grep** (ripgrep) |
| `<leader>e` | File tree (neo-tree) |
| `-` | Edit parent directory as a buffer (oil) |
| `<leader>gg` | **Lazygit** |
| `<C-\>` | Toggle terminal |
| `<leader>w` | Write |
| `jk` | Escape (insert mode) |
| `<Esc>` | Clear search highlight |

---

## Files & search — `fzf-lua`

| Key | Action |
|---|---|
| `<leader><leader>` / `<leader>ff` | Find files |
| `<leader>fF` | Find files in the current buffer's directory |
| `<leader>fr` | Recent files |
| `<leader>fb` | Buffers |
| `<leader>fg` | Git-tracked files |
| `<leader>fn` | New file |
| `<leader>fo` | Oil in a floating window |
| `<leader>/` / `<leader>sg` | Live grep across the project |
| `<leader>sw` | Grep word under cursor (visual: grep selection) |
| `<leader>sb` | Grep within the current buffer |
| `<leader>sp` | **Find & replace across the project** (grug-far) |
| `<leader>sP` | Find & replace in this file only |
| `<leader>ss` / `<leader>sS` | Document / workspace symbols |
| `<leader>sd` / `<leader>sD` | Document / workspace diagnostics |
| `<leader>st` | TODO/FIXME comments |
| `<leader>sk` | Keymaps |
| `<leader>sh` | Help tags |
| `<leader>sc` | Commands |
| `<leader>s:` | Command history |
| `<leader>sr` / `<leader>sm` / `<leader>sj` | Registers / marks / jumps |
| `<leader>sq` | Quickfix list |
| `<leader>sn` | Notification history |
| `<leader>sR` | **Resume the last picker** |

**Inside a picker:** `<C-s>` horizontal split · `<C-v>` vertical split · `<C-t>` new tab ·
`<C-q>` send everything to quickfix · `<C-e>` toggle preview · `<C-d>`/`<C-u>` scroll preview ·
`<C-/>` help.

---

## LSP (buffer-local — only active where a server is attached)

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | References |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `<C-s>` | Signature help (normal + insert) |
| `<leader>cr` | Rename symbol |
| `<leader>ca` | Code action |
| `<leader>cA` | Source action (organise imports, etc.) |
| `<leader>cf` | Format buffer / selection |
| `<leader>cl` | Lint buffer now |
| `<leader>cd` | Show diagnostics for this line |
| `<leader>ch` | Switch between source and header *(C/C++ only)* |
| `<leader>cm` | Open Mason (install/update servers) |

### Rust extras (`rustaceanvim`)

| Key | Action |
|---|---|
| `K` | Hover **actions** (chained hovers) |
| `<leader>cR` | Runnables |
| `<leader>cE` | Expand macro |
| `<leader>cP` | Parent module |
| `<leader>cJ` | Join lines (Rust-aware) |

---

## Diagnostics & quickfix

| Key | Action |
|---|---|
| `]d` / `[d` | Next / previous diagnostic |
| `]e` / `[e` | Next / previous **error** |
| `<leader>cd` | Floating window with the full message |
| `<leader>xq` / `<leader>xl` | Quickfix / location list |
| `]q` / `[q` | Next / previous quickfix entry |
| `<leader>xt` | TODO comments → quickfix |
| `<leader>ud` | Toggle diagnostics on/off |
| `<leader>uv` | Toggle virtual text ↔ virtual lines |

---

## Git

| Key | Action |
|---|---|
| `<leader>gg` | **Lazygit** (project root) |
| `<leader>gG` | Lazygit (cwd) |
| `<leader>gl` | Lazygit log |
| `<leader>gf` | Lazygit file history |
| `<leader>gs` | Git status picker |
| `<leader>gc` / `<leader>gC` | Commits (repo / current buffer) |
| `<leader>gB` | Branches |
| `<leader>gb` | Toggle inline blame |

### PR review — `<leader>gd` (diff) and Octo

| Key | Action |
|---|---|
| `<leader>gdb` | **Diff against the target branch** — exactly what your PR changes |
| `<leader>gdl` | List the commits on this branch (vs the target branch) |
| `<leader>gdo` | Diff the working tree |
| `<leader>gds` | Diff staged changes |
| `<leader>gdh` / `<leader>gdf` | File history (repo / this file) |
| `<leader>gdc` | Diff against a branch or revision you type in |
| `<leader>gdq` | Close the diff view |
| `<leader>go` | Open the PR page for the branch you're on |
| `<leader>gp` / `<leader>gP` | List / search PRs |
| `<leader>gA` | **Start a PR review** |
| `<leader>gR` | Resume a PR review |
| `<leader>gi` / `<leader>gI` | List / search issues |

`<leader>gdb` resolves your repository's real default branch from the remote (`origin/HEAD`)
rather than assuming `main`, and diffs against the **merge-base** — so you see your changes,
not commits the target branch picked up since you branched.

**On a fork:** Octo targets `origin` before `upstream` here (the plugin's own default is the other
way round, which makes forks list the parent repo's PRs). `:OctoRepo` shows which repo it resolved;
see the README to change it per project.

Inside an `octo://` buffer, review actions live under `<localleader>` (`\`): `\ca` add comment,
`\vs` submit review, `\va` approve, `\pm` merge. Press `\` and wait for the full list.

### Hunks (in any file, from gitsigns)

| Key | Action |
|---|---|
| `]h` / `[h` | Next / previous hunk |
| `<leader>ghs` / `<leader>ghr` | Stage / reset hunk (works on a visual selection too) |
| `<leader>ghS` / `<leader>ghR` | Stage / reset the whole buffer |
| `<leader>ghu` | Undo stage hunk |
| `<leader>ghp` | Preview hunk inline |
| `<leader>ghd` | Diff this file |
| `<leader>ghb` | Full blame for this line |
| `ih` | Hunk textobject (e.g. `vih`, `dih`) |

---

## Buffers & windows

| Key | Action |
|---|---|
| `<S-h>` / `<S-l>` | Previous / next buffer |
| `<A-1>` … `<A-9>` | **Jump to buffer 1–9** — the numbers shown in the bar at the top |
| `<A-0>` | Jump to the last buffer in the bar |
| *mouse click* | Click a buffer in the top bar to switch to it |
| `<leader>bb` | Alternate (last) buffer |
| `<leader>bd` / `<leader>bD` | Delete buffer / force delete |
| `<leader>bo` | Delete all other buffers |
| `<leader>bR` | Rename the file (updates LSP imports) |
| `<C-h/j/k/l>` | Move between windows (also works from inside a terminal) |
| `<C-Up/Down/Left/Right>` | Resize window |
| `<leader>-` / `<leader>\|` | Split below / right |
| `<leader>=` | Equalise splits |

---

## Terminal

| Key | Action |
|---|---|
| `<C-\>` or `<leader>tt` | Toggle terminal |
| `<leader>tf` | Floating terminal |
| `<leader>ts` | Split terminal |
| `<leader>tr` | Terminal at the project root |
| `<Esc><Esc>` | Leave terminal insert mode |

---

## Editing

| Key | Action |
|---|---|
| `gc` / `gcc` | Comment (treesitter-aware — correct inside JSX, embedded CSS) |
| `gsa` / `gsd` / `gsr` | Add / delete / replace surrounding pair |
| `af` / `if` | Function textobject (`vaf`, `dif`, `yif`) |
| `ac` / `ic` | Class textobject |
| `aa` / `ia` | Parameter textobject |
| `ai` / `ii` | Conditional textobject |
| `al` / `il` | Loop textobject |
| `]f` / `[f` | Jump to next / previous function |
| `]c` / `[c` | Jump to next / previous class |
| `]t` / `[t` | Jump to next / previous TODO |
| `<leader>cs` / `<leader>cS` | Swap parameter with the next / previous one |
| `J` / `K` (visual) | Move the selection down / up |
| `<` / `>` (visual) | Indent, keeping the selection |
| `p` (visual) | Paste over selection without clobbering the register |
| `<leader>d` | Delete into the black-hole register |
| `<leader>cy` | Copy the current file's absolute path |

### Completion (insert mode)

| Key | Action |
|---|---|
| `<C-space>` | Open the completion menu / show docs |
| `<Tab>` / `<S-Tab>` | Next / previous item, or jump between snippet placeholders |
| `<CR>` | Accept |
| `<C-e>` | Dismiss |
| `<C-b>` / `<C-f>` | Scroll the documentation window |

---

## Toggles — `<leader>u`

| Key | Action |
|---|---|
| `<leader>uf` / `<leader>uF` | Format on save: globally / this buffer only |
| `<leader>ud` | Diagnostics |
| `<leader>uv` | Virtual text ↔ virtual lines |
| `<leader>uh` | Inlay hints |
| `<leader>uw` | Line wrap |
| `<leader>us` | Spell check |
| `<leader>ul` | Relative line numbers |
| `<leader>uu` | **Undo tree** (Neovim 0.12 built-in) |
| `<leader>un` | Dismiss notifications |
| `<leader>uk` | which-key: show everything |
| `<leader>uP` | Lazy startup profile |

## Sessions & misc

| Key | Action |
|---|---|
| `<leader>qs` | Restore the session for this directory |
| `<leader>ql` | Restore the last session |
| `<leader>qd` | Don't save this session |
| `<leader>.` | Scratch buffer |
| `<leader>ie` / `<leader>ig` / `<leader>ik` | Insert emoji / by group / kaomoji |
| `<leader>L` | Lazy (plugin manager) |
| `<leader>q` / `<leader>Q` | Quit window / quit all |

---

# How to change a keybinding

Bindings live in exactly three places. Pick the right one and the change survives updates.

### 1. Global keys → `lua/core/keymaps.lua`

Anything that doesn't belong to a plugin. Plain `vim.keymap.set`:

```lua
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
```

Edit the line, save, restart. The `desc` is what which-key displays — always set one.

### 2. Plugin keys → the `keys = {}` table in that plugin's spec

Plugin bindings are declared inside `lua/plugins/*.lua` **on purpose**: lazy.nvim uses them to
decide when to load the plugin. A binding declared here creates a stub that loads the plugin the
first time you press it — that's most of why startup is ~40 ms.

```lua
-- lua/plugins/picker.lua
keys = {
  { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find files" },
}
```

To **change** one, edit its `lhs` in place. To **add** one for an already-listed plugin, add a row
to the same table. Which file holds which plugin:

| File | Plugins |
|---|---|
| `lua/plugins/picker.lua` | fzf-lua, grug-far |
| `lua/plugins/git.lua` | gitsigns, diffview, octo |
| `lua/plugins/ui.lua` | snacks (terminal, lazygit), lualine (statusline, buffer bar, `<A-n>`), which-key, emoji |
| `lua/plugins/explorer.lua` | oil, neo-tree |
| `lua/plugins/editor.lua` | surround, todo-comments, persistence |
| `lua/plugins/format.lua` | conform |
| `lua/plugins/lint.lua` | nvim-lint |
| `lua/plugins/treesitter.lua` | textobjects (`af`, `]f`, …) |
| `lua/plugins/lang.lua` | rustaceanvim |

Add a `mode` for anything that isn't normal mode: `mode = { "n", "x" }`.

### 3. Language-server keys → `lua/core/autocmds.lua`, in the `LspAttach` block

`gd`, `gr`, `K`, `<leader>cr`, `<leader>ca` and friends are set per-buffer when a server attaches,
so they only exist where they'd actually work:

```lua
map("n", "gd", vim.lsp.buf.definition, "Goto definition")
```

### 4. Per-filetype keys → `after/ftplugin/<filetype>.lua`

```lua
-- after/ftplugin/python.lua
vim.keymap.set("n", "<leader>rr", "<cmd>!python %<cr>", { buffer = true, desc = "Run file" })
```

`buffer = true` is what scopes it to that filetype.

---

## Removing a binding

For one from `lua/core/keymaps.lua`, delete the line. For one that comes from a plugin, delete its
row from that plugin's `keys` table — but check first whether the plugin also sets it internally
(neo-tree and oil both do). If it does, remove it after the fact:

```lua
-- lua/core/autocmds.lua
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function() pcall(vim.keymap.del, "n", "<leader>gg") end,
})
```

## Changing the leader key

`lua/core/options.lua`, first two lines:

```lua
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
```

This must stay at the top of `options.lua` — it has to run before any plugin declares a mapping,
or half your bindings will be registered against the old leader.

## Adding a which-key group label

New `<leader>X` prefix? Give it a name in the `spec` table in `lua/plugins/ui.lua`:

```lua
{ "<leader>r", group = "run" },
```

## After any change

Just restart Neovim — lazy.nvim notices the edit automatically. If a binding still seems wrong,
`:verbose map <key>` names the file and line that owns it.
