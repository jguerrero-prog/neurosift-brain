#!/bin/bash
# Copies Neurosift's design system (components, tokens, fonts, theme stores) from a pinned commit.
# Usage: scripts/sync-ui.sh [path to a neurosift clone with flatironinstitute as a remote, default ../neurosift]
set -euo pipefail

# tree-region-options on jguerrero-prog/neurosift (flatironinstitute main-v3 a48a41d0 plus the Tree's choosing mode, a Toggletip fix, the Select listbox, the AppBar byline and wordmark, a default-theme option and PanelResizer).
# Re-pin to flatironinstitute once that change is merged there.
NEUROSIFT_SHA=d9219f8ebc771836911a719dafe0aa4234a1b7d1
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NEUROSIFT_DIR="${1:-$ROOT/../neurosift}"
FILES=(src/ui src/css/tokens.css src/css/fonts.css src/theme.ts src/shared/plotTheme.ts src/shared/plotColors.ts public/neurosift-logo.png src/assets/logo src/shared/brand)

git -C "$NEUROSIFT_DIR" fetch --quiet --all
STAGE="$(mktemp -d)"
git -C "$NEUROSIFT_DIR" archive "$NEUROSIFT_SHA" "${FILES[@]}" | tar -x -C "$STAGE"

mkdir -p "$ROOT/src/ui" "$ROOT/src/css" "$ROOT/src/shared/brand" "$ROOT/src/assets/logo"
rsync -a --delete "$STAGE/src/ui/" "$ROOT/src/ui/"
cp "$STAGE/src/css/tokens.css" "$STAGE/src/css/fonts.css" "$ROOT/src/css/"
cp "$STAGE/src/theme.ts" "$ROOT/src/theme.ts"
cp "$STAGE/src/shared/plotTheme.ts" "$STAGE/src/shared/plotColors.ts" "$ROOT/src/shared/"
cp "$STAGE/public/neurosift-logo.png" "$ROOT/public/"
rsync -a --delete "$STAGE/src/assets/logo/" "$ROOT/src/assets/logo/"
rsync -a --delete "$STAGE/src/shared/brand/" "$ROOT/src/shared/brand/"

cat >"$ROOT/src/ui/SOURCE.md" <<MD
# Source

Copied by \`scripts/sync-ui.sh\` from [jguerrero-prog/neurosift](https://github.com/jguerrero-prog/neurosift/tree/$NEUROSIFT_SHA/src/ui)
at commit \`$NEUROSIFT_SHA\`, together with \`src/css/tokens.css\`, \`src/css/fonts.css\`, \`src/theme.ts\`,
\`src/shared/plotTheme.ts\`, \`src/shared/plotColors.ts\`, \`public/neurosift-logo.png\`,
\`src/assets/logo\` (the Fold mark and wordmark) and \`src/shared/brand\` (Wordmark).

Do not edit these files here. Change them in Neurosift, then update the commit in the script and run it again.
MD

echo "Synced ${FILES[*]} from neurosift@$NEUROSIFT_SHA"
