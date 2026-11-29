-- Neovim detecta el fondo de la terminal después de arrancar: el tema okaru se vuelve a aplicar al cambiar.
vim.api.nvim_create_autocmd("OptionSet", {
  group = vim.api.nvim_create_augroup("okaru_background", { clear = true }),
  pattern = "background",
  callback = function()
    if vim.g.colors_name == "okaru" then
      vim.cmd.colorscheme("okaru")
    end
  end,
})
