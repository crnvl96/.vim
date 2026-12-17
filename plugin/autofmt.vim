vim9script

# :Autofmt (markdown and text buffers only) toggles hard-wrapping as you type.
# Turning it on reflows the whole buffer (same as ggVGgq), then sets
# 'autoindent' and 'textwidth' and adds 'a' to 'formatoptions' so paragraphs
# stay wrapped while you edit. Turning it off restores the previous settings.
# Uses the buffer's 'textwidth' if one is already set (e.g. by .editorconfig),
# otherwise g:autofmt_textwidth.
g:autofmt_textwidth = get(g:, 'autofmt_textwidth', 80)

def AutofmtToggle()
  if exists('b:autofmt_saved')
    var saved = b:autofmt_saved
    &l:textwidth = saved.tw
    &l:autoindent = saved.ai
    &l:formatoptions = saved.fo
    unlet b:autofmt_saved
    echo 'Autofmt: off'
    return
  endif
  if !&modifiable
    echohl WarningMsg | echo 'Autofmt: buffer is not modifiable' | echohl None
    return
  endif
  b:autofmt_saved = {tw: &l:textwidth, ai: &l:autoindent ? true : false, fo: &l:formatoptions}
  if &l:textwidth == 0
    &l:textwidth = g:autofmt_textwidth
  endif
  setlocal autoindent formatoptions+=tan
  # Reflow the whole buffer, then put the view back where it was
  var view = winsaveview()
  keepjumps silent normal! gggqG
  winrestview(view)
  echo 'Autofmt: on (textwidth=' .. &l:textwidth .. ')'
enddef

def EnableAutofmt()
  # Drop the command again if the buffer's filetype changes to something else
  var prev = get(b:, 'undo_ftplugin', '')
  b:undo_ftplugin = (empty(prev) ? '' : prev .. '|')
        .. 'silent! delcommand -buffer Autofmt'
  command! -buffer -bar Autofmt AutofmtToggle()
enddef

augroup Autofmt
  autocmd!
  autocmd FileType markdown,text EnableAutofmt()
augroup END
