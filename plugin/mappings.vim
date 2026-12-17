vim9script

# Leader mappings: find a file, grep the project
nnoremap <leader>ff :find<Space>
nnoremap <leader>fg :Rg<Space>

# Copy the whole buffer to the system clipboard (cursor stays put)
noremap <leader>y <Cmd>%yank +<CR>

# Move between windows with Ctrl+h/j/k/l
noremap <C-h> <C-w>h
noremap <C-j> <C-w>j
noremap <C-k> <C-w>k
noremap <C-l> <C-w>l

# Esc also clears search highlighting, in normal, insert, visual and select modes
noremap <Esc> <Cmd>nohlsearch<CR><Esc>
inoremap <Esc> <Cmd>nohlsearch<CR><Esc>
xnoremap <Esc> <Cmd>nohlsearch<CR><Esc>
snoremap <Esc> <Cmd>nohlsearch<CR><Esc>
# Don't wait a full second to tell a lone Esc from an arrow-key sequence
set ttimeout ttimeoutlen=50
