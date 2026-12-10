#!/bin/bash
# Build HudClock; with --install, also deploy it to the Vintage Story Mods folder.
# Usage: ./build.sh [--install] [--test]
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODS_DIR="${VINTAGE_STORY_DATA:-$HOME/.config/VintagestoryData}/Mods"
HUDSHELF_CACHE="$HOME/.cache/hudclock/HudShelf"
# Pinned so the script never builds unreviewed upstream code. Bump deliberately.
HUDSHELF_COMMIT="8441196d804ab71f100236108275bd8d33149d72"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

INSTALL=false
TEST=false
for arg in "$@"; do
    case "$arg" in
        --install) INSTALL=true ;;
        --test) TEST=true ;;
        *) echo -e "${RED}Unknown option: $arg${NC}"; exit 1 ;;
    esac
done

if [ -z "$VINTAGE_STORY" ]; then
    echo -e "${RED}Error: VINTAGE_STORY environment variable is not set.${NC}"
    echo "  export VINTAGE_STORY=/opt/vintagestory"
    exit 1
fi

# HudShelf.dll is a compile-time reference. Use HUDSHELF_DLL or a sibling
# ../HudShelf build if present; otherwise build a cached clone once.
if [ -z "$HUDSHELF_DLL" ] && ! ls "$SCRIPT_DIR"/../HudShelf/bin/*/HudShelf.dll >/dev/null 2>&1; then
    if [ ! -d "$HUDSHELF_CACHE" ]; then
        echo -e "${YELLOW}HudShelf not found; cloning it to $HUDSHELF_CACHE${NC}"
        git clone https://github.com/Elocrypt/HudShelf.git "$HUDSHELF_CACHE"
        git -C "$HUDSHELF_CACHE" checkout --quiet "$HUDSHELF_COMMIT"
    fi
    # Only build the reviewed commit, including when the cache is reused.
    if [ "$(git -C "$HUDSHELF_CACHE" rev-parse HEAD)" != "$HUDSHELF_COMMIT" ]; then
        echo -e "${RED}Error: $HUDSHELF_CACHE is not at pinned commit $HUDSHELF_COMMIT. Delete it and rerun.${NC}"
        exit 1
    fi
    dotnet build "$HUDSHELF_CACHE/HudShelf.csproj" -c Release -v q
    export HUDSHELF_DLL="$HUDSHELF_CACHE/bin/Release/HudShelf.dll"
fi

DEPLOY=false
$INSTALL && DEPLOY=true

echo -e "${GREEN}Building HudClock...${NC}"
dotnet build "$SCRIPT_DIR/HudClock.sln" -c Release /p:DeployMod=$DEPLOY

if $TEST; then
    dotnet test "$SCRIPT_DIR/HudClock.sln" -c Release --no-build
fi

if $INSTALL; then
    # The csproj's DeployToVintagestoryMods target copied the build to Mods/HudClock.
    # A packaged zip with the same modid would load alongside it.
    for z in "$MODS_DIR"/HudClock_*.zip; do
        [ -e "$z" ] && echo -e "${YELLOW}Warning: $z has the same mod ID as the deployed folder; remove or move it.${NC}"
    done
    echo -e "${GREEN}Installed to $MODS_DIR/HudClock. Restart Vintage Story to load it.${NC}"
fi
