-- Omarchy's look for LazyVim. bootstrap/macos.sh copies this to
-- ~/.config/nvim/lua/plugins/omarchy.lua when it first sets up Neovim.
return {
  -- Tokyo Night, in the same variant as the Ghostty colors
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight-night",
      news = { lazyvim = false },
    },
  },
  -- No animated scrolling
  {
    "folke/snacks.nvim",
    opts = { scroll = { enabled = false } },
  },
}
