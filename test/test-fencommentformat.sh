#!/bin/sh
set -eu

program=$1
input=$2

for format in 'plain' '%%s' '%s %s' '%s %d' '%s %n' '%100s' '%s %' ''; do
    if output=$("$program" --fencommentformat "$format" --quiet "$input" 2>&1); then
        echo "Expected rejection of format: $format" >&2
        exit 1
    fi
    case "$output" in
        *'--fencommentformat requires'*) ;;
        *) echo "Missing format error for: $format" >&2; exit 1 ;;
    esac
done

output=$("$program" --fencomments --fencommentformat '[[%%%s%%]]' --quiet "$input")
case "$output" in
    *'[[%rnbqkbnr/pppppppp/8/8/8/1P6/P1PPPPPP/RNBQKBNR b KQkq - 0 1%]]'*) ;;
    *) echo "Formatted per-move FEN not found" >&2; exit 1 ;;
esac

output=$("$program" -F --fencommentformat '[[%s]]' --quiet "$input")
case "$output" in
    *'[['*']] }'*) ;;
    *) echo "Formatted final FEN not found" >&2; exit 1 ;;
esac
