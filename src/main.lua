-- main ------------------------

-- set up the game
-- args: none
-- returns: nothing
-- callers: pico-8, once at startup
-- globals:
--   notes [number]: how many notes she has found, saved; changed here
--   mode [number]: way to play, 1=all rites, 2=the last two; changed here
--   best [number]: highest rite finished, saved; changed here
--   runs [number]: how often the last rite was finished, saved; changed here
function _init()
 cartdata("robyoung88_shadow_regnant_1")
 best,notes,runs,mode=dget(0),dget(16),dget(17),1
 poke(0x5f5c,255) -- no key repeat
 -- bone, blood and gold on black. from pico-8's second palette:
 --   1=night blue 2=dark plum 3=black brown 4=rust 5=ash 6=old bone 8=blood
 --   10=gold 13=dusk 14=bright red
 pal({[0]=0,129,130,128,132,133,134,7,136,4,9,11,12,141,8,15},1)
 menuitem(1,"leave the dark",function() go_to("title") end)
 go_to("title")
end

-- run the logic of the current screen
-- args: none
-- returns: nothing
-- callers: pico-8, 60 times a second
-- globals:
--   tune [number]: music pattern that was started last
--   state [string]: current screen
--   st [number]: frames spent on this screen; changed here
--   upd [table]: update function for each screen
--   cue [boolean]: the next music has yet to start; changed here
function _update60()
 st+=1
 -- the last music has faded out by now
 if (cue and st>30) music(tune,500,3) cue=false
 upd[state]()
end

-- draw the current screen
-- args: none
-- returns: nothing
-- callers: pico-8, once per frame
-- globals:
--   state [string]: current screen
--   drw [table]: draw function for each screen
function _draw()
 cls()
 drw[state]()
end
