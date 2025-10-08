#! /bin/bash

# Sane defaults!
WORDLIST=null
LENGTH=5
LINES=5
SHOWINDEX=1

#help me
printHelp () {
    echo "Generates a few lines of random words from a wordlist"
    echo "Might be good for passphrases?"
    echo "Usage: randomword <options> [lines]"
    echo
    echo "Options:"
    echo "-h, --help      -> Displays this help"
    echo "-wl, --wordlist -> Specify a wordlist"
    echo "-l, --length    -> Number of words to generate per line"
    echo "-ni, --no-index -> Do not print a number before the wordlist"
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
	-h|--help)
	    printHelp
	    shift
	    ;;
	-wl|--wordlist)
	    WORDLIST=$2
	    shift; shift
	    ;;
	-l|--length)
	    LENGTH=$2
	    shift; shift
	    ;;
	-ni|--no-index)
	    SHOWINDEX=0
	    shift
	    ;;
	[0-9]*)
	    LINES=$1
	    ((LINES--))
	    shift
	    ;;
	*)
	    echo "Unrecognized options!"
	    exit 1
	    ;;
    esac
done


if [ ! -f $WORDLIST ]; then
    echo "Please set a valid wordlist file with 'randomword.sh -f <file>'!"
    exit 1;
fi

i=0 # set repeat ticker to zero
# Prints the proper amount of words
while [ $i -le $LINES ]; do
    if [ $SHOWINDEX -eq 1 ]; then
	echo -n "$i: "
    fi

    j=$LENGTH #read the length from variable
    while [ $j -gt 0 ]; do
	echo -n $(sed "$(tr -dc 1-9 < /dev/urandom | head -c 2)!d" $WORDLIST) # Select a random line from the wordlist
	if [ $j -gt 1 ]; then
	    echo -n "-" # Spacer
	fi
	((j--))
    done
    echo
    ((i++))
done
