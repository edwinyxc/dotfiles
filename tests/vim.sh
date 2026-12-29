#!/usr/bin/env bash
# Test a single copied vimrc with stock Vim, or the full Nix-wrapped editor.
set -euo pipefail
editor=$(realpath "$(command -v "${1:-vim}")")
profile=${2:-minimal}
case "$profile" in minimal|no-rg|vim-only|full) ;; *) exit 2 ;; esac
root=$(mktemp -d -t vim-test.XXXXXXXX)
trap 'rm -rf -- "$root"' EXIT
export HOME=$root XDG_CONFIG_HOME=$root/config XDG_CACHE_HOME=$root/cache
export XDG_STATE_HOME=$root/state XDG_DATA_HOME=$root/data TERM=xterm-256color
unset VIMINIT EXINIT GVIMINIT VIM VIMRUNTIME TMUX TMUX_PANE
export VIM_TEST_PROFILE=$profile
test_path=$PATH
if [[ $profile != full ]]; then
  cp "$(dirname "$0")/../system/vimrc" "$HOME/.vimrc"
fi
if [[ $profile == no-rg || $profile == vim-only ]]; then
  test_path=$root/bin
  mkdir "$test_path"
  for tool in sh tee; do ln -s "$(command -v "$tool")" "$test_path/$tool"; done
  if [[ $profile == no-rg ]]; then
    ln -s "$(command -v grep)" "$test_path/grep"
  fi
fi
# Capture explicit clipboard writes without touching the real server or desktop.
if [[ $profile == minimal || $profile == full ]]; then
  mkdir "$root/bin"
  cat > "$root/bin/tmux" <<'SH'
#!/bin/sh
[ "$*" = 'load-buffer -w -' ] || exit 1
cat >> "$HOME/copied"
SH
  chmod +x "$root/bin/tmux"
  export TMUX="$root/socket,0,0"
  test_path="$root/bin:$PATH"
fi
mkdir -p "$root/project/src dir" "$root/project/.git"
cd "$root/project"
printf 'needle\n' > 'src dir/a.c'
printf 'needle\n' > 'src dir/b.c'
printf 'needle\n' > .git/ignore.c
printf 'a=1\r\n' > check.py
touch check.js check.html check.css
cat > "$root/check.vim" <<'VIM'
set nomore
call assert_equal('', v:errmsg)
call assert_equal(':find ', maparg(' f', 'n'))
call assert_match(':buffer $', maparg(' b', 'n'))
call assert_equal(':grep! ', maparg(' g', 'n'))
call assert_equal('', maparg("\<C-I>", 'n'))
call assert_equal('', maparg("\<C-O>", 'n'))
call assert_equal(1, &undofile)
call assert_true(isdirectory(expand(&undodir)))
call assert_equal(0, &exrc)
let full = $VIM_TEST_PROFILE ==# 'full'
for cmd in ['Files', 'Buffers', 'Rg', 'History', 'ALEFix']
  call assert_equal(full, exists(':' .. cmd) == 2, cmd)
endfor
for cmd in ['FZFMru', 'TagbarToggle', 'SlimeSend', 'GutentagsUpdate']
  call assert_notequal(2, exists(':' .. cmd), cmd)
endfor
if !full
  call assert_equal($HOME .. '/.vimrc', $MYVIMRC)
endif
if $VIM_TEST_PROFILE ==# 'no-rg'
  call assert_false(executable('rg'))
  call assert_match('^grep ', &grepprg)
elseif $VIM_TEST_PROFILE ==# 'vim-only'
  call assert_false(executable('grep'))
  call assert_equal('internal', &grepprg)
endif
if full
  call assert_equal(0, g:ale_set_loclist)
  call assert_equal(0, g:ale_fix_on_save)
  call assert_true(g:ale_disable_lsp)
  call assert_match('clever-f', maparg('f', 'n'))
  call assert_match('EasyAlign', maparg('ga', 'n'))
endif
try
  let g:visited = []
  2,$FileList | cfdo call add(g:visited, expand('%:t'))
  call assert_equal(['b.c', 'a.c'], g:visited)
  edit check.py
  call assert_equal('dos', &fileformat)
  call assert_equal(4, &l:shiftwidth)
  call setline(1, 'a    = 1')
  write
  call assert_equal(["a    = 1\r", ''], readfile('check.py', 'b'))
  call assert_true(filereadable(undofile(expand('%:p'))))
  for name in ['check.js', 'check.html', 'check.css']
    execute 'edit ' .. name
    call assert_equal(2, &l:shiftwidth, name)
  endfor
  edit next.txt
  call assert_equal(8, &l:shiftwidth)
  call assert_false(&l:expandtab)
  call assert_notequal(79, &l:textwidth)
  call feedkeys(" fa.c\<CR>", 'xt')
  call assert_equal('a.c', expand('%:t'))
  call feedkeys(" bnext.txt\<CR>", 'xt')
  call assert_equal('next.txt', expand('%:t'))
  call feedkeys("  ", 'xt')
  call assert_equal('a.c', expand('%:t'))
  let scope = &grepprg ==# 'internal' ? '**/*.c' : '.'
  call feedkeys(" gneedle " . scope . "\<CR>", 'xt')
  call assert_equal(2, len(getqflist()))
  call assert_true(getqflist(#{winid: 0}).winid > 0)
  cclose
  cfirst
  normal ]q
  call assert_equal(2, getqflist(#{idx: 0}).idx)
  normal [q
  call assert_equal(1, getqflist(#{idx: 0}).idx)
  let saved = getqflist()
  call assert_true(filereadable(bufname(saved[0].bufnr)))
  call assert_equal(0, stridx(saved[0].text, 'needle'))
  call feedkeys(" lneedle " . scope . "\<CR>", 'xt')
  lclose
  call assert_equal(2, len(getloclist(0)))
  lfirst
  normal ]l
  call assert_equal(2, getloclist(0, #{idx: 0}).idx)
  normal [l
  call assert_equal(1, getloclist(0, #{idx: 0}).idx)
  call assert_equal(saved, getqflist())
  let g:visited = []
  FindFile *.c | cfdo call add(g:visited, expand('%:t'))
  call assert_equal(['a.c', 'b.c'], sort(g:visited))
  call assert_equal(2, len(getqflist()))
  call assert_true(filereadable(bufname(getqflist()[0].bufnr)))
  cclose
  colder
  call assert_equal(saved, getqflist())
  FindFile *.missing
  call assert_equal([], getqflist())
  if !empty($TMUX) && exists('v:clipproviders')
    call assert_equal('terminal', v:clipmethod)
    call assert_notmatch('unnamed', &clipboard)
    enew!
    call setline(1, ['中文', 'local'])
    normal! "+yy
    normal! jyyddp
    normal! gg0v"+y
    call assert_equal(['中文', '中'], readfile($HOME .. '/copied', 'b'))
  endif
catch
  call add(v:errors, v:throwpoint .. ': ' .. v:exception)
endtry
call writefile(v:errors, $HOME .. '/errors')
qa!
VIM
if ! printf 'skip.c\nsrc dir/b.c\n\nsrc dir/a.c\nsrc dir/b.c\n' |
    timeout 20 env PATH="$test_path" "$editor" -i NONE --not-a-term -S "$root/check.vim" \
    - > "$root/output" 2>&1 || ! test -f "$root/errors"; then
  tr -cd '[:print:]\n' < "$root/output" | tail -c 700
  exit 1
fi
if test -s "$root/errors"; then
  cat "$root/errors"
  exit 1
fi
echo "Vim $profile checks passed"
