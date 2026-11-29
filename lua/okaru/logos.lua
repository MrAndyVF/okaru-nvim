-- Logos de la portada en medios bloques. Linux: pingüino propio; macOS: manzana (simple-icons, CC0);
-- Windows: sus cuatro cuadros; okaru: el 郁 de OKARU, solo si existe el archivo .okaru en la config.
local M = {}

M.art = {
  okaru = [[
       ▄██▄
       ███          ███████████▄
 ██████████████████ ███▀▀▀▀▀███▀
 ▀▀▀▀████▀▀▀▀▀▀▀▀▀▀ ███    ███▀
    ▄███            ███   ▄███
   ▄█████████████   ███  ▄███
  █████▀▀▀▀▀▀▀███   ███  ███
▄██████▄      ███   ███  ▀██▄
 ▀█ █████████████   ███   ▀███
    ███▀▀▀▀▀▀▀███   ███     ███
    ███▄▄▄▄▄▄▄███   ███     ████
    █████████████   ███     ████
    ███       ███   ███ ▄▄▄████
    ███       ███   ███ ▀███▀▀
    ███   ▄▄▄████   ███
    ███    ▀█▀▀▀    ███]],
  linux = [[
          ▄████████▄
        ▄████████████▄
        █████▀▀▀▀█████
        ███ ▄▄  ▄▄ ███
        ███        ███
       ▄███ ▀▀██▀▀ ███▄
      ▄█████▀    ▀█████▄
   ▄█▄████▀        ▀████▄█▄
   ██████▀          ▀██████
  ███████            ███████
  ███████            ███████
  ███████            ███████
   ██████            ██████
   ▀█▀▀██▄          ▄██▀▀█▀
       ▀██▄        ▄██▀
      ▄▄▄███▄▄▄▄▄▄███▄▄▄
     ▀████████▀▀████████▀]],
  macos = [[
                 ▄██
               ▄████
              ████▀
              ▀▀▀
    ▄▄██████▄▄▄▄███████▄▄
   ██████████████████████▀
  ██████████████████████
 ██████████████████████
 ██████████████████████
 ██████████████████████
 ███████████████████████
  ███████████████████████▄▄
   ███████████████████████▀
   ▀█████████████████████▀
     ███████████████████
      ▀█████▀▀▀▀▀█████▀]],
  windows = [[
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████

█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████
█████████████  █████████████]],
}

M.title = { okaru = "O K A R U", linux = "N E O V I M", macos = "N E O V I M", windows = "N E O V I M" }

---@return "okaru"|"linux"|"macos"|"windows"
function M.name()
  if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/.okaru") then
    return "okaru"
  end
  local sys = vim.uv.os_uname().sysname
  if sys == "Darwin" then
    return "macos"
  elseif sys:find("Windows") then
    return "windows"
  end
  return "linux"
end

-- Snacks centra cada línea por separado: se rellenan todas al mismo ancho para que el dibujo no se deforme.
function M.header()
  local name = M.name()
  local lines = vim.split(M.art[name], "\n", { trimempty = false })
  if lines[#lines] == "" then
    table.remove(lines)
  end
  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l))
  end
  local title = M.title[name]
  local left = math.floor((width - vim.fn.strdisplaywidth(title)) / 2)
  table.insert(lines, "")
  table.insert(lines, string.rep(" ", left) .. title)
  for i, l in ipairs(lines) do
    lines[i] = l .. string.rep(" ", width - vim.fn.strdisplaywidth(l))
  end
  return table.concat(lines, "\n")
end

return M
