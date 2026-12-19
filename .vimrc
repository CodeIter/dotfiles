" ~/.vimrc

" ------------------------------------
" Insrall vim-plug plugins manager
" ------------------------------------

" Configure vim-plug
if has('nvim')
  let g:PLUG_FILE=expand(stdpath('data') . '/site/autoload/plug.vim')
  let g:PLUGGED_DIR=expand(stdpath('data') . '/site/plugged')
else
  let g:PLUG_FILE=expand('~/.vim/autoload/plug.vim')
  let g:PLUGGED_DIR=expand('~/.vim/plugged')
endif

" Check if vim-plug is installed, if not, install it
if empty(glob(g:PLUG_FILE))
  silent execute '!curl -fSLo "' . g:PLUG_FILE . '" --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

" ------------------------------------
" Before Load Plugins configurations
" ------------------------------------

" Enable completion where available.
" This setting must be set before ALE is loaded.
" You should not turn this setting on if you wish to use ALE as a completion
let g:ale_completion_enabled = 1

" ------------------------------------
" Plugins Management
" ------------------------------------

call plug#begin(g:PLUGGED_DIR)

" Essential Configurations
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-abolish'

" Text Alignment and Formatting
Plug 'junegunn/vim-easy-align'
Plug 'Chiel92/vim-autoformat'

" Git Integration
Plug 'tpope/vim-fugitive'

" Navigation and Movement
Plug 'christoomey/vim-tmux-navigator'
Plug 'easymotion/vim-easymotion'
Plug 'mg979/vim-visual-multi'
Plug 'justinmk/vim-sneak'

" Indentation and Guides
Plug 'nathanaelkane/vim-indent-guides'

" Commenting and Surrounding
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'scrooloose/nerdcommenter'

" File Navigation and Management
Plug 'ctrlpvim/ctrlp.vim'
Plug 'junegunn/fzf'
Plug 'junegunn/fzf.vim'
Plug 'preservim/nerdtree'
Plug 'preservim/tagbar'

" Status Line and Icons
Plug 'ryanoasis/vim-devicons'
Plug 'airblade/vim-gitgutter'

" Markup and Languages
Plug 'editorconfig/editorconfig-vim'
Plug 'plasticboy/vim-markdown'
Plug 'vim-crystal/vim-crystal'
Plug 'dart-lang/dart-vim-plugin'
Plug 'mattn/emmet-vim'
Plug 'fatih/vim-go'

" Language and Code Assistance
Plug 'honza/vim-snippets'
"Plug 'dense-analysis/ale'
Plug 'Shutnik/jshint2.vim'
Plug 'neoclide/coc.nvim', {'branch': 'release'}

" Theme
Plug 'dracula/vim', { 'as': 'dracula' }

" ------------------------------------
" Disabled
" Require powerline font
"Plug 'vim-airline/vim-airline' \
"| Plug 'vim-airline/vim-airline-themes'

call plug#end()

" ------------------------------------
" Plugins configurations
" ------------------------------------

" Airline
"let g:airline_powerline_fonts = 1
"let g:airline#extensions#tabline#enabled = 1

" nerd commenter
" Create default mappings
let g:NERDCreateDefaultMappings = 1
" Add spaces after comment delimiters by default
let g:NERDSpaceDelims = 1
" Use compact syntax for prettified multi-line comments
let g:NERDCompactSexyComs = 1
" Align line-wise comment delimiters flush left instead of following code indentation
let g:NERDDefaultAlign = 'left'
" Set a language to use its alternate delimiters by default
let g:NERDAltDelims_java = 1
" Add your own custom formats or override the defaults
let g:NERDCustomDelimiters = { 'c': { 'left': '/**','right': '*/' } }
" Allow commenting and inverting empty lines (useful when commenting a region)
let g:NERDCommentEmptyLines = 1
" Enable trimming of trailing whitespace when uncommenting
let g:NERDTrimTrailingWhitespace = 1
" Enable NERDCommenterToggle to check all selected lines is commented or not
let g:NERDToggleCheckAllLines = 1

" editorconfig/editorconfig-vim
" To ensure that this plugin works well with Tim Pope's
" fugitive
let g:EditorConfig_exclude_patterns = ['fugitive://.*']
"au FileType gitcommit let b:EditorConfig_disable = 1

"dart-lang/dart-vim-plugin
let g:dart_html_in_string = v:true
let g:dart_style_guide = 2
let g:dart_format_on_save = v:true
"discover formatter options with dartfmt -h
"let g:dartfmt_options =
let g:dart_trailing_comma_indent = v:true

