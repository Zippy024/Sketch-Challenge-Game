# Level 6 — source-driven kitchen configuration

Source verification: see PanasonicObservations.md. The observed scope is Panasonic
S-CLASS, 2025-02 sales period, checked in the live planner on 2026-12-15. The official
entry initializes a session; opening the specbase deep link alone can return 404.

## Active training request

L kitchen, main 2400 / overall return 1800; depth 650; counter 850; room ceiling 2400;
wall cabinets 700; IH 750; pull-out dishwasher 450; High Stocker. The earlier L +
front-open-low request was invalid in the verified source and is corrected. Requested
finish/product choices retain the user's approved eight-category game catalog.
Mission.defaults and Mission.ITEMS are the grading target; DISHWASHER_REQUEST records
actual appliance facts rather than telling the player a floor-unit answer.

## Configuration structure

Layout -> layout details -> context-dependent plan -> depth -> floor unit -> automatic
unit specification -> sink hand -> A/B -> wall cabinet height -> counter height ->
dishwasher -> heating -> equipment width. Room Height is supplied separately by the training drawing, not a mistranslation of the source's Wall Height.

ConfiguratorRules owns allowed dimensional IDs and dependent options. SourceOptions
owns picture choices and plan branches. I-type Essential/Simple/Basic are equipment
packages; face/island Table/Semi-storage/All Storage are rear-storage plans. Type II keeps the cooker on the rear wall across sink layouts.

L offers High Stocker only. I Essential and Simple also allow High Stocker only;
Basic exposes both verified floor systems. Low type automatically selects Low Type Stocker, requires Dishwasher Install,
and removes 800 counter height; high uses Door Pattern Stocker. Float uses 933 depth,
High Stocker and no dishwasher in this training configuration. Invalid stale dependent
answers are cleared; forced N/A/single dimensions are filled. Next requires compatible
choices. Unit specification is shown as a read-only source picture and is not a separate player question.

## Shared physical model and drawing

LayoutGeometry owns the selected installation, room envelope and fixture placement.
The 6000 x 4000 floor envelope stays fixed. Wall cabinet height 500/600/700 is independent
of room height and hood height. Cabinet/hood top lines align, while their independently
selected heights can produce different bottom lines. L sink-left/sink-right choices
mirror the return, corner and fixtures rather than putting a basin in the corner.

The 2400 main run retains training modules 975/450/975. A 650 blind corner leaves 325
usable drawer frontage. Both 3D and 2D reserve that corner and show the M dishwasher.
Shorter sink runs reserve at least 770 for the sink bay. Impossible cooker/corner bay
fits cannot proceed. Stocker heights 100/160 are illustrative game parameters; they
are not claimed from manufacturer dimensional drawings. Both systems have a real
bottom storage drawer under the dishwasher. No invented fixed service-plinth substitute.

Hood installation mode stays authoritative. Existing catalog: rh001/2/4/5/6 rear wall;
rh003 ceiling. Stage 10 adds 14 illustrative models (rh007–rh020). Their codes and dimensions
are game conventions, not manufacturer specifications. HoodProducts.gd lists the
eligible IDs for each layout. Stage 10 uses the original Panasonic S-CLASS
catalog JPEGs from the June 2026 i-HOW'S kitchen selector (https://sumai.panasonic.jp/ihows/).
Files in Assets/HoodPhotos retain their source names from
https://www14.arrow.mew.co.jp/wlp/kt/master/QS_2606/easy/images/ .
The flat direct and top outlet versions share HOOD_HD_35.jpeg.
The picker hides incompatible IDs and selection rejects them. Source menu structure does not imply that the full
Panasonic product catalog or proprietary CAD engine has been copied.

## References and learning

Floor Plan / 2D Drawing / Customer Request tabs are available before and after Next.
SourceFloorPlan.png preserves the user's original house plan. KitchenDrawing is a
landscape dimensioned sheet with top view, elevations and compact right table. The
request uses larger left artwork/right checked lists, English for EN/MM and Japanese
for JP. No explicit Floor Unit or Stocker directive is included: the dishwasher
illustration shows its opening movement, from which the player must infer the system.

DishwasherRules records front-open -> low, pull-out -> high, independently of width.
ConfiguratorRules also enforces layout restrictions. Feedback identifies mismatched
settings/installation without naming the correct floor-unit answer. The current L
request consequently uses a compatible pull-out appliance; a front-open exercise
belongs to a layout that actually permits it.

RenderTrainingDocuments.tscn regenerates the four reference images plus isolated
appliance illustration. RenderReferences delegates to it. The renderer does not save
player progress. Assets/SourceOptions contains 55 original option images downloaded
from public URLs actually observed in the planner DOM. manifest.json records the source
filename for each local picture. Separate artwork is used for I packages, face-to-face
storage, island storage, II facing/island storage and II hood plans. Video-derived
artwork is retained only as a fallback.

Retry resets answers but preserves mistake count; main restart clears the attempt.
Session revision 4 discards incompatible answers from the older temporary specification.

