" Use the bundled vim-plug and store downloads outside the checkout.
let s:config_dir = fnamemodify(expand('<sfile>:p'), ':h')
execute 'source ' . fnameescape(s:config_dir . '/autoload/plug.vim')

let s:data_dir = empty($XDG_DATA_HOME) ? expand('~/.local/share') : $XDG_DATA_HOME
call plug#begin(s:data_dir . '/vim/plugged')
Plug 'junegunn/fzf'
Plug 'junegunn/fzf.vim'
Plug 'preservim/nerdtree'
Plug 'vim-scripts/a.vim'
Plug 'chrisbra/csv.vim'
if v:version >= 902
    Plug 'lervag/vimtex'
elseif v:version >= 901
    Plug 'lervag/vimtex', { 'tag': 'v2.18' }
else
    Plug 'lervag/vimtex', { 'tag': 'v2.15' }
endif
call plug#end()
