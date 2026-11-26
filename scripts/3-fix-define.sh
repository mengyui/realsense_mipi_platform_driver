#! /usr/bin/env bash

ROOT_DIR=$(dirname $(dirname $(realpath $0)))
SRC_DIR=$(realpath $1)
TARGET_DIR="${ROOT_DIR}/src"

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
    echo "Usage: $0 path-to-source-directory" >&2
    exit 1
fi

find "$TARGET_DIR" -type f \( -name '*.c' -o -name '*.h' \) \
    -exec sh -c '
        for file do
            if grep -Fq "#include \"gmsl-dt.h\"" "$file"; then
                continue
            fi
            sed -i "" \
                -e "/^#include <media\\/gmsl-link\\.h>$/a\\
#include \"gmsl-dt.h\"" \
                "$file"
        done
    ' sh {} +
