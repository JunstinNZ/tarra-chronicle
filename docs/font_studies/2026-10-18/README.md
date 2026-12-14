# Font study - 2026-10-18

Preview proposal only. No game theme, runtime font, project setting or APK was changed. Fonts are kept under docs (excluded from Godot import by docs/.gdignore), not in runtime assets. Actual downloaded font files were used for the PNGs, not synthesized lettering. render_comparison.py reproduces the sheet and individual panels with Pillow. It also checks required sample Korean/numeric characters through each font's cmap. Visual inspection confirmed the three panels, English/Korean headings, 18px body samples, damage numbers and buttons without clipping.

## Directions

A: Classic fantasy. Korean headings Noto Serif KR weight 600, English headings/numbers Cinzel weight 500/600, body/buttons Pretendard Regular. Recommended starting point for this game's painted fantasy art; body remains sans-serif for mobile readability.

B: Clean combat UI. Korean headings/body Pretendard, English headings/numbers Rajdhani Medium. Compact and readable; less classical in mood.

C: Soft narrative. Korean headings Gowun Batang, English headings/numbers Lora weight 500/600, body/buttons SUIT Medium. More gentle/story-focused.

The colors/layout are held constant to compare typography. This is a design specimen, not a captured or fully integrated Godot screen. Pixels may differ from final Godot/Android rasterization. Cinzel/Rajdhani/Lora are Latin fonts, not Korean fonts; the demonstrated pairings explicitly use a Korean family for Hangul. Current project themes still use their existing SystemFont/Noto Sans KR configuration.

## Official sources and licensing

All seven families were downloaded with their SIL Open Font License 1.1 texts. The licenses allow commercial use and bundling/embedding in software subject to their conditions. Preserve copyright and full license with distributed font copies; do not sell the fonts by themselves. Reserved font names matter when modifying fonts. Original binaries are preserved unchanged. This does not license unrelated art/assets.

- Pretendard: https://github.com/orioncactus/pretendard ; license https://raw.githubusercontent.com/orioncactus/pretendard/main/LICENSE
- SUIT: https://github.com/sun-typeface/SUIT ; license https://raw.githubusercontent.com/sun-typeface/SUIT/main/LICENSE
- Noto Serif KR: https://github.com/google/fonts/tree/main/ofl/notoserifkr
- Cinzel: https://github.com/google/fonts/tree/main/ofl/cinzel
- Rajdhani: https://github.com/google/fonts/tree/main/ofl/rajdhani
- Gowun Batang: https://github.com/google/fonts/tree/main/ofl/gowunbatang
- Lora: https://github.com/google/fonts/tree/main/ofl/lora

Each Google Fonts family's OFL.txt is downloaded into licenses/. manifest.json records exact binary URLs, sizes and SHA-256 hashes; licenses/ contains original license copies. Check glyph-check.json for the specimen character check. No OS-wide font installation was performed.
