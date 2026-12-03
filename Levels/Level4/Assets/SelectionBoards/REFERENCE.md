# Supplied selection boards

The five PNG boards are unchanged copies of the user attachments (Faucets 6bfa4bcc, Sinks 2942a784, Hoods c9c9f193, Handles 355eaebd, DoorColors 8701d10d). EquipmentSelectionArt.gd defines product-only and material-only atlas regions. Captions and blue frames are excluded because the live menu provides its own names/codes. Supplied codes identify game options; no manufacturer certification is implied.

Counts: six SK sinks, eight MF/WP/SF faucets, six RH hoods, eight H handles and sixteen door finishes. The existing eight stove choices, six counter finishes and six floor finishes remain. The user-supplied Stage4Request.png stays unchanged.

Door faces, sides, partitions and rear share the selected source material texture. A local triplanar shader avoids dependence on bevelled-box UVs. Glossy White has a smoother finish. Metal handles use bevelled rectangular ribbon sweeps, curved round tubes with round mounting feet, solid flat grips and knob/bar combinations. Top fronts use knobs for H-007/H-008; middle drawers use bars.

Save schema 5 maps former item IDs to the nearest new option. Removed gold/line handle choices map to the nearest available construction. All other saved categories remain. Product models are game approximations of the visible profiles, not manufacturer CAD.

Latest handle replacement: HandlesLatest.png is the unchanged a4e98927 user board. RH-0001, LH-0001/0002, BH-0001, TH-0001/0002/0003 and FH-0001 replace the previous H series. Source product regions exclude captions. 3D line pulls use long L-section profiles; curved bar, bevelled U-bar, knob combinations including gold, and solid flat grip use separate constructions. Save schema 6 maps previous H codes to the nearest new construction. Active request artwork remains unchanged. Mesh, photo-region, live UI, isolated save tests and eight handle renders passed.

Floor/counter replacement: FloorsLatest.png (f6d2f731) supplies five DW/MW/LW/WW/GS finishes; CountersLatest.png (890abe11) supplies seven DG/MG/WH/MY/MB/GW/SS finishes. Material-only source regions drive both menu swatches and 3D textures. Floor texture uses staggered wood planks for the first four and stone tiles for GS. Counter surface, edge bands and reveal fillers share the selected material, with metallic response for SS. Save schema 7 maps previous generic colors to nearest supplied finishes, scoped by category so shared code prefixes do not collide. All finish variants, first/last live options and isolated save checks passed; active user request artwork is retained.

User clarification: the illustrated round knobs on TH cards are explanatory and must not be installed. All TH variants now use bar pulls on every applicable front, with no HandleKnob mesh. RH-004 now has one 32 mm slim canopy and a 75 mm-deep rear cover directly joined to its top and the backing wall; the raised second platform/control box was removed. Mesh/live-selection checks and sixteen rendered kitchens passed.
