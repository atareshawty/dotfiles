local fn = vim.fn

fn['plug#begin']('~/.config/nvim/plugged')

fn['plug#']('chaoren/vim-wordmotion')
fn['plug#']('farmergreg/vim-lastplace')
fn['plug#']('github/copilot.vim')
fn['plug#']('hashivim/vim-terraform')
fn['plug#']('janko-m/vim-test')
fn['plug#']('jlanzarotta/bufexplorer')
fn['plug#']('jtratner/vim-flavored-markdown')
fn['plug#']('junegunn/fzf', { ['do'] = fn['fzf#install'] })
fn['plug#']('junegunn/fzf.vim')
fn['plug#']('kassio/neoterm')
fn['plug#']('navarasu/onedark.nvim')
fn['plug#']('neovim/nvim-lspconfig', { tag = 'v2.5.0' })
-- Completion menu: LSP, file paths, buffer words. The v1 tag gets a prebuilt fuzzy matcher
fn['plug#']('saghen/blink.cmp', { tag = 'v1.*' })
fn['plug#']('nvim-treesitter/nvim-treesitter', { ['do'] = ':TSUpdate' })
fn['plug#']('scrooloose/nerdtree')
fn['plug#']('sonph/onehalf', { rtp = 'vim' })
fn['plug#']('stevearc/aerial.nvim', { tag = 'v4.1.0' })
fn['plug#']('tomtom/tcomment_vim')
-- Automatically end certain structures (ruby blocks, etc)
fn['plug#']('tpope/vim-endwise')
fn['plug#']('vim-airline/vim-airline')

fn['plug#end']()
