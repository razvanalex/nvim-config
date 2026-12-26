-- NVim configurations
-- Author: razvanalex

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to true if you have a Nerd Font installed
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.opt`

-- UTF-8 encoding
vim.opt.enc = "utf-8"
vim.opt.fenc = "utf-8"

-- Open new vertical splits to the right of current one.
vim.opt.splitright = true

-- line numbers
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 1

-- tabs
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- use intelligent indentation
-- vim.opt.smartindent = true

-- no line wrap
vim.opt.wrap = false

-- undo history
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = false
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Incremental search
vim.opt.incsearch = true

-- Preview substitutions live, as you type!
vim.opt.inccommand = "split"

-- Case-insensitive searching UNLESS \C or capital in search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- enhanced colors
vim.opt.termguicolors = true

-- Set the border style of floating windows.
vim.opt.winborder = "single"

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 8

-- Keep signcolumn on by default
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

-- Decrease update time
vim.opt.updatetime = 50
vim.opt.colorcolumn = "80"
vim.opt.timeoutlen = 300

-- Sets how neovim will display certain whitespace in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = false
vim.opt.listchars = { eol = "↵", tab = "→ ", nbsp = "·", space = "·", trail = "~" }

-- Folding
vim.opt.foldcolumn = "1"
vim.opt.foldmethod = "indent"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.fillchars = { eob = " ", fold = " ", foldopen = "", foldsep = " ", foldclose = "", diff = "╱" }

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Don't show the mode, since it's already in status line
vim.opt.showmode = false
vim.opt.laststatus = 3

-- spell check
if not vim.g.vscode then
	vim.opt.spell = true
end

-- netrw
vim.g.netrw_banner = 0

-- mouse support
vim.opt.mouse = "a"

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.opt.clipboard = "unnamedplus"

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.hl_op()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

-- Set line break and wrap text in latex files
vim.api.nvim_create_autocmd("BufEnter", {
	desc = "Set line break and wrap text in latex files",
	pattern = { "*.tex", "*.bib" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
	end,
})

-- Set python paths
vim.g.pyenv = vim.fn.expand("~/.virtualenvs/neovim")
vim.g.python3_host_prog = vim.fn.expand(vim.g.pyenv .. "/bin/python3")
local pyenv_bin = vim.g.pyenv .. "/bin"
if not string.find(vim.env.PATH or "", pyenv_bin, 1, true) then
	vim.env.PATH = (vim.env.PATH or "") .. ":" .. pyenv_bin
end

-- Custom filetypes
vim.filetype.add({
	pattern = {
		[".*.ipynb"] = "ipynb",
		[".*.png"] = "png",
		[".*.jpg"] = "jpg",
		[".*.jpeg"] = "jpeg",
		[".*.gif"] = "gif",
		[".*.webp"] = "webp",
		[".*.avif"] = "avif",
	},
})
vim.treesitter.language.register("markdown", { "vimwiki", "octo" })

-- Distinguish <Tab> and <C-i> in terminals that support it
vim.keymap.set("n", "<C-i>", "<C-i>", { noremap = true })

-- Terminal settings
vim.api.nvim_create_autocmd("TermOpen", {
	group = vim.api.nvim_create_augroup("custom-term-open", { clear = true }),
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.opt_local.statuscolumn = ""
		vim.opt_local.spell = false
		vim.opt_local.foldcolumn = "0"
		vim.opt_local.signcolumn = "no"
	end,
})

vim.api.nvim_create_user_command("Terminal", function()
	vim.cmd.vnew()
	vim.cmd.term()
	vim.cmd.wincmd("J")
	vim.api.nvim_win_resize(0, -1, 10)
end, {})

-- Restore cursor shape on exit
vim.api.nvim_create_autocmd({ "VimLeave" }, {
	group = vim.api.nvim_create_augroup("restore_cursor_shape_on_exit", { clear = true }),
	desc = "restore the cursor shape on exit of neovim",
	command = "set guicursor=a:ver20",
})

-- Clipboard. Prefer wl-clipboard: inside a terminal pane on Wayland it owns the
-- real clipboard, while an OSC 52 write only makes the terminal host do the copy
-- (herdr answers an OSC 52 query with a "copied to clipboard" popup and no text).
-- OSC 52 stays as the fallback for a plain SSH or TTY session without Wayland.
--
-- Inside herdr a pane keeps the server's WAYLAND_DISPLAY even when the attached
-- client is on another machine, so wl-copy alone only reaches this workstation's
-- clipboard. herdr forwards a pane's OSC 52 write to its foreground client, which
-- re-emits it to the terminal hosting that client (kitty on macOS included), so
-- write both: wl-copy for the local Wayland clipboard and OSC 52 for whichever
-- client is attached.
local function paste()
	return {
		vim.fn.split(vim.fn.getreg(""), "\n"),
		vim.fn.getregtype(""),
	}
end

local osc52 = require("vim.ui.clipboard.osc52")

local function wl_copy(args)
	return function(lns)
		-- nvim already encodes linewise/blockwise endings in `lns` (linewise
		-- arrives with a trailing empty element), same input osc52.copy gets.
		-- wl-copy forks a selection-owner child that inherits stdout/stderr;
		-- vim.system:wait() only completes once those pipes close, so disable both.
		vim.system(args, { stdin = table.concat(lns, "\n"), stdout = false, stderr = false }):wait()
	end
end

local function wl_copy_and_osc52(reg)
	local wl = wl_copy({ "wl-copy" })
	local osc = osc52.copy(reg)
	return function(lns)
		wl(lns)
		osc(lns)
	end
end

if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
	local in_herdr = vim.env.HERDR_ENV == "1"
	vim.g.clipboard = {
		name = in_herdr and "wl-clipboard+OSC52" or "wl-clipboard",
		-- provider#clipboard uses `copy['*'] != copy['+']`, which fails with E691
		-- when one entry is a function and the other an argv list: keep both
		-- entries the same type (both functions under herdr).
		copy = {
			["+"] = in_herdr and wl_copy_and_osc52("+") or { "wl-copy" },
			["*"] = in_herdr and wl_copy({ "wl-copy", "--primary" }) or { "wl-copy", "--primary" },
		},
		paste = {
			["+"] = { "wl-paste", "--no-newline" },
			["*"] = { "wl-paste", "--primary", "--no-newline" },
		},
	}
else
	vim.g.clipboard = {
		name = "OSC 52",
		copy = {
			["+"] = osc52.copy("+"),
			["*"] = osc52.copy("*"),
		},
		paste = {
			["+"] = paste,
			["*"] = paste,
		},
	}
end
vim.opt.clipboard:append({ "unnamed", "unnamedplus" })
