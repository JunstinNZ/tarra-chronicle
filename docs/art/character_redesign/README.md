# Character redesign — 2026-10-16

The user supplied two Pinterest reference collections after the earlier expansion art failed to show enough change:

- https://kr.pinterest.com/ronbbang/%ED%85%8C%EB%9D%BC%EB%B0%B0%ED%8B%80/
- https://kr.pinterest.com/search/pins/?q=terra%20battle&rs=typed

The board and search results were opened in the browser and visually inspected, including Yulia the Antihero, Lio the Unforgiving and Guardian Amizuki. Two observed search-result thumbnails were supplied as style references to the built-in image_gen tool. Those references guide line quality, color grouping, long stylized anatomy, expressive poses and asymmetric equipment. Generated characters are new designs, not downloaded game artwork.

## Assets and editing

The production illustrations are `assets/art/characters_v2/<unit_key>.png`. All six allies, seven ordinary enemy definitions and five bosses receive a new full-body illustration. Previous files in `assets/art/expansion` remain available for comparison and rollback; backgrounds remain unchanged.

Each existing UnitDefinition under `data/units/allies` or `data/units/enemies` points Full Body to its new PNG. Portrait is still an editable AtlasTexture: expand Portrait in the Godot Inspector and change Region to adjust its face/upper-body crop. The same source illustration supplies board portraits, inspection and full-body skill cut-ins. Existing definition keys, role marks, combat stats, skills, party membership, levels and save data are preserved.

PNGs use actual alpha transparency and lossless texture import with mipmaps. Invisible RGB pixels may appear colored in image viewers that ignore alpha; judge the silhouette on the Godot-rendered previews. No gradient background is drawn behind cut-ins.

The manifest records generation prompts, references, generated source paths, installed paths, portrait regions, hashes and alpha inspection results. Runtime references stay inside the project. Source artwork is original generation; reference thumbnails are not packaged into the game's asset folder.

## Preview and verification

Run `tests/tools/preview_character_redesign.gd` with a graphical Godot renderer for `docs/previews/character-redesign-allies.png`. Add `-- --all` for all 18 characters in `character-redesign-all.png`. These are actual Godot texture renders, including the editable portrait crops. `tests/tools/preview_expansion.gd` also renders the actual battle board and skill cut-in using the updated Resources.

Use `tests/regression/character_art_test.gd` for actual imported texture paths, alpha, crop bounds, mipmaps, deployed portraits and cut-in linkage; run content and relevant presentation regressions after art changes. Visual approval remains subjective: passing asset checks proves integration, not that every design meets the user's taste.
