vim9script

# LSP client (lsp.vim, loaded from vimrc)
# Completion needs nothing extra here: the plugin sets 'omnifunc' per buffer
# and autocomplete.vim already has "o" in 'complete'.

g:lsp_server_list = [
  {
    filetypes: ['go', 'gomod', 'gowork', 'gotmpl'], name: 'gopls',
    cmd: ['gopls'], rootPatterns: ['go.work', 'go.mod', '.git'],
    settings: {
      gopls: {
        staticcheck: true
      }
    },
  },
  {
    filetypes: ['vim'],
    name: 'vim9ls',
    cmd: function('vim9ls#Command')
  }
]

g:lsp_client_config = {
  highlight_delay: 150,
}

def LspBuffer()
  setlocal tagfunc=lsp#TagFunc
  # K shows a hover popup instead of :help / man
  setlocal keywordprg=:LspHover

  nnoremap <buffer> <leader>ld         <Cmd>LspDefinition<CR>
  nnoremap <buffer> <Leader>lD <Cmd>LspDeclaration<CR>
  nnoremap <buffer> <Leader>lt <Cmd>LspTypeDefinition<CR>
  nnoremap <buffer> <Leader>li <Cmd>LspImplementation<CR>
  nnoremap <buffer> <Leader>lr <Cmd>LspReferences<CR>
  nnoremap <buffer> <Leader>ls <Cmd>LspOutline<CR>
  nnoremap <buffer> <Leader>ld <Cmd>LspDiag<CR>
  nnoremap <buffer> <Leader>ln <Cmd>LspRename<CR>
  nnoremap <buffer> <Leader>la <Cmd>LspCodeAction<CR>
  nnoremap <buffer> <Leader>lf <Cmd>LspFormat<CR>
  xnoremap <buffer> <Leader>lf <Cmd>LspFormat<CR>
  nnoremap <buffer> <Leader>lh <Cmd>LspInlayHint<CR>
  nnoremap <buffer> [d         <Cmd>LspDiagPrev<CR>
  nnoremap <buffer> ]d         <Cmd>LspDiagNext<CR>
enddef

# Not FileType: a server that is not installed leaves the buffer as it was
augroup LspConfig
  autocmd!
  autocmd User LspAttached LspBuffer()
augroup END
