# nvim

Configuración de Neovim con [lazy.nvim](https://github.com/folke/lazy.nvim).

- `lua/options.lua`, `lua/mappings.lua`: opciones y atajos
- `lua/palette.lua`: lee la paleta activa de `~/.local/state/theme/theme.json` (la escribe `theme-apply`; sin ese archivo usa Kanagawa Dragon) y la comparten lualine, hlchunk y startify. nvim recarga el colorscheme en vivo al cambiar de tema
- `lua/bigfile.lua`: desactiva treesitter, colorizer, hlchunk, gitsigns y otros en archivos de más de 512 KB
- `lua/plugins/`: un archivo por plugin (se importan todos automáticamente)

Las dependencias, los comandos de `pacman` y el `:MasonInstall` están en el [README principal](../../../README.md#neovim).
