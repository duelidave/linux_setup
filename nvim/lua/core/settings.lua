local o = vim.o
local wo = vim.wo
local bo = vim.bo

-- Ungenutzte Remote-Provider abschalten (spart Startup + checkhealth-Warnungen).
-- Kein Plugin hier nutzt Remote-Plugins; python3 wuerde sonst an pyenv vorbei
-- /usr/bin/python3.12 greifen und pynvim einfordern.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- y/p arbeiten direkt mit der Systemzwischenablage (via xclip).
-- Achtung: d/c/x ueberschreiben sie dadurch ebenfalls -> <leader>p / <leader>x
-- in core/maps.lua umgehen das.
o.clipboard = 'unnamedplus'

o.tabstop=4
o.softtabstop=4
o.shiftwidth=4
o.cmdheight=1
o.laststatus=1
-- o.undodir='~/.nvim/undodir'

vim.cmd([[
set smarttab
set expandtab
set autoindent
set exrc
set guicursor=
set hidden
set ignorecase
set incsearch
set number
set nu
set nohlsearch
set noerrorbells
set nowrap
set noswapfile
set nobackup
set relativenumber
set scrolloff=8
set signcolumn=yes
set smartcase
set undofile
set nobackup
set hidden
set termguicolors
]])
