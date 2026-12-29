-- drawing the other screens ---

-- draw a mask: a bone face with eight eyes, split by a red line
-- args:
--   x,y [number]: middle
--   k [number]: how far its eyes are open, 0-1
-- returns: nothing
-- callers: drw.title, drw.dead, drw.reign
-- globals: none
function drawmask(x,y,k)
 -- black behind it, then the picture, then the two large eyes that open
 ovalfill(x-14,y-22,x+14,y+16,0)
 sspr(0,64,71,59,x-35,y-26)
 for i=-6,6,12 do
  ovalfill(x+i-4,y-6-k*3,x+i+4,y-6+k*3,0)
  if (k>.5) circfill(x+i,y-6,1,14)
 end
end

-- draw the title
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   modes [table]: names of the ways to play
--   rites [table]: the levels
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   mode [number]: way to play, 1=all rites, 2=the last two
--   best [number]: highest rite finished, saved
--   st [number]: frames spent on this screen
function drw.title()
 sigil(64,44,44,2,t()/90)
 drawash()
 drawmask(64,44,mid(0,sin(t()/7)*-2+1,1))
 center("\^w\^tdaughter",87,7)
 center("\^w\^tof the unlight",99,7)
 center("the dark must be fed",112,13)
 center(best<#rites and "press "..gx
  or "\139 "..modes[mode].." \145  "..gx,121,st%80<56 and 8 or 2)
 if (best>0) print(numerals[best],3,3,10)
end

-- draw the words before a rite
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   story [table]: all notes
--   rites [table]: the levels
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   go [string]: o button glyph
--   woe [number]: how much harder the notes have made it, 0-3
--   rite [number]: current level
--   st [number]: frames spent on this screen
function drw.rite()
 sigil(64,56,52,3,t()/120)
 drawash()
 center("\^w\^t"..numerals[rite],10,8)
 center(rites[rite][1],25,7)
 line(44,34,84,34,2)
 -- one line after another
 for i,l in ipairs(split(rites[rite][5],";")) do
  if (st>i*14) center(l,36+i*8,st>i*14+10 and 6 or 5)
 end
 if rite==1 then
  center(go.." start and end a line of silk",94,13)
  center(gx.." strike",102,13)
 end
 -- her answers to the notes that made this harder
 for i=1,woe do center(story[i*3][2],82+i*8,13) end
 center(gx,118,st%80<56 and 8 or 2)
end

-- draw a note, and what she thinks of it. one that is not found yet is an empty page
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   story [table]: all notes
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   notes [number]: how many notes she has found, saved
--   mode [number]: way to play, 1=all rites, 2=the last two
--   page [number]: the note on the screen
--   st [number]: frames spent on this screen
function drw.note()
 drawash()
 center("\^t"..(mode<3 and "a discovered note" or numerals[page]),8,10)
 if (page<=notes) rectfill(1,22,126,82,6)
 rect(3,24,124,80,5)
 if (mode==3) center("\139 \145  "..gx,118,7)
 if (page>notes) return
 -- in the middle of the page, however many lines there are
 local w=split(story[page][1],";")
 for i,l in ipairs(w) do center(l,46-#w*4+i*8,0) end
 -- her last answer has to wait, see drw.found
 if (mode==3 or st>60 and page<#story) center(story[page][2],94,8)
 if (st>60 and mode<3) center(gx,118,7)
end

-- draw the choice of gifts as three cards
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   gx [string]: x button glyph
--   choice [table]: the three gifts on offer
--   pick [number]: selected gift, 1-3
function drw.gift()
 drawash()
 center("\^tthe dark provides",10,7)
 for i,g in ipairs(choice) do
  local on=i==pick
  local x,y=i*42-20,on and 32 or 36
  rectfill(x-19,y,x+19,y+66,0)
  rect(x-19,y,x+19,y+66,on and 10 or 2)
  rect(x-17,y+2,x+17,y+64,on and 5 or 3)
  sigil(x,y+20,13,on and 8 or 5,on and t()/20 or i/16)
  -- each gift has its own mark in the circle
  if (not on) pal(7,5)
  spr(16+g[3],x-4,y+16)
  pal(7,7)
  center(g[1],y+38,on and 7 or 5,x)
  local w=split(g[2],";")
  center(w[1],y+48,on and 6 or 5,x)
  center(w[2],y+55,on and 6 or 5,x)
 end
 center("\139 \145  "..gx.." accept",114,8)
end

-- draw her end
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   gx [string]: x button glyph
--   go [string]: o button glyph
--   st [number]: frames spent on this screen
function drw.dead()
 -- first only her bones, in the dark
 if st<45 then
  pal(split"7,7,7,7,7,7,7,7,7,7,7,7,7,7,7")
  drawshe()
  pal(0)
  return
 end
 drawash()
 drawmask(64,44,max(0,1.7-st/60))
 center("the hunger remains",86,8)
 if st>100 then
  center(gx.." rise again",108,7)
  center(go.." let it end",116,5)
 end
end

-- draw the end of the story: her last answer rises out of the dark
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   story [table]: all notes
--   st [number]: frames spent on this screen
function drw.found()
 center(story[#story][2],max(61,129-st/2),7)
end

-- draw her triumph
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   gx [string]: x button glyph
--   noted [boolean]: she has found a note in this game
--   notes [number]: how many notes she has found, saved
--   st [number]: frames spent on this screen
--   runs [number]: how often the last rite was finished, saved
--   took [number]: how long the last game took, in seconds
function drw.reign()
 sigil(64,46,40+sin(t()/6)*3,8,t()/30)
 sigil(64,46,56,2,-t()/50)
 drawash()
 drawmask(64,46,1)
 center("\^tthe dark falls still",84,10)
 center(notes.." of 12 notes"..(noted and ", 1 new" or ""),97,6)
 center("last rites: "..runs.."  time "..took\60 ..":"..sub("0"..took\1%60,-2),105,6)
 center("the light bearers persist.",114,8)
 center("feed the hunger "..gx,121,st%80<56 and 8 or 2)
end
