
-- Options (tweak to taste)
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"      -- prevents layout shift; remove if you want minimal
vim.opt.updatetime = 300

-- Leader key (set before plugins load)
vim.g.mapleader = " "

-- ── Plugins (vim.pack — no external manager needed) ──────────────────
-- to update these: :lua vim.pack.update()
vim.pack.add({
  -- Colorscheme
  "https://github.com/folke/tokyonight.nvim",

  -- Fuzzy finder
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",

  -- Statusline
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lualine/lualine.nvim",
  -- label jumping
  "https://github.com/folke/flash.nvim",
})


-- ── Plugin config ────────────────────────────────────────────────────
vim.cmd("colorscheme tokyonight")

require("lualine").setup({
  options = {
    theme              = "auto",
    globalstatus       = true,
    section_separators    = "",
    component_separators = "|",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { "filename" },
    lualine_x = { "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- Telescope keymaps
local tel = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", tel.find_files)
vim.keymap.set("n", "<leader>fg", tel.live_grep)
vim.keymap.set("n", "<leader>fb", tel.buffers)

-- Enable spell checking
vim.opt.spell = true

-- Set your preferred language(s)
vim.opt.spelllang = { "en_us" }

-- Label jumping
-- 's', then start typing your target location, type the label to jump
-- 'gs' is for motion
require("flash").setup({
  modes = {
    char = { enabled = false }, -- leave f/F/t/T alone
  },
})

local function jump()
  require("flash").jump()
end

vim.keymap.set("n", "s", jump, { desc = "Flash jump" })
vim.keymap.set({ "n", "x", "o" }, "gs", jump, { desc = "Flash jump" })
