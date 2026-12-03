# $ZDOTDIR/alias/zsh.zsh: general Zsh aliases and functions

alias sudo='sudo '

alias help='run-help'

# Print helpers
alias ppath='print -Dl $path'

function printd() {
    # Print dictionary in two columns.
    # P: expand parameter name; kv: keys and values
    # @: split in quoted words; 1: first positional argument
    print -aC2 "${(Pkv@)1}"
}
