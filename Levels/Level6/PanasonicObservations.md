# Observed Panasonic source configuration

Source: https://www14.arrow.mew.co.jp/wlp/kt/#/selection/specbase
Entry: https://sumai.panasonic.jp/ihows/ -> System Kitchen -> Planning Start.
Observed 2026-12-15, S-CLASS, sales period 2025-02. Direct deep link initially
returned 404; the official entry initialized a working session. Read only: no
account, plan save, price acceptance, or purchase. This records visible options,
not hidden source code, server APIs or manufacturer calculation logic.

## Verified dependencies

* Layouts: I / L / face-to-face / II / island.
* Details: I six; L three; face-to-face three; II three; island two.
* L offers only High Stocker, depth 650 x 650, no plan tier. A: 1800, 1950,
  2100, 2250, 2400, 2550. B: 1650 or 1800. Both sink hands are offered.
* I package names are Essential / Simple / Basic. These are not rear storage.
* Face-to-face full flat and island full flat use Table / Semi-storage / All Storage.
* II sink-side facing/island use Table / All Storage. II wall-mounted plans are
  Rear-wall Hood / Side Hood / Center Hood. The plan changes the hood mounting.
* Floor + front-opening low type automatically changes unit specification to
  Low Type Stocker. High type uses Door Pattern Stocker. This is automatic.
* Low type forces dishwasher Install and permits counter heights 850 or 900,
  not 800. I low type A choices start at 1950; high starts at 1650.
* Float offers High Stocker only, depth 933, counter 850/900, no dishwasher choice
  and no plan tier. The local training model treats dishwasher as not installed.
* Wall Height is the WALL CABINET height: 500/600/700, not ceiling height 2400.
  Some details offer None. The game retains Room Height as a separate drawing input.
* Face-to-face A: 2423/2573/2723; island A: 2446/2596/2746.
* II facing A high: 1523/1673/1823; low: 1843 only.
* II wall A high: 1200/1350/1500/1650/1800; low: 1820 only.
* II island A high: 1546/1696/1846; low: 1846 only. II B is
  1200/1350/1500/1650/1800.
* I and L depths are 650; II wall depth 650; face/II facing/island use 750/933.
* Current L 2400 x 1800 / High / 850 / wall cabinet 700 / dishwasher Install /
  IH750 was opened in the source product page. Default dishwasher was a W450
  shallow pull-out model (JUARKW405AM); the visible list did not offer a front-open
  appliance. Hence the earlier L + front-open teaching request was contradictory
  and is replaced by a compatible pull-out request.

## Local implementation limits

ConfiguratorRules and SourceOptions implement the observed configuration branches.
The existing approved eight-category game catalog is retained, rather than being
silently replaced with S-CLASS product identifiers. I package tiers do not invent
rear-storage geometry. Rear-storage plans apply only to the corresponding dining
side. Rendering remains native training geometry, not Panasonic fabrication CAD.
Corner sizes, stocker 100/160 dimensions and cabinet modules are training geometry;
only the option restrictions above are claimed from the live configurator.

The attempted page-assets bundle timed out; no new source illustration bundle is
claimed as imported. Existing video-derived option illustrations remain in use.

## Follow-up verification after the user's one-to-one requirement

Observed the actual click transitions again on 2026-12-15:
* Essential -> High Stocker only; A2400/2550; Triple/Multi-wide IH or Triple Wide Gas.
* Simple -> High only; A2100/2250/2400/2550/2600/2700; W600/W750 only.
* Basic -> both floor systems; W600/W750/wide. Wide is an equipment family, not a
  generic "90 cm" scale selector. Essential source illustration has no grill front.
* I custom A has step10. Essential min2400/max2690; Simple2100/2840;
  Basic1650/2840 (also seen after choosing the low system).
* II sink-island low type has A1846 and B1800 only.
* Distinct original plan artwork exists for Face Full Flat, Island Full Flat,
  II sink-facing, II sink-island and II wall-mounted hood plans. Earlier reuse of
  I-tier artwork for these branches was incorrect.

55 visible source image URLs are now preserved through Assets/SourceOptions/manifest.json;
all downloaded images were decoded/verified before import. The earlier browser image
bundle/download method failed; individual public asset downloads succeeded. No hidden
page state, application source files or server configuration APIs were used.
