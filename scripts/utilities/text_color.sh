#!/bin/bash

set_color() {
    # usage: set_color [styles...]
    # Will set the style for the following text
    # styles: reset, bold, underline, red, green, yellow, blue, magenta, cyan, white

    codes=""

    while [ $# -gt 0 ]; do
        case "$1" in
            reset)     codes="${codes}0;" ;;
            bold)      codes="${codes}1;" ;;
            underline) codes="${codes}4;" ;;
            black)     codes="${codes}30;" ;;
            red)       codes="${codes}31;" ;;
            green)     codes="${codes}32;" ;;
            yellow)    codes="${codes}33;" ;;
            blue)      codes="${codes}34;" ;;
            magenta)   codes="${codes}35;" ;;
            cyan)      codes="${codes}36;" ;;
            white)     codes="${codes}37;" ;;
            orange)    codes="${codes}38;5;214;" ;; # 256-color orange
            gray)      codes="${codes}38;5;245;" ;; # medium gray
            pink)      codes="${codes}38;5;205;" ;; # bright pink
            *)         ;; # ignore unknown
        esac
        shift
    done

    # remove trailing semicolon
    codes=$(printf "%s" "$codes" | sed 's/;$//')

    printf "\033[%sm" "$codes"
}
export -f set_color

text_color() {
    # usage: text_color [styles...] "your message"
    # If using single, only this line style will be changed, otherwise the following content will be
    # styles: reset (can be used with or without text), bold, underline, red, green, yellow, blue, magenta, cyan, white
    single=0

    set_color "$@"

    while [ $# -gt 1 ]; do
        case "$1" in
            single)    single=1 ;;
            *)         ;; # ignore the rest and keep only the last argument
        esac
        shift
    done

    if [[ $1 == 'reset' ]]; then
        set_color reset
        return
    fi

    printf "%s" "$1"

    if [ $single -eq 1 ]; then
        set_color reset
    fi

    printf "\n"
}
export -f text_color
