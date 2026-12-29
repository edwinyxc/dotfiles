" Full profile only.
if !has('gui_running') && &term =~ '^\%(screen\|tmux\)'
  let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
  let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
endif
if has('cursorshape')
  let &t_SI .= "\<Esc>[5 q"
  let &t_SR .= "\<Esc>[4 q"
  let &t_EI .= "\<Esc>[0 q"
endif
set t_Co=256 termguicolors ttymouse=xterm2
set lazyredraw cursorline laststatus=2 visualbell t_vb=
set statusline=%F%m%r%h%w%=(%{&ff}/%Y)\ (line\ %l\/%L,\ col\ %c)
set background=dark
colorscheme habamax
set list
let &listchars = 'tab:¦ '
set nobackup nowritebackup noswapfile
set clipboard+=unnamedplus
set textwidth=80 colorcolumn=80 formatoptions=tcrqnb
set spell spelllang=en_au
set updatetime=300 completeopt=menu,menuone,longest,preview,popup
set shortmess+=c signcolumn=yes

if !empty($NOTES_DIR)
  nnoremap <leader>nn :edit $NOTES_DIR/.<CR>:cd $NOTES_DIR<CR>
endif
cnoremap w!! w !sudo tee > /dev/null <C-R>=shellescape(expand('%:p'), 1)<CR>

" Keep fuzzy search opt-in via :Files, :Buffers, :Rg and :History.
nnoremap <silent> <leader>F :History<CR>
xmap ga <Plug>(EasyAlign)
nmap ga <Plug>(EasyAlign)
let g:python_pep8_indent_hang_closing = 0

" Keep :lgrep results intact when background checks finish.
let g:ale_set_loclist = 0
" CLI diagnostics only. Run :ALEFix explicitly to format Python.
let g:ale_disable_lsp = 1
let g:ale_linters_explicit = 1
let g:ale_linters = {'python': ['ruff'], 'nix': ['statix']}
let g:ale_fixers = {'python': ['ruff', 'ruff_format']}
let g:ale_fix_on_save = 0
let g:ale_sign_error = 'E:'
let g:ale_sign_warning = 'W:'
let g:ale_virtualtext_cursor = 1
