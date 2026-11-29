-- okaru: tema de Neovim con la paleta de OKARU, en versión oscura y clara (sigue a vim.o.background).
-- Se usa con :colorscheme okaru. Dentro de OKARU, su plantilla "neovim" lo reemplaza por la paleta viva.
vim.cmd("highlight clear")
if vim.g.syntax_on then vim.cmd("syntax reset") end
vim.o.termguicolors = true
vim.g.colors_name = "okaru"

local palettes = {
  dark = {
    bg = "#0e1513",
    bg_low = "#171d1b",
    bg_mid = "#1b211f",
    bg_high = "#252b29",
    bg_top = "#303634",
    fg = "#dee4e0",
    fg_dim = "#bfc9c4",
    outline = "#89938f",
    line = "#3f4946",
    primary = "#84d6c2",
    on_primary = "#00382e",
    primary_box = "#005144",
    on_primary_box = "#a0f2dd",
    secondary = "#b1ccc4",
    secondary_box = "#334b45",
    on_secondary_box = "#cde8df",
    tertiary = "#aacbe4",
    tertiary_box = "#2a4a5f",
    on_tertiary_box = "#c8e6ff",
    error = "#ffb4ab",
    error_box = "#93000a",
    ok = "#8bd5b5",
    ok_box = "#00513a",
    warn = "#e2c46d",
    warn_box = "#574500",
  },
  light = {
    bg = "#f5fbf7",
    bg_low = "#eff5f1",
    bg_mid = "#e9efec",
    bg_high = "#e3eae6",
    bg_top = "#dee4e0",
    fg = "#171d1b",
    fg_dim = "#3f4946",
    outline = "#6f7976",
    line = "#bfc9c4",
    primary = "#076b5b",
    on_primary = "#ffffff",
    primary_box = "#a0f2dd",
    on_primary_box = "#005144",
    secondary = "#4b635c",
    secondary_box = "#cde8df",
    on_secondary_box = "#334b45",
    tertiary = "#436278",
    tertiary_box = "#c8e6ff",
    on_tertiary_box = "#2a4a5f",
    error = "#ba1a1a",
    error_box = "#ffdad6",
    ok = "#1c6b50",
    ok_box = "#a7f2d0",
    warn = "#725c0c",
    warn_box = "#ffe088",
  },
}
local terminal = {
  dark = {
    "#3f4946", "#ffb4ab",
    "#84d6c2", "#b1ccc4",
    "#aacbe4", "#84d6c2",
    "#b1ccc4", "#dee4e0",
    "#89938f", "#ffb4ab",
    "#84d6c2", "#b1ccc4",
    "#aacbe4", "#84d6c2",
    "#b1ccc4", "#dee4e0",
  },
  light = {
    "#dbe5e0", "#ba1a1a",
    "#076b5b", "#4b635c",
    "#436278", "#2b806f",
    "#607871", "#171d1b",
    "#6f7976", "#ba1a1a",
    "#076b5b", "#4b635c",
    "#436278", "#2b806f",
    "#607871", "#171d1b",
  },
}

local mode = vim.o.background == "light" and "light" or "dark"
local c = palettes[mode]

