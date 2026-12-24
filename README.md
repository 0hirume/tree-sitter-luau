# tree-sitter-luau

[Tree-sitter](https://tree-sitter.github.io/tree-sitter/) grammar for [Luau](https://luau.org/), with syntax highlighting, indentation, and text objects for Neovim, Helix, and Mitos.

## Editor setup

Use the parser and queries from the same revision.

### Neovim

With [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter#requirements) on the `main` branch, add this to `init.lua` to use this grammar and its [Neovim queries](queries/neovim):

```lua
vim.api.nvim_create_autocmd("User", {
    pattern = "TSUpdate",
    callback = function()
        require("nvim-treesitter.parsers").luau.install_info = {
            url = "https://github.com/0hirume/tree-sitter-luau",
            queries = "queries/neovim",
        }
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "luau",
    callback = function(event)
        vim.treesitter.start(event.buf)
    end,
})
```

Restart Neovim and run `:TSInstall! luau` to install the parser and queries, replacing any existing Luau installation. Open a `.luau` file and run `:InspectTree` to see the syntax tree.

### Helix and Mitos

Add the grammar to your editor's `languages.toml`:

```toml
[[grammar]]
name = "luau"
source = { git = "https://github.com/0hirume/tree-sitter-luau", rev = "main" }
```

Fetch and build the grammar, then copy your editor's `.scm` files from the fetched checkout into `runtime/queries/luau/` under your editor's configuration directory.

| Editor                                                                                  | Commands                                       | Queries                        |
| --------------------------------------------------------------------------------------- | ---------------------------------------------- | ------------------------------ |
| [Helix](https://docs.helix-editor.com/languages.html#tree-sitter-grammar-configuration) | `hx --grammar fetch` then `hx --grammar build` | [queries/helix](queries/helix) |
| [Mitos](https://mitos.computer/docs/configuration#languagestoml-reference)              | `ms --grammar fetch` then `ms --grammar build` | [queries/mitos](queries/mitos) |

## Bindings

Install the bindings from this repository. The `tree-sitter-luau` packages on crates.io, npm, and PyPI are a [different grammar](https://github.com/tree-sitter-grammars/tree-sitter-luau).

| Language   | Install                                                                                |
| ---------- | -------------------------------------------------------------------------------------- |
| Rust       | `cargo add tree-sitter-luau --git https://github.com/0hirume/tree-sitter-luau`         |
| JavaScript | `bun add --trust github:0hirume/tree-sitter-luau`                                      |
| Python     | `uv add git+https://github.com/0hirume/tree-sitter-luau`                               |
| Go         | `go get github.com/0hirume/tree-sitter-luau@main`                                      |
| Swift      | `.package(url: "https://github.com/0hirume/tree-sitter-luau", branch: "main")`         |
| C          | `cmake -S . -B build && cmake --build build && cmake --install build`, from a checkout |

The Rust, JavaScript, and Python bindings also export the highlight, injection, locals, and tags queries.

## License

[MIT](LICENSE)
