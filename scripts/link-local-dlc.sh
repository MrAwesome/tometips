#!/bin/bash
# Link DLC addons from a local t-engine4 checkout into dlc/, if they have not
# already been extracted there.

set -eu

cd $(dirname $0)/..

repo=${TOME_SRC:-t-engine4}
addons=$repo/game/addons

if [ ! -d "$addons" ]; then
    exit 0
fi

mkdir -p dlc

link_dlc() {
    local version=$1
    local src=$addons/$2
    local dest=dlc/tome-$version

    if [ ! -f "$src/init.lua" ]; then
        return
    fi

    # Leave a manually extracted DLC directory alone.
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        return
    fi

    ln -sfn "$(readlink -f "$src")" "$dest"
}

link_dlc ashes-urhrok-1.1.4 tome-ashes-urhrok/tome-ashes-urhrok
link_dlc orcs-1.1.10 tome-orcs/tome-orcs
link_dlc possessors-1.7.4 tome-possessors
link_dlc cults-1.0.12 tome-cults/tome-cults
