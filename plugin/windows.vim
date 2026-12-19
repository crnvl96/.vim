vim9script

# Splits and window navigation
set splitright splitbelow
set splitkeep=screen            # keep text on the same screen line when opening/closing splits

# Move between windows with Ctrl+h/j/k/l
noremap <C-h> <C-w>h
noremap <C-j> <C-w>j
noremap <C-k> <C-w>k
noremap <C-l> <C-w>l
# Close/arrange windows
noremap <Leader>wc <C-w>c
noremap <Leader>wL <C-w>L
noremap <Leader>wK <C-w>K
noremap <Leader>wH <C-w>H
noremap <Leader>wJ <C-w>J
noremap <Leader>wo <C-w>o
noremap <Leader>ws <C-w>s
noremap <Leader>wv <C-w>v
noremap <Leader>wx <C-w>x
