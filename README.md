
# Neovim Configuration for Typst

This repository contains my personal Neovim setup for working with larger Typst documents. It was originally shared in [this Reddit post](https://www.reddit.com/r/typst/comments/1u1er82/my_neovim_setup_for_writing_a_doctoral_thesis_in/).

The main idea behind most of the custom features is reducing friction and keeping the writing flow. Instead of switching between files to search for citation keys, acronym definitions, images, or section locations, I wanted to access these things directly from where I'm currently working.

## ⚠️ A Note on Using This Setup

Just a heads-up: this is my personal setup and not a polished "install-and-forget" configuration.

Some parts contain hardcoded inserts that depend on custom Typst functions used in my own workflow (for example `#diss_abb` or `#ac`). You'll therefore need to adapt the respective files either to standard Typst syntax or to your own functions.

The acronym system is also a custom solution based on a CSV file using a simple `(short,long)` structure. The picker itself is independent of the implementation, but you'll likely want to modify the insertion logic to match your own acronym system.

## Features

* Basic Neovim configuration
* Tinymist LSP integration
* TypstPreview integration (`<leader>tp`)
* TOC / Outline picker (`<leader>to`)
* Citation picker (`<leader>tc`)
* Image picker (`<leader>ti`)
* Acronym picker (`<leader>ta`) with in-line acronym creation (`<leader>an`)

## typst.toml

Several features rely on paths defined in a `typst.toml` file. The configuration expects paths relative to the project root (the directory containing the `typst.toml`).

The acronym picker, citation picker, and image picker use these paths to locate the required files. The outline picker also searches relative to the declared main file.

```toml
[[project]]
name = "MyProject"
author = "Your Name"
main = "main.typ"
bib_file = "bibliography.bib"
images = "./images/"
acronyms = "acronyms.csv"
```

## Structure

* `lua/core/` – Base Neovim settings and keymaps.
* `lua/languages/typst/` – Core Typst integration.

  * `plugins/` – Custom scripts for citations, images, acronyms, outlines, etc.
* `lua/plugins/` – General Neovim plugin configuration (`mini.nvim`, Treesitter, etc.).
* `lua/utils/` – Utility functions used throughout the configuration.

## Notes

> `treesitter` is required for the outline picker. At the moment, the outline is generated through a recursive Treesitter search starting from the main Typst file. I'd like to switch this to workspace symbols provided by Tinymist in the future, but I haven't managed to get reliable results from the LSP yet.

> `snacks.picker` is required for all custom pickers. Since this is a personal project, I built everything around the picker framework I already use on a daily basis.
