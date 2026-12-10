#!/bin/bash

WORKDIR="/public/home/xyhuang/hxy/Genefamily/AL/raw_allpepdata/copy"

cd "$WORKDIR" || exit 1

OUTDIR="oneline_output"
MERGED="merged.fa"

mkdir -p "$OUTDIR"

rm -f "$OUTDIR"/*_oneline.fasta

for file in ./*.fa; do

    [ -f "$file" ] || continue

    base=$(basename "$file" .fa)

    [[ "$base" == "merged" ]] && continue

    outfile="${OUTDIR}/${base}_oneline.fasta"

    awk -v prefix="$base" '

    /^>/ {
        if (count > 0) {
            print seq
        }

        count++

        if (count == 1) {
            print ">" prefix "."
        } else {
            print ">" prefix "." count-1
        }

        seq = ""
        next
    }

    {
        gsub(/[[:space:]]/, "", $0)
        seq = seq $0
    }

    END {
        if (count > 0) {
            print seq
        }
    }

    ' "$file" > "$outfile"

done

shopt -s nullglob

files=("$OUTDIR"/*_oneline.fasta)

(( ${#files[@]} > 0 )) || exit 1

cat "${files[@]}" > "$MERGED"