Validation: Level6SourceFlow, Level6Configurator, Level6Mission, Level6Geometry, Level6Installation,
Level6MountAlignment, Level6HoodMounts and Level6Sink. Native captures are in DesignPreviews/LV6.

## Additional observed package dependencies

I Essential: High only, A2400/2550, Triple/Multi-wide heating only.
I Simple: High only, A2100/2250/2400/2550/2600/2700, W600/W750.
I Basic: both floor units and all three heating kinds. The former generic "90 cm"
selector is replaced by the actual wide-appliance category; it is not merely a scale
choice. Wide appliances have three inline zones and no regular grill fascia in 2D/3D.
I Change Size exposes a 10 mm step input: Essential2400..2690, Simple2100..2840,
Basic1650..2840, per the visible source controls. Its value drives real model geometry.
II low type restricts B to1800. Layout changes clear the previous detail and plan;
invalid dependent selections are cleared rather than silently displayed as selected.
The configuration page uses a continuous scroll with fixed-width original-picture
cards and a Next footer. The previous separate summary column is removed.

All configuration sections are visible on first open. Equipment Width always shows 60/75/90 cm with their source appliance-family labels; incompatible widths stay visible and disabled with an explanation. No extra 90 cm appliance SKU is invented.

## Product presentation audit

ProductProfiles shares selected basin outlines/tap positions, cooker burner positions,
and hood front/side profile data between the installed model and technical drawings.
The drawing now distinguishes all six basins, regular triangular gas burners and wide
inline burners, black/boot hood profiles, and the 420 mm cover on RH006. Side elevations
include the selected hood rather than only an undifferentiated cabinet rectangle.
Regular gas and triple-wide gas product cards are filtered to their matching width.
Boot hood uses the E73AH manual section: 400 mm body including 80 mm intake lip,
605 mm depth, 345 mm rear depth, and a separate 200 mm upper fascia, aligned at
its upper installation line; it is no longer stretched into a 750 mm chimney enclosure.
Lower drawer handles are clamped to their own usable frontage, including narrow L
corner drawers. Upper cabinets remain handleless; stockers keep recessed grips.

Validation includes Level6ProductPresentation and Level6HandlesDrawers: 160 installed
handle mounts across eight styles and mirrored/narrow L corners are checked against
actual drawer-face mesh bounds. Native comparison sheets are audit-hoods.png,
audit-sinks.png, audit-cooktops.png and audit-handles.png under DesignPreviews/LV6.


December 16 source review: L sink-hand cards now use SINK_POSITION_L_L / R_L
with their A/B orientation rather than the I-type diagrams. L custom A accepts
1800–2690 mm in 10 mm increments. Feedback reuses the Level 4 selected-room picture
and wrong-item cards; configuration errors are appended without revealing answers.
Smart Hood II uses a 274 mm fan body / 343 mm depth / 570 mm rear housing width,
with a separate thin upper fascia, rather than a full-depth stretched block.
Sources: Panasonic Smart Hood installation manual and E73AH1/2/3F2 manual,
public mirrors at https://nix-3c.co.jp/ (PDFs are research-only in .godot).
These are dimension-based game meshes, not manufacturer CAD. Existing AUJ game
catalogue names and the training module allocation are retained; a pixel-identical
JUA configurator rendering and catalogue equivalence have not been established.

Video review 2026-12-16 (0340 clip): the Smart Hood's 570 mm rear fan box
was incorrectly exposed below a short upper plate. The continuous 860 mm front
fascia now reaches the canopy and has closed side/top panels; the fan box remains
internal. Boot hood upper housing now has its full 345 mm depth and closed sides,
not an isolated 18 mm plate. 2D elevations show the same outside envelope.
Product presentation checks explicitly guard against floating fascias, exposed
narrow pedestals and open boot upper housings. Native audit: audit-hoods.png.

L-Type orbit audit: Level6LHoodViews exercises all six catalogue selections in both
sink hands, with front/side/rear renders. Five rear-wall products touch the actual
cooker-run wall and do not intersect wall cabinets; hood/cabinet front and top
installation planes align. The ceiling product stays blocked for rear-wall L.
This found a 2.5 mm Boot canopy rear penetration after its depth changed to605 mm;
the canopy centre now follows half its actual depth. Previews: l-hood-views-left.png
and l-hood-views-right.png (native game model; wireframe room walls).

Photo silhouette review: flat-front families 01/02/04 now separate the upper
sheet screen (28 mm folded edge) from the deep lower fan case. Generic full-depth
upper boxes were removed. Centre and slim canopy thicknesses are45/30 mm.
Flat/slim hood undersides use a smooth rectifier plate; centre keeps recessed
filters; boot uses a dark recessed inlet. Front black trims and control heights
follow the selected canopy thickness. Hood-photo-01..06.png and
hood-photo-comparison.png compare supplied public catalogue artwork against native
installed meshes from a similar low viewing angle. Boot reference artwork is
silver despite the catalogue option being named BLACK; this discrepancy is
explicitly captioned, not silently presented as an exact colour match.