" ALE
"let g:ale_fixers = {
"\   '*': ['remove_trailing_lines', 'trim_whitespace'],
"\   'javascript': ['standard'],
"\}
" Set this variable to 1 to fix files when you save them.
"let g:ale_fix_on_save = 1
"set omnifunc=ale#completion#OmniFunc

" CoC
inoremap <silent><expr> <cr> coc#pum#visible() ? coc#_select_confirm() : "\<C-g>u\<CR>"

" ------------------------------------
" General Settings
" ------------------------------------

" Use UTF-8 encoding
set encoding=utf-8

" Set line numbers
set number

" Enable syntax highlighting
syntax enable
syntax on

" Enable Fold with marker
set foldenable
set foldmethod=marker
set foldenable
set foldmethod=marker
set foldlevel=0 " default collapsed
"set foldclose=all " close all folds when you use any command that moves the cursor
let g:fold_marker_start = '{{{'
let g:fold_marker_end = '}}}'
set foldmarker={{{,}}}
autocmd BufRead * set foldlevel=0 " set the fold level to 0 when you open a file

" Set tab width and indentation
set tabstop=2
set shiftwidth=2
set expandtab

" Show matching brackets/parentheses
set showmatch

" Enable mouse support
set mouse=a

" Highlight search results as you type
set incsearch

" Ignore case when searching, unless an uppercase letter is used
set ignorecase
set smartcase

" Enable auto-indentation
set autoindent

" Enable clipboard support
set clipboard=unnamedplus

" Enable line wrapping
set wrap

" Show hidden characters (e.g., tabs, trailing spaces)
set list
set listchars=tab:▸\ ,trail:·

" Enable line break indicators
set breakindent
set showbreak=↳

" Enable spell checking
set spell

" Set leader key
let mapleader = '\'
let mapleader = ','

" Enable persistent undo
if has('persistent_undo')
  let g:UNDODIR = expand('~/.cache/undodir')
  if !isdirectory( g:UNDODIR )
    "silent execute '!mkdir -p "' . g:UNDODIR . '"'
    call mkdir( g:UNDODIR , "", 0700)
  endif
  set undodir=g:UNDODIR
  set undofile
endif

" Save and restore the last edit position
autocmd BufReadPost *
    \ if line("'\"") > 1 && line("'\"") <= line("$") |
    \     execute 'normal! g`"zv' |
    \ endif
autocmd BufWritePost *
    \ if expand('%') != '' |
    \     execute 'normal! m"z' |
    \ endif

" ------------------------------------
" Color Scheme
" ------------------------------------

" Set default fixed theme
let g:selected_theme = "desert"
"let g:selected_theme = "dracula"

" Enable time based theme
"let g:timed_theme = "true"
let g:timed_theme = "false"

" Set time based theme
let g:selected_light_theme = "morning"
let g:selected_dark_theme = "evening"

" Override time based theme theme by dracula
"let g:selected_light_theme = "dracula"
"let g:selected_dark_theme = "dracula"

" Enable time based theme
if exists('g:timed_theme')
      \ && !empty(g:timed_theme)
      \ && g:timed_theme == "true"
  let current_hour = strftime('%H')
  if current_hour < 19
      " Morning theme
        let g:current_theme = g:selected_light_theme
        execute "colorscheme " . g:selected_light_theme
  else
      " Evening theme
        let g:current_theme = g:selected_dark_theme
        execute "colorscheme " . g:selected_dark_theme
  endif
else
  if exists('g:selected_theme')
        \ && !empty(g:selected_theme)
    execute "colorscheme " . g:selected_theme
  else
    execute "colorscheme " . "desert"
  end
endif

" ------------------------------------
" Custom functions
" ------------------------------------

" ------------------------------------
" Custom commands
" ------------------------------------

" Map the command 'w!!' to write the file as sudo
cmap w!! w !sudo tee > /dev/null %

" ------------------------------------
" Key Mapping
" ------------------------------------

" Map the F5 key to save the current file and execute it (% means current file)
nnoremap <F5> :w<CR>:!%<CR>

" ------------------------------------
" File Type-Specific Settings
" ------------------------------------

augroup filetype_settings
  autocmd!
  " Set specific indentation settings for Python files
  autocmd FileType python setlocal shiftwidth=4 tabstop=4
  " Add more file type specific settings here
  autocmd FileType yaml setlocal shiftwidth=2 tabstop=2
  autocmd FileType js,cjs,mjs,ts,cts,mts setlocal shiftwidth=2 tabstop=2
  " Use tabs for .bat, .cmd, and PowerShell files
  autocmd FileType bat,cmd,ps1,psd1,psm1 setlocal shiftwidth=2 tabstop=2 noexpandtab
augroup END
