# Terrain sample v1

Generated with the built-in image generation tool on 2026-10-18. Preview style: one sheet of five painterly top-down fantasy terrain patches (rock, water, forest, swamp, lava), natural alpine palette, compact readable silhouettes, no characters/UI. English captions exist outside each atlas region. The original generated sheet is preserved verbatim at assets/art/terrain/terrain_samples_v1.png; Godot AtlasTexture resources select each image without cropping/repainting the source.

Prompt: Create one polished concept sample board for Tarra Chronicle; five separate terrain squares in a three-plus-two layout on charcoal: mossy angular gray rocks, bright shallow blue water, green overhead forest, olive muddy reed swamp, glowing lava in black volcanic crust. Hand-painted Japanese fantasy RPG scenery; steep overhead camera; clear at small tile size; no thick frames, floating diorama bases, characters or HUD. Small English labels beneath the squares.

Stage 1 previews all five types at row 3 (zero-based); rock at column 0, then water/forest/swamp/lava at columns 2/3/4/5. Only rock blocks movement and pincer/link paths. Other terrain has no elemental or damage effect in this visual trial. Placement/type/texture/blocking are Inspector-editable in data/terrain/stage_001/*.tres, referenced by StageDefinition.terrain. The same configuration persists through all five Stage 1 waves; other stages are empty.

## Latest placement revision

Stage 1 now references only rock; four additional random rocks are generated at restart (five total). Other sample assets remain unreferenced. Random layout and raised rendering are documented in the newest PROJECT_HANDOFF section. Original sheet/atlas provenance above remains valid.
