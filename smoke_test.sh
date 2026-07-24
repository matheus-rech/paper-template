#!/usr/bin/env bash
# Smoke-test: render every config in configs/ to HTML, verify success.
set -e
cd "$(dirname "$0")"

for cfg in configs/*.yml; do
  name=$(basename "$cfg" .yml)
  echo "=== Rendering $name ==="
  quarto render paper_template.qmd -P config:"$cfg" --to html --quiet
  mv output/paper_template.html "output/${name}_example.html"
  echo "  -> output/${name}_example.html"
done

echo ""
echo "All configs rendered successfully."
ls -lh output/*.html
