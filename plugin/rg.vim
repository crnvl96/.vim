vim9script

# :Rg <query> [flags/globs/paths]  ->  results in the quickfix list
# Search tool: ripgrep if available, otherwise plain grep
# Arguments are passed to the tool as-is (shell-style quoting), e.g.
#   :Rg "foo bar" -t py src/      :Rg TODO -g '*.ts' -g '!*.test.ts'
# Note: grep has no -t/--type or -g/--glob; use --include='*.ts' etc. instead
def Grep(args: string)
  var out: list<string>
  var efm: string
  if executable('rg')
    # --vimgrep gives file:line:col:match
    out = systemlist('rg --vimgrep --smart-case ' .. args)
    efm = '%f:%l:%c:%m'
  else
    # No --smart-case in grep: matches are case-sensitive unless the user passes -i.
    # With -r and no path operand, GNU grep searches the current directory.
    # Args are passed as-is; a pattern starting with '-' needs the user to write it
    # themselves, e.g. Rg -e '-foo' (same rule as rg).
    out = systemlist('grep -rnIH --exclude-dir=.git ' .. args)
    efm = '%f:%l:%m'
  endif
  var pat = '^.\{-}:\d\+:'
  var hits = out->copy()->filter((_, v) => v =~ pat)
  var errs = out->copy()->filter((_, v) => v !~ pat)
  setqflist([], ' ', {lines: hits, efm: efm, title: ':Rg ' .. args})
  if !empty(hits)
    copen
  else
    cclose
  endif
  if !empty(errs)
    echohl WarningMsg | echo join(errs, "\n") | echohl None
  elseif empty(hits)
    echo 'Rg: no matches'
  endif
enddef
# Keep one of these: the second also suggests file names while you type
# command! -nargs=+ Rg Grep(<q-args>)
command! -nargs=+ -complete=file Rg Grep(<q-args>)
