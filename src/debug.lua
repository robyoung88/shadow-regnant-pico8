-- debug -----------------------
-- only in the debug cart, see tools/debug.sh

-- a save of its own that is gone when the cart stops, so that the real one is never
-- touched. it starts with the last rite finished and eight gifts, so that the last
-- rites can be played again from the title
save=split"1,2,1,1,1,2"
save[0]=10
function dget(i) return save[i] or 0 end
function dset(i,v) save[i]=v end

-- open the level select. the hunt waits behind it
-- args: none
-- returns: nothing
-- callers: the pause menu
-- globals:
--   state [string]: current screen
--   rite [number]: current level [optional] (nil=1)
--   back [string]: screen to return to; changed here
--   sel [number]: selected rite; changed here
function openselect()
 if (state=="select") return
 back,sel=state,rite or 1
 go_to("select")
end
menuitem(2,"level select",openselect)

-- level select: up and down to choose, x to start, o to go back
--
-- she keeps the gifts she has.
--
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   rites [table]: the levels
--   have [table]: how many she has of each gift, by key; changed here
--   rite [number]: current level; changed here
--   back [string]: screen to return to
--   sel [number]: selected rite; changed here
--   st [number]: frames spent on this screen
function upd.select()
 local o=sel
 if (btnp(2)) sel-=1
 if (btnp(3)) sel+=1
 sel=(sel-1)%#rites+1
 if (o!=sel) sfx(0,3)
 -- the button that closed the pause menu does not count
 if (st<10) return
 if btnp(5) then
  local gifted=have
  newgame()
  have,rite=gifted or have,sel
  sfx(1,3)
 elseif btnp(4) then
  go_to(back)
 end
end

-- draw the level select
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   rites [table]: the levels
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   go [string]: o button glyph
--   sel [number]: selected rite
function drw.select()
 drawash()
 center("\^tchoose a rite",8,7)
 for i,r in ipairs(rites) do
  local on,y=i==sel,18+i*9
  if (on) rectfill(14,y-2,113,y+6,2)
  print(numerals[i],20,y,on and 10 or 8)
  print(r[1],44,y,on and 7 or 5)
 end
 center(gx.." begin   "..go.." back",114,13)
end
