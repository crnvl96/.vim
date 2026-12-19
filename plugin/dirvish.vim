vim9script

# File explorer (vim-dirvish, loaded from vimrc)
g:dirvish_mode = ':sort ,^.*[\/],'

# Open dirvish at the current file's directory (or the dirvish buffer itself)
noremap <leader>ee <Cmd>Dirvish<CR>