local groups = {
  Normal = { fg = c.fg, bg = c.bg }, NormalNC = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.bg_high }, FloatBorder = { fg = c.line, bg = c.bg_high },
  FloatTitle = { fg = c.primary, bg = c.bg_high, bold = true },
  Cursor = { fg = c.bg, bg = c.primary }, CursorLine = { bg = c.bg_low }, CursorColumn = { bg = c.bg_low },
  ColorColumn = { bg = c.bg_low }, LineNr = { fg = c.outline }, CursorLineNr = { fg = c.primary, bold = true },
  SignColumn = { bg = c.bg }, FoldColumn = { fg = c.outline }, Folded = { fg = c.fg_dim, bg = c.bg_mid },
  VertSplit = { fg = c.line }, WinSeparator = { fg = c.line }, EndOfBuffer = { fg = c.bg },
  NonText = { fg = c.line }, Whitespace = { fg = c.line }, SpecialKey = { fg = c.line },
  Visual = { bg = c.primary_box }, VisualNOS = { bg = c.primary_box },
  Search = { fg = c.on_tertiary_box, bg = c.tertiary_box }, IncSearch = { fg = c.on_primary, bg = c.primary },
  CurSearch = { fg = c.on_primary, bg = c.primary }, Substitute = { fg = c.on_primary, bg = c.error },
  MatchParen = { fg = c.primary, bold = true, underline = true },
  Pmenu = { fg = c.fg, bg = c.bg_high }, PmenuSel = { fg = c.on_secondary_box, bg = c.secondary_box },
  PmenuSbar = { bg = c.bg_high }, PmenuThumb = { bg = c.outline },
  StatusLine = { fg = c.fg, bg = c.bg_high }, StatusLineNC = { fg = c.outline, bg = c.bg_mid },
  TabLine = { fg = c.fg_dim, bg = c.bg_mid }, TabLineSel = { fg = c.on_primary, bg = c.primary, bold = true },
  TabLineFill = { bg = c.bg_mid }, WinBar = { fg = c.fg_dim }, WinBarNC = { fg = c.outline },
  Title = { fg = c.primary, bold = true }, Directory = { fg = c.primary },
  ErrorMsg = { fg = c.error, bold = true }, WarningMsg = { fg = c.warn }, MoreMsg = { fg = c.ok },
  ModeMsg = { fg = c.fg_dim }, Question = { fg = c.secondary }, QuickFixLine = { bg = c.secondary_box },
  SpellBad = { sp = c.error, undercurl = true }, SpellCap = { sp = c.warn, undercurl = true },
  SpellLocal = { sp = c.secondary, undercurl = true }, SpellRare = { sp = c.tertiary, undercurl = true },
  DiffAdd = { bg = c.ok_box }, DiffChange = { bg = c.warn_box }, DiffDelete = { fg = c.error, bg = c.error_box },
  DiffText = { fg = c.fg, bg = c.warn_box, bold = true },
  Added = { fg = c.ok }, Changed = { fg = c.warn }, Removed = { fg = c.error },

  Comment = { fg = c.outline, italic = true }, Constant = { fg = c.tertiary }, String = { fg = c.ok },
  Character = { fg = c.ok }, Number = { fg = c.tertiary }, Boolean = { fg = c.tertiary }, Float = { fg = c.tertiary },
  Identifier = { fg = c.fg }, Function = { fg = c.primary }, Statement = { fg = c.secondary, bold = true },
  Keyword = { fg = c.secondary, bold = true }, Conditional = { fg = c.secondary }, Repeat = { fg = c.secondary },
  Label = { fg = c.secondary }, Operator = { fg = c.fg_dim }, Exception = { fg = c.error },
  PreProc = { fg = c.warn }, Include = { fg = c.secondary }, Define = { fg = c.warn }, Macro = { fg = c.warn },
  Type = { fg = c.tertiary }, StorageClass = { fg = c.secondary }, Structure = { fg = c.tertiary },
  Typedef = { fg = c.tertiary }, Special = { fg = c.primary }, SpecialChar = { fg = c.warn },
  Delimiter = { fg = c.fg_dim }, Tag = { fg = c.primary }, Underlined = { fg = c.primary, underline = true },
  Error = { fg = c.error }, Todo = { fg = c.bg, bg = c.warn, bold = true },

  DiagnosticError = { fg = c.error }, DiagnosticWarn = { fg = c.warn },
  DiagnosticInfo = { fg = c.primary }, DiagnosticHint = { fg = c.secondary }, DiagnosticOk = { fg = c.ok },
  DiagnosticUnderlineError = { sp = c.error, undercurl = true },
  DiagnosticUnderlineWarn = { sp = c.warn, undercurl = true },
  DiagnosticUnderlineInfo = { sp = c.primary, undercurl = true },
  DiagnosticUnderlineHint = { sp = c.secondary, undercurl = true },
  DiagnosticVirtualTextError = { fg = c.error, bg = c.error_box },
  DiagnosticVirtualTextWarn = { fg = c.warn, bg = c.warn_box },
  LspReferenceText = { bg = c.bg_high }, LspReferenceRead = { bg = c.bg_high },
  LspReferenceWrite = { bg = c.bg_top }, LspInlayHint = { fg = c.outline, italic = true },

  ["@variable"] = { fg = c.fg }, ["@variable.builtin"] = { fg = c.secondary, italic = true },
  ["@variable.parameter"] = { fg = c.fg, italic = true }, ["@variable.member"] = { fg = c.fg },
  ["@property"] = { fg = c.fg }, ["@function"] = { link = "Function" }, ["@function.builtin"] = { fg = c.primary },
  ["@function.method"] = { link = "Function" }, ["@constructor"] = { fg = c.primary },
  ["@keyword"] = { link = "Keyword" }, ["@keyword.return"] = { fg = c.secondary, bold = true },
  ["@type"] = { link = "Type" }, ["@type.builtin"] = { fg = c.tertiary, italic = true },
  ["@string"] = { link = "String" }, ["@string.escape"] = { fg = c.warn }, ["@string.regexp"] = { fg = c.warn },
  ["@number"] = { link = "Number" }, ["@boolean"] = { link = "Boolean" }, ["@constant"] = { link = "Constant" },
  ["@constant.builtin"] = { fg = c.tertiary, italic = true }, ["@module"] = { fg = c.tertiary },
  ["@punctuation"] = { fg = c.fg_dim }, ["@punctuation.bracket"] = { fg = c.fg_dim },
  ["@tag"] = { fg = c.primary }, ["@tag.attribute"] = { fg = c.tertiary }, ["@tag.delimiter"] = { fg = c.fg_dim },
  ["@comment"] = { link = "Comment" }, ["@markup.heading"] = { fg = c.primary, bold = true },
  ["@markup.link"] = { fg = c.primary, underline = true }, ["@markup.raw"] = { fg = c.ok },
  ["@markup.strong"] = { bold = true }, ["@markup.italic"] = { italic = true },
  ["@diff.plus"] = { fg = c.ok }, ["@diff.minus"] = { fg = c.error }, ["@diff.delta"] = { fg = c.warn },

  GitSignsAdd = { fg = c.ok }, GitSignsChange = { fg = c.warn }, GitSignsDelete = { fg = c.error },
}
for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

for i, color in ipairs(terminal[mode]) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
