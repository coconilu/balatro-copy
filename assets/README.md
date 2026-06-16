# Assets Directory

This folder stores project art, audio, fonts, source files, generated placeholders, and license records.

## Folder Rules

- `audio/`: Sound effects and music that are ready to import into Godot.
- `fonts/`: Font files that are ready to import into Godot.
- `ui/`: Runtime UI images, card backs, icons, textures, and other Godot-facing visual assets.
- `source/`: Original downloaded archives, editable source files, or raw material before cleanup.
- `generated/`: Project-generated or AI-assisted placeholders before they are promoted into runtime folders.
- `licenses/`: License texts, attribution notes, source URLs, and generated-asset provenance.

## Naming Rules

- Use lowercase kebab-case filenames.
- Include the asset role in the name, such as `card-back-prototype.svg`.
- Keep runtime-ready files in `ui/`, `audio/`, or `fonts/`.
- Keep editable source or experiments in `source/` or `generated/`.
- Record every external or generated asset in `docs/asset_credits.md`.

## Current Strategy

The project currently uses original procedural/vector placeholder assets. These are safe to commit and easy to replace later with final art.
