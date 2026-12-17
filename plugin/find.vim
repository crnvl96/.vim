vim9script

# :find uses fd to list files and fuzzy-matches them (Vim 9.1.0831+ 'findfunc')
if exists('+findfunc') && executable('fd')
  var fd_files: list<string> = []

  def FdFind(cmdarg: string, _: bool): list<string>
    if empty(fd_files)
      fd_files = systemlist('fd --type f --hidden --follow --exclude .git --color never')
    endif
    return empty(cmdarg) ? fd_files : matchfuzzy(fd_files, cmdarg)
  enddef

  def ResetFdFiles()
    fd_files = []
  enddef

  &findfunc = 'FdFind'

  # Re-run fd once per command line, so new files show up
  augroup FdFindCache
    autocmd!
    autocmd CmdlineEnter : ResetFdFiles()
  augroup END
endif
