#!/usr/bin/env python3
"""Writes assets/progress.svg, the progress bar shown in the README: usage make_progress.py <checks done> <checks total> [out.svg].
The checks are the list in the README's Progress section (campaign chapters, arenas and systems); update the numbers there too."""
import sys

done, total = int(sys.argv[1]), int(sys.argv[2])
out = sys.argv[3] if len(sys.argv) > 3 else "assets/progress.svg"
pct = round(100 * done / total)
W, H, X0, X1, Y, BH = 760, 96, 30, 650, 50, 22
fill = max(BH, (X1 - X0) * done / total)
svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" aria-label="Verified so far: {pct}% ({done} of {total} checks)">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#10224f"/><stop offset="1" stop-color="#050a1c"/></linearGradient>
    <linearGradient id="fill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e8c06e"/><stop offset="1" stop-color="#96682a"/></linearGradient>
    <linearGradient id="glint" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#84b0f6" stop-opacity="0"/><stop offset=".5" stop-color="#84b0f6" stop-opacity=".9"/><stop offset="1" stop-color="#84b0f6" stop-opacity="0"/></linearGradient>
  </defs>
  <rect x=".5" y=".5" width="{W - 1}" height="{H - 1}" rx="8" fill="url(#bg)" stroke="#84b0f6" stroke-opacity=".35"/>
  <rect x="30" y="1" width="{W - 60}" height="2" fill="url(#glint)"/>
  <text x="{X0}" y="34" font-family="Optima, 'Palatino Linotype', Palatino, Georgia, serif" font-size="14" font-weight="700" letter-spacing="2.4" fill="#d6c496">VERIFIED SO FAR</text>
  <text x="{X1 + 22}" y="{Y + 19}" font-family="Optima, 'Palatino Linotype', Palatino, Georgia, serif" font-size="26" font-weight="700" fill="#f8f4e8">{pct}%</text>
  <text x="{W - 30}" y="34" text-anchor="end" font-family="-apple-system, 'Segoe UI', Helvetica, Arial, sans-serif" font-size="12" fill="#8ea0c6">{done} of {total} checks passed</text>
  <rect x="{X0}" y="{Y}" width="{X1 - X0}" height="{BH}" rx="{BH / 2}" fill="#02040e" stroke="#84b0f6" stroke-opacity=".45"/>
  <rect x="{X0 + 2}" y="{Y + 2}" width="{fill - 4:.1f}" height="{BH - 4}" rx="{(BH - 4) / 2}" fill="url(#fill)"/>
  <rect x="{X0 + 6}" y="{Y + 4}" width="{max(0, fill - 12):.1f}" height="2" rx="1" fill="#fff4cf" fill-opacity=".45"/>
</svg>
'''
open(out, "w").write(svg)
print(f"{out}: {done}/{total} = {pct}%")
