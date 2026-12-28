-- comment syntax for arguments, attributes and globals:
--   name [type]: interpretation [optional] (default)
-- types: number, string, boolean, table, and these tables:
--   she: shelob herself, see newshe
--   prey: see newprey
--   node, strand, wave, pulse: parts of the web, see web.lua
--   pillar: {x,y,r}, a round stone column that blocks walking and light
-- distances are in pixels, times in frames (60 per second), angles in turns.

-- cavern ----------------------
cw,ch=128,116 -- size. the strip below it shows hunger and silk
-- where prey come in and go out: right, top, left, bottom, the way angles turn
gates={{127,58},{64,0},{0,58},{64,115}}

-- shelob ----------------------
hidespd=.75   -- walking speed
silkspd=1.35  -- times this on her own silk
striken=8     -- frames a strike lasts
bitr=8        -- prey this close to a strike is caught
restn=12      -- frames of standing still before she can feel the web
notice=.07    -- how much of her is noticed per frame in light, 1=seen
starve=.045   -- hunger lost per frame, of 100

-- web -------------------------
wavespd=1.7   -- speed of a vibration along silk
fade=.993     -- strength it keeps per frame (0-1)
pass=.8       -- strength it keeps at a knot (0-1)
wearn=300     -- frames of struggling that break a strand

-- prey, by kind:
--   r [number]: radius of its light, 0=none
--   spd [number]: walking speed
--   food [number]: hunger it stills
--   w [number]: half the width of its light, as an angle [optional] (nil=all round)
kinds={
 {r=25,spd=.3,food=26}, -- pilgrim
 {r=22,spd=.36,food=32}, -- blade
 {r=0,spd=.3,food=38}, -- unseen
 {r=30,spd=.26,food=45}, -- lightbearer
 {r=40,spd=.31,food=34,w=.1}, -- mournful
 {r=36,spd=.34,food=36,w=.07}, -- vigil
 {r=26,spd=.3,food=40}} -- wielder
glassr=24     -- a star glass burns her mouth while its light is larger than this
mourners=3    -- how many mournful come at once, up to 4
mournn=200    -- frames they stay at a grave
bown=60       -- frames of that with their heads bowed, before they look around
scan=.375     -- how far the vigil look to each side, as an angle
scanspd=.005  -- how fast they turn their heads, per frame
spyr=40       -- how far the unseen see her
spyd=30       -- how far from her they stay once they have seen her
hearr=100     -- how far the wielders hear a loud noise
throwr=50     -- how far they can throw. for noises beyond, the phial falls short
missr=11      -- how far off a phial can land at full range. less when closer
flyn=30       -- frames a phial flies
fusen=100     -- frames it lies there before it bursts
blastr=60     -- how far the burst reaches
wards=split"1,4" -- kinds of prey that a wielder and a blade guard
blast=60      -- hunger lost to it, of 100
burnr=18      -- silk this close to it burns

-- rites, the levels:
--   1 [string]: name
--   2 [string]: kinds of prey that come, picked at random. a mournful one is
--     replaced by a pilgrim while there is nobody to mourn. a wielder comes as a
--     guard of other prey, together with a blade. 8
--     is an unseen and a blade
--   3 [number]: how many to eat
--   4 [number]: most prey at once
--   5 [string]: words before it starts
rites={
 {"the pilgrims","1",5,2,"their light makes them run.\nwait at its edge, then strike.\n\nlay silk across their way,\nrest a leg on it, and listen."},
 {"the unseen","3,3,1",5,2,"something small has come\nwearing nothing but absence.\n\nmy eyes are no use.\nthe web will show me where."},
 {"the blades","2,2,1",6,2,"these ones cut my lines,\nand hunt what they can see.\n\nstrike first."},
 {"the watcher","8,8,1",6,3,"one i cannot see tells\nthe blades where i am.\n\na pale eye means it has me.\nhide behind stone, or eat it."},
 {"the mournful","5,5,1",6,2,"they come from every side\nto the last place i fed.\n\ntheir hoods hide everything\nbut what they face.\n\ni will come from behind."},
 {"the light","4,1,3",7,2,"an old star in a glass.\nit swells and it fades.\n\nbright, it burns my mouth.\nstrike when the glass is dim."},
 {"the vigil","6,6,1",6,2,"two walk as one, each watching\nwhere the other does not.\n\nneither of them\never looks behind."},
 {"the phials","7,7,1",6,3,"two guard another. one hunts,\none throws a star at any noise.\n\nwhen it lands, i run,\nor put stone between us."},
 {"the procession","1,2,4,5,6,7,7,8,8",8,3,"they come together now.\n\none scream will scatter them."},
 {"the offering","2,4,5,6,7,7,8,8",10,3,"no more hiding what i am.\n\nfeed, until the dark\nhas only my name."}}
numerals=split"i,ii,iii,iv,v,vi,vii,viii,ix,x"

-- gifts, one to choose after each rite:
--   1 [string]: name, also its key in have
--   2 [string]: what it does
--   3 [number]: its mark, 1-6
gifts={
 {"reach","strike\nfurther",1},
 {"haste","walk\nfaster",2},
 {"silk","longer\nlines",3},
 {"tremor","feel as\nyou walk",4},
 {"shroud","harder\nto see",5},
 {"patience","hunger\nslower",6}}

gx,go="\151","\142" -- x and o button glyphs
