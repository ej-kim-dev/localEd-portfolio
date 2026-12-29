#!/usr/bin/env bash
# Rebuild the PDFs from their Markdown: case-study.pdf and upstage-evaluation.pdf (or the names given).
# Needs pandoc and Node with Playwright (Chromium).
set -euo pipefail
cd "$(dirname "$0")"
names=("$@"); [ ${#names[@]} -eq 0 ] && names=(case-study upstage-evaluation)
for name in "${names[@]}"; do
  pandoc "$name.md" -s --embed-resources --resource-path=.:.. -c style.css -o "/tmp/$name.html"
  NAME="$name" node -e "
const {chromium} = require('playwright');
(async () => {
  const n = process.env.NAME;
  const b = await chromium.launch(); const p = await b.newPage();
  await p.goto('file:///tmp/' + n + '.html');
  await p.pdf({path: n + '.pdf', format: 'A4', preferCSSPageSize: true, printBackground: true});
  await b.close();
})();"
  echo "wrote $name.pdf"
done
