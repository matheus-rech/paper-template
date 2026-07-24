#!/usr/bin/env bash
# Scaffold a new paper: config + manuscript folder.
#   scripts/new_paper.sh my_paper
set -euo pipefail
cd "$(dirname "$0")/.."

if [ $# -lt 1 ]; then echo "usage: scripts/new_paper.sh <slug>"; exit 1; fi
slug="$1"
cfg="configs/${slug}.yml"
dir="manuscript/${slug}"

if [ -e "$cfg" ]; then echo "error: $cfg already exists"; exit 1; fi

cp configs/_template.yml "$cfg"
mkdir -p "$dir"
cp manuscript/manuscript.qmd "$dir/manuscript.qmd"
cp manuscript/references.bib "$dir/references.bib" 2>/dev/null || touch "$dir/references.bib"
cp preregistration/osf-pre-analysis-plan.md "$dir/pre-analysis-plan.md"

cat <<MSG

Created:
  $cfg                       <- edit sample, outcomes, exposures, module toggles
  $dir/manuscript.qmd
  $dir/pre-analysis-plan.md

Then:
  python3 scripts/validate_configs.py
  make paper CONFIG=$cfg
MSG
