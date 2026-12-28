-- comment syntax for arguments, attributes and globals:
--   name [type]: interpretation [optional] (default)
-- types: number, string, boolean, table, and these tables:
--   she: shelob herself, see newshe
--   prey: see newprey
--   node, strand, wave, pulse: parts of the web, see web.lua
--   pillar: {x,y,r}, a round stone column that blocks walking and light
-- distances are in pixels, times in frames (60 per second), angles in turns.

-- turn text into a table: a row for each line, with | between its values
--
-- a long text is a single token, however much is in it.
--
-- args:
--   s [string]: the text
-- returns: [table]: list of rows, each a list of strings and numbers
-- callers: config.lua, once at startup
-- globals: none
function rows(s)
 local t={}
 for r in all(split(s,"\n")) do add(t,split(r,"|")) end
 return t
end

-- cavern ----------------------
cw,ch=128,116 -- size. the strip below it shows hunger and silk
-- where prey come in and go out: right, top, left, bottom, the way angles turn
gates=rows[[127|58
64|0
0|58
64|115]]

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

-- prey, one row for each kind: 1 pilgrim, 2 blade, 3 unseen, 4 lightbearer,
-- 5 mournful, 6 vigil, 7 wielder, 8 carrier of a note
--   1 [number]: radius of its light, 0=none
--   2 [number]: walking speed
--   3 [number]: hunger it stills
--   4 [number]: half the width of its light, as an angle [optional] (nil=all round)
kinds=rows[[25|.3|26
22|.36|32
0|.3|38
30|.26|45
40|.31|34|.1
36|.34|36|.07
26|.3|40
42|.48|60]]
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

-- rites, the levels, one row each:
--   1 [string]: name
--   2 [string]: kinds of prey that come, picked at random. a mournful one is
--     replaced by a pilgrim while there is nobody to mourn. a wielder comes as a
--     guard of other prey, together with a blade. 9
--     is an unseen and a blade
--   3 [number]: how many to eat
--   4 [number]: most prey at once
--   5 [string]: words before it starts, with ; between lines
rites=rows[[the pilgrims|1,1|5|2|their light makes them run.;wait at its edge, then strike.;;lay silk across their way,;rest a leg on it, and listen.
the unseen|3,3,1|5|2|something small has come;wearing nothing but absence.;;my eyes are no use.;the web will show me where.
the blades|2,2,1|6|2|these ones cut my lines,;and hunt what they can see.;;strike first.
the watcher|9,9,1|6|3|one i cannot see tells;the blades where i am.;;a pale eye means it has me.;hide behind stone, or eat it.
the mournful|5,5,1|6|2|they come from every side;to the last place i fed.;;their hoods hide everything;but what they face.;;i will come from behind.
the light|4,1,3|7|2|an old star in a glass.;it swells and it fades.;;bright, it burns my mouth.;strike when the glass is dim.
the vigil|6,6,1|6|2|two walk as one, each watching;where the other does not.;;neither of them;ever looks behind.
the phials|7,7,1|6|3|two guard another. one hunts,;one throws a star at any noise.;;when it lands, i run,;or put stone between us.
the encroaching|1,2,4,5,6,7,7,9,9|8|3|they come together now.;;one scream will scatter them.
the envelopment|2,4,5,6,7,7,9,9|10|3|no more hiding what i am.;;feed, until the dark;has only my name.]]
numerals=split"i,ii,iii,iv,v,vi,vii,viii,ix,x,xi,xii"

-- ways to play, chosen on the title once the last rite has been finished:
-- 1 all rites, 2 the last two again, 3 read the notes
modes=split"a new hunger,the last rites,grave goods"

-- notes, one row each, found in this order. their carriers only come when the last
-- rites are played again:
--   1 [string]: what the carrier wrote, with ; between lines. 6 lines of 29 letters
--   2 [string]: what she thinks of it
-- the third, sixth and ninth each make the last rites harder: wider lights, eyes that
-- notice her sooner, and meals that still less. the twelfth ends that, unexplained
story=rows[[he was lost in the utter dark;where bravery fears to tread.;;he must be saved.|my dark.
something dwells in the dark.;it is hungry.;it sees the light;and hunts it.;;he must be saved.|they have forgotten my name.
we know where he is not.;he may have fallen;or been taken by the dark.;;he must be saved.|all dark is mine.
hope is fading;with the dwindling light.;as above, so below.;;he must be recovered.|still it burns.
he carries our fate.;we must bear it onwards.;;he must be recovered.|fate is mine to weave.
beware of the shadow;and the silken thread;twice wolf in alacrity;twice viper in toxicity.;;he must be recovered.|they know my face.
you must claim it;for the good of mankind.;the world wanes;;bring back the light.|preserve the dark.
it will be yours;face down your fear;she is finite;;bring back the light.|i will die with the world.
all is lost;but we may have retribution.;;bring back the light.|their flesh is thin.
suffering, we endure;our love outlasts the cold;we seek the light;that they do not;;bury it.|their love is thin gruel.
fear not the creature;your tribute gives us hope;a new day will come.;;bury the old.|their hope is bitter.
the tale is obscured;a hidden place in the dark;let her suffer alone;;it is forgotten.|it has been found.]]

-- gifts, one to choose after each rite, one row each:
--   1 [string]: name
--   2 [string]: what it does, with ; between lines
--   3 [number]: its mark, 1-6
--   4 [string]: its key in have, which stays the same if the name changes
-- the save keeps their numbers in this order, so new ones go at the end
gifts=rows[[reach|strike;further|1|reach
haste|walk;faster|2|haste
silk|longer;lines|3|silk
tremor|feel as;you walk|4|tremor
shroud|harder;to see|5|shroud
patience|hunger;slower|6|patience]]

gx,go="\151","\142" -- x and o button glyphs
