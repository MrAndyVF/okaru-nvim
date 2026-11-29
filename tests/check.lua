-- Prueba de humo tras instalar: tema okaru activo, logo esperado (EXPECT_LOGO) y portada armada.
-- Uso: EXPECT_LOGO=linux nvim --headless -c "luafile tests/check.lua"
local function fail(msg)
  io.stderr:write("check: FAIL: " .. msg .. "\n")
  vim.cmd("cquit 1")
end

if vim.g.colors_name ~= "okaru" then
  fail("colorscheme = " .. tostring(vim.g.colors_name))
end
local logos = require("okaru.logos")
local expected = vim.env.EXPECT_LOGO
if expected and logos.name() ~= expected then
  fail("logo = " .. logos.name() .. ", esperado " .. expected)
end
local header = logos.header()
local lines = vim.split(header, "\n")
local width = vim.fn.strdisplaywidth(lines[1])
for i, l in ipairs(lines) do
  if vim.fn.strdisplaywidth(l) ~= width then
    fail("la línea " .. i .. " de la portada no mide " .. width)
  end
end
for _, mode in ipairs({ "dark", "light" }) do
  vim.o.background = mode
  vim.cmd.colorscheme("okaru")
  if not vim.api.nvim_get_hl(0, { name = "Normal" }).bg then
    fail("Normal sin fondo en modo " .. mode)
  end
end
print("check: OK (" .. logos.name() .. ")")
vim.cmd("qa!")
