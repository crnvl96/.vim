vim9script

# :Grep [args]  [flags/globs/paths]  ->  results in the quickfix list
# Search tool: ripgrep, falling back to GNU grep.
# Arguments are passed raw to the tool (shell-style quoting), e.g.
#   :Grep "foo bar" src/    :Grep TODO -t py    :Grep pattern -g '*.ts'
# A pattern starting with '-' needs -e, e.g. :Grep -e '-foo' (same as rg/grep).
# Note: the grep branch has no --smart-case/-t/-g; use -i / --include='*.ts'.
var grepprg: string
var efm: string

if executable('rg')
  grepprg = 'rg --vimgrep --smart-case'
  efm = '%f:%l:%c:%m'
else
  # With -r and no path operand, GNU grep searches the current directory.
  grepprg = 'grep -rnIH --exclude-dir=.git'
  efm = '%f:%l:%m'
endif

&grepprg = grepprg      # wire built-in :grep/:lgrep to the same tool
&grepformat = efm

def Search(name: string, args: string, location: bool)
  var out = systemlist(grepprg .. ' ' .. args)
  var pat = '^.\{-}:\d\+:'
  var hits = out->copy()->filter((_, v) => v =~ pat)
  var errs = out->copy()->filter((_, v) => v !~ pat)
  var title = ':' .. name .. ' ' .. args
  if location
    setloclist(0, [], ' ', {lines: hits, efm: efm, title: title})
    lwindow     # opens the location window when there are recognized entries
  else
    setqflist([], ' ', {lines: hits, efm: efm, title: title})
    cwindow     # opens the quickfix window when there are recognized entries
  endif
  if !empty(errs)
    echohl WarningMsg | echo join(errs, "\n") | echohl None
  elseif empty(hits)
    echo name .. ': no matches'
  endif
enddef

command! -nargs=+ -complete=file Grep Search('Grep', <q-args>, 0)
command! -nargs=+ -complete=file LGrep Search('LGrep', <q-args>, 1)

noremap <leader>fg :Grep<Space>
