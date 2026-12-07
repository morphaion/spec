#!/bin/sh
# The iPod history as the commands that would have recorded it, in order.
#
#   morph plan / morph apply   exist today (language section 6). apply opens
#                              the change request; approval records it.
#   --valid-from <time>        PROPOSED (GAP-I2): the valid time of a
#                              definition change. Today a change takes
#                              effect when it is applied.
#   morph record <Event> ...   PROPOSED (GAP-I2): records one event through
#                              the actor port, checked against the declared
#                              event types. Today events enter only through
#                              an adapter (UI, MCP, an import).
#
# Not runnable yet: core has no parser. Dates are the month of
# announcement; (s) marks facts read only from a summary.
set -e
cd "$(dirname "$0")"

step() { morph plan "$1" && morph apply "$1" --valid-from "$2"; }

morph apply ../lineage.morph --valid-from 2001-10

# 1. 2001-10, the first iPod
step 01-2001-10-first.morph 2001-10
morph record LineCreated line=classic name="iPod" --valid 2001-10
morph record ProductAnnounced product=classic line=classic generation=1G \
  input=scroll_wheel screen=mono storage_gb=5 port=firewire --valid 2001-10
morph record Transitioned target=classic from=announced to=on_sale --valid 2001-10

# 2. 2002-07, touch wheel
step 02-2002-07-touch-wheel.morph 2002-07
morph record ProductAnnounced product=classic generation=2G \
  input=touch_wheel storage_gb=10,20 --valid 2002-07

# 3. 2003-04, dock connector
step 03-2003-04-dock.morph 2003-04
morph record ProductAnnounced product=classic generation=3G \
  input=touch_wheel port=dock_30pin storage_gb=10..40 --valid 2003-04

# 4. 2004-02, the mini and the click wheel (s)
step 04-2004-02-mini.morph 2004-02
morph record KnowledgeProposed knowledge=ClickWheel type=Feature \
  text="Wheel with the buttons under the touch surface" --valid 2004-02
morph record LineCreated line=mini name="iPod mini" --valid 2004-02
morph record ProductAnnounced product=mini line=mini generation=1G \
  input=click_wheel --valid 2004-02
morph record RelationCreated type=reuses from=mini to=ClickWheel --valid 2004-02

# 5. 2004-07, the click wheel on the classic
step 05-2004-07-click-wheel.morph 2004-07
morph record ProductAnnounced product=classic generation=4G \
  input=click_wheel screen=mono storage_gb=20,40 --valid 2004-07
morph record RelationCreated type=reuses from=classic to=ClickWheel --valid 2004-07

# 6. 2004-10, the iPod Photo
step 06-2004-10-photo.morph 2004-10
morph record ProductAnnounced product=photo line=classic \
  input=click_wheel screen=color storage_gb=40,60 --valid 2004-10

# 7. 2005-01, the shuffle (s)
step 07-2005-01-shuffle.morph 2005-01
morph record LineCreated line=shuffle name="iPod shuffle" --valid 2005-01
morph record ProductAnnounced product=shuffle line=shuffle generation=1G \
  screen=screenless --valid 2005-01

# 8. 2005-06, the Photo merged into the main line (axiom 16)
step 08-2005-06-photo-merged.morph 2005-06
morph record IdentitiesMerged into=classic from=photo --valid 2005-06

# 9. 2005-09, the nano supersedes the mini (s)
step 09-2005-09-nano.morph 2005-09
morph record LineCreated line=nano name="iPod nano" --valid 2005-09
morph record ProductAnnounced product=nano line=nano generation=1G \
  input=click_wheel screen=color --valid 2005-09
morph record RelationCreated type=supersedes from=nano to=mini --valid 2005-09
morph record Transitioned target=mini to=discontinued --valid 2005-09

# 10. 2005-10, video
step 10-2005-10-video.morph 2005-10
morph record ProductAnnounced product=classic generation=5G \
  screen=color plays_video=true storage_gb=30,60 --valid 2005-10

# 11. 2007-09, "iPod classic" and the touch
step 11-2007-09-classic.morph 2007-09
morph record LineRenamed line=classic name="iPod classic" --valid 2007-09
morph record ProductAnnounced product=classic generation=6G \
  note="aluminium front" --valid 2007-09
morph record BeliefStated holder=@reader statement="6G port" degree=doubtful \
  grounds="the article's infobox and text disagree" --valid 2026-12-07
morph record LineCreated line=touch name="iPod touch" --valid 2007-09
morph record ProductAnnounced product=touch line=touch generation=1G \
  input=touchscreen --valid 2007-09

# 12. 2009-03, the shuffle driven from the cable (s)
step 12-2009-03-remote.morph 2009-03
morph record ProductAnnounced product=shuffle generation=3G \
  input=cable_remote --valid 2009-03

# 13. 2014-09 to 2022-05, the lines end
step 13-2014-09-to-2022-05-end.morph 2014-09
morph record Transitioned target=classic to=discontinued --valid 2014-09
morph record Transitioned target=nano to=discontinued --valid 2017-07
morph record Transitioned target=shuffle to=discontinued --valid 2017-07
morph record Transitioned target=touch to=discontinued --valid 2022-05

# Questions, answered from the recorded history:
morph render --at 2005-03          # classic 4G, Photo, mini 1G, shuffle 1G
morph render --at 2005-03 --as-known-at 2026-12-07
