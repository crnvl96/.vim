vim9script

# Key mappings. Leader is <Space> (set in vimrc).
# Ported (minus the mini.clue popup, which has no vim equivalent) from
# crnvl96/nvim plugin/30_keymaps.lua, merged with the previous local mappings.

# --- Search -------------------------------------------------------------
# Esc also clears search highlighting (normal, visual/select, insert, operator-pending)
noremap <Esc> <Cmd>nohlsearch<CR><Esc>
vnoremap <Esc> <Cmd>nohlsearch<CR><Esc>
inoremap <Esc> <Cmd>nohlsearch<CR><Esc>
onoremap <Esc> <Cmd>nohlsearch<CR><Esc>
# Don't wait a full second to tell a lone Esc from an arrow-key sequence
set ttimeout ttimeoutlen=50

# --- Scrolling ----------------------------------------------------------
# Scroll half a page, keep the cursor line centered
noremap <C-d> <C-d>zz
xnoremap <C-d> <C-d>zz
noremap <C-u> <C-u>zz
xnoremap <C-u> <C-u>zz

# --- Editing ------------------------------------------------------------
# Yank to end of line (like D/C), keeping Y consistent with other capitals
noremap Y yg_
# Paste without clobbering the register in visual mode
xnoremap p P
# Re-select the block after indenting so you can repeat
xnoremap > >gv
xnoremap < <gv

# Copy the whole buffer to the system clipboard (cursor stays put)
noremap <leader>y <Cmd>%yank +<CR>

# --- Find / grep --------------------------------------------------------
# Leader mappings: find a file, grep the project
noremap <leader>ff :find<Space>
noremap <leader>fg :Grep<Space>

# --- File explorer ------------------------------------------------------
# Open dirvish at the current file's directory (or the dirvish buffer itself)
noremap <leader>e <Cmd>Dirvish<CR>

# --- UI toggles ---------------------------------------------------------
noremap <Leader>uw <Cmd>setlocal wrap!<CR>

# --- Windows ------------------------------------------------------------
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

noremap <Leader>ee :Vifm<CR>

# --- Command-line editing -----------------------------------------------
# Readline-style movement
cnoremap <C-a> <Home>
cnoremap <C-e> <End>
cnoremap <C-f> <Right>
cnoremap <C-b> <Left>
cnoremap <M-f> <C-Right>
cnoremap <M-b> <C-Left>
# <C-f> normally opens the command-line window; move it to <M-h>
cnoremap <M-h> <C-f>
# Delete the whole command line (not just to start of line)
cnoremap <C-u> <End><C-u>
# Delete previous word (explicit; same as default, kept for parity)
cnoremap <C-w> <C-w>
# Up/Down / Ctrl-p/Ctrl-n walk history. When the wildmenu popup is open,
# close it first so you land on the full history instead of a match
# (same pattern as the <Up>/<Down> mappings in cmdline.vim).
cnoremap <expr> <C-p> wildmenumode() ? "\<C-e>\<S-Up>" : "\<S-Up>"
cnoremap <expr> <C-n> wildmenumode() ? "\<C-e>\<S-Down>" : "\<S-Down>"

# Delete back to (not including) the previous '/', keeping the slash:
#   path/to/file -> path/to/
#   path         -> (empty)
#   /path        -> /
#   /path/       -> /path/   (no change: nothing between cursor and slash)
# With the cursor away from the end of the line, the text between the
# previous '/' and the cursor is removed. Applies to :, / and ? command
# lines, like readline's unix-filename-rubout.
def DeleteBackToSlash(): string
  const line = getcmdline()
  const pos = getcmdpos()
  const before = strpart(line, 0, max([0, pos - 1]))
  const tail = strpart(line, pos - 1)
  const k = strridx(before, '/')
  const head = k == -1 ? '' : strpart(before, 0, k + 1)
  setcmdpos(strlen(head) + 1)
  return head .. tail
enddef
cnoremap <M-BS> <C-\>e<SID>DeleteBackToSlash()<CR>
