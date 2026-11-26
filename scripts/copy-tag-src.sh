#!/bin/bash
# Prepares an engine + module tree corresponding to a Git tag by setting up
# directories and copying files.

set -eu
set -o pipefail

. $(dirname $0)/src-dirs.bash
cd $(dirname $0)/..

tag=$1
repo=${TOME_SRC:-t-engine4}
gittag=tome-$tag

if ! git -C "$repo" rev-parse --verify "$gittag^{commit}" >/dev/null 2>&1; then
    echo "Git tag '$gittag' not found in '$repo'" 1>&2
    exit 1
fi

tmpdir=$(mktemp -d)
trap "rm -rf $tmpdir" EXIT SIGINT SIGTERM
trap "rm -rf $tag" ERR

# Extract the tag without touching the source checkout's working tree.
git -C "$repo" archive "$gittag" | tar -x -C "$tmpdir"

rm -rf $tag
mkdir $tag
while read src dst; do
    # Canonicalize destination directory
    destdir=$(readlink -f $tag/$dst)

    mkdir -p $destdir
	(cd $tmpdir/$src && cp -v --parents $(find . -name '*.lua') $destdir)
done < <(list_dirs)
