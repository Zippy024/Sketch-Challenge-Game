# Stage 10 — Kitchen Configuration & Equipment

Moved from Stage 6 on 2026-12-16. Stage 6 is a future slot again.
The entry point is Level10.tscn; shared model/rules/assets remain in ../Level6
so existing dependencies stay intact. Displayed stage number, menu, progress,
completion and pause/restart routes use 10. Old Stage 6 attempts and ratings
migrate once; fresh restarts never revive the legacy attempt.
Hood design remains under visual review; installation tests do not establish
an exact visual match to Panasonic.

Reference tabs now swap only the document texture; configuration and equipment
scroll positions and the active model remain intact. Fresh entry and both retry
paths fill valid configuration and equipment defaults, so Next -> 3D needs no
manual initial selections. Dependent choices receive compatible defaults when
layout/package/heating changes. These starting choices are not the correct brief.
The Stage 10 brief is independent of Stage 4 in all eight categories:
sk006, mf004, rh006, es0002, mb0001, th0002, mw0001, go0001.
EN/JP request checkboxes and the mission evaluator use that same ITEMS list.
Level10DefaultsAndRequest covers both scroll areas, immediate 3D, all eight
changed IDs, valid target answer and retry defaults.

Checked request validation runs before generating both sheets; all eight IDs must
be offered by the requested layout/heating family, including hood mounting.
JP uses RequestJP and Japanese material names; EN/MM use RequestEN and English
material names. Hood/heater labels show code only. Standard60/75 cm cooktops and
grill/control assemblies reuse Stage4 meshes; W600 scales only horizontal product
geometry, with a fixed25 mm fascia allowance. Counter mounting accounts for the
Stage4 model's height convention so the plate sits2 mm above the Level10 counter.
Level10HeaterAndRequest checks shared W750 component geometry, physical seating,
request compatibility and all three UI language routes.
