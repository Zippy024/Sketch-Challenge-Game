# Official product photographs

Level 4 uses original image files downloaded from Panasonic's official website.
These are product photographs, not generated illustrations. Original file bytes
are retained. Images containing two products use Godot `AtlasTexture` display
regions; the downloaded originals are not rewritten or retouched.

- `sources.json`: source page, original image URL, SHA-256 and byte count.
- `selection.json`: each card's label, legacy save ID, image and display region.
- `EquipmentPreview.gd` in the Level 4 folder: export-safe texture preloads.

Source pages:

- https://sumai.panasonic.jp/kitchen/choice/colorpattern/?group=3
- https://sumai.panasonic.jp/kitchen/feature/showertap/
- https://sumai.panasonic.jp/kitchen/concept/sensor-faucet/
- https://sumai.panasonic.jp/kitchen/feature/range/
- https://sumai.panasonic.jp/kitchen/wideconro/
- https://sumai.panasonic.jp/kitchen/new/

Images and product names belong to their respective owners. The standard IH and
gas options are listed by Panasonic as Iris Ohyama and Harman products respectively.
Legacy option IDs remain unchanged to preserve existing local selections; display
names now identify the actual photographed products. The earlier SVG artwork is
retained in the sibling `Equipment` folder but is no longer used by the cards.
