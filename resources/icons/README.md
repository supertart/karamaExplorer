# karamaExplorer icon

The K monogram and blue resource graph follow the logo concept selected by the project owner. The master is `../logo.svg`; the small SVG variants use the same geometry at their intended dimensions. All artwork is local and self-contained.

Regenerate the Windows ICO and tray PNG with `node scripts/icons.mjs`. Microsoft Edge is used only as a local build-time SVG rasterizer. It is not required by the finished application.

The ICO contains 16, 20, 24, 30, 32, 36, 40, 42, 48, 64 and 256 pixel frames. Transparent corners preserve the rounded app tile on light and dark Windows surfaces.
