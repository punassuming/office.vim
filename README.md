# office.vim

Lightweight Neovim helper that lets you peek inside common office files by converting them to readable text or CSV on open.

## Requirements

This plugin depends on external converters. Install the tools you need from your package manager:

- **DOC**: `antiword`
- **DOCX**: `pandoc` (2.0+) or override to use `docx2txt`
- **PDF**: `pdftotext` (from Poppler)
- **XLS**: `xls2csv`
- **XLSX**: `xlsx2csv`

Each filetype uses the command name as the first argument, so as long as it is on your `$PATH` the plugin can run it.

## Installation

Use your preferred plugin manager:

```lua
-- lazy.nvim
{
  "punassuming/office.vim",
}
```

```lua
-- packer.nvim
use("punassuming/office.vim")
```

## Usage

Simply open an office file in Neovim. The plugin:

- runs the configured converter for the buffer
- replaces the buffer with the converter output
- marks the buffer read-only and enables wrapping
- sets `filetype=csv` for XLS/XLSX so you can reuse your CSV tooling

## Configuration

You can override commands or buffer options in `init.lua` after your plugin manager loads the plugin:

```lua
require("office").setup({
  commands = {
    docx = { "docx2txt", "%", "-" }, -- switch to docx2txt
    pdf = { "pdftotext", "-layout", "%", "-" },
  },
  buffer_options = {
    wrap = false,
    list = true,
  },
})
```

Use `%` in a command to inject the current file path. Unknown filetypes are ignored with a friendly warning.
