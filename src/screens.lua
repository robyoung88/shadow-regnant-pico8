-- drawing the other screens ---

-- draw a mask: a bone face with eight eyes, split by a red line
-- args:
--   x,y [number]: middle
--   k [number]: how far its eyes are open, 0-1
-- returns: nothing
-- callers: drw.title, drw.dead, drw.reign
-- globals: none
function drawmask(x,y,k)
 -- horns that are legs
 for i=-1,1,2 do
  for n=0,3 do
   local kx,ky=x+i*(20+n*5),y-26+n*13
   line(x+i*9,y-8+n*5,kx,ky,n%2==0 and 6 or 5)
   line(kx,ky,x+i*(25+n*2),y-10+n*14,n%2==0 and 6 or 5)
  end
 end
 ovalfill(x-14,y-22,x+14,y+16,0)
 ovalfill(x-13,y-21,x+13,y+13,7)
 -- a narrow jaw
 for i=0,12 do
  line(x-9+i*.6,y+7+i,x+9-i*.6,y+7+i,7)
 end
 -- shadow on one side
 for i=0,28,2 do
  line(x+8-abs(i-12)*.3,y-15+i,x+12-abs(i-12)*.4,y-15+i,6)
 end
 for i=-1,1,2 do
  -- two large eyes and two small ones on each side
  ovalfill(x+i*6-4,y-6-k*3,x+i*6+4,y-6+k*3,0)
  if (k>.5) circfill(x+i*6,y-6,1,14)
  circfill(x+i*4,y-13,1,0)
  circfill(x+i*9,y-13,1,0)
  -- a gold line down each cheek
  line(x+i*6,y,x+i*4,y+10,10)
  line(x+i*2,y+9,x+i*2,y+14,0)
 end
 line(x,y-21,x,y+18,8)
 circ(x,y-17,2,8)
end

-- draw the title
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   best [number]: highest rite finished, saved
--   st [number]: frames spent on this screen
function drw.title()
 sigil(64,44,44,2,t()/90)
 drawash()
 drawmask(64,44,mid(0,sin(t()/7)*-2+1,1))
 center("\^w\^tdaughter",64,87,7)
 center("\^w\^tof the unlight",64,99,7)
 center("the dark must be fed",64,112,13)
 center("press "..gx,64,121,st%80<56 and 8 or 2)
 if (best>0) print(numerals[best],3,3,10)
end

-- draw the words before a rite
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   rites [table]: the levels
--   numerals [table]: roman numerals
--   gx [string]: x button glyph
--   go [string]: o button glyph
--   rite [number]: current level
--   st [number]: frames spent on this screen
function drw.rite()
 sigil(64,56,52,3,t()/120)
 drawash()
 center("\^w\^t"..numerals[rite],64,10,8)
 center(rites[rite][1],64,25,7)
 line(44,34,84,34,2)
 -- one line after another
 for i,l in ipairs(split(rites[rite][5],"\n")) do
  if (st>i*14) center(l,64,36+i*8,st>i*14+10 and 6 or 5)
 end
 if rite==1 then
  center(go.." start and end a line of silk",64,94,13)
  center(gx.." strike",64,102,13)
 end
 center(gx,64,118,st%80<56 and 8 or 2)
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
 center("\^tthe dark provides",64,10,7)
 for i,g in ipairs(choice) do
  local on=i==pick
  local x,y=i*42-20,on and 32 or 36
  rectfill(x-19,y,x+19,y+66,0)
  rect(x-19,y,x+19,y+66,on and 10 or 2)
  rect(x-17,y+2,x+17,y+64,on and 5 or 3)
  sigil(x,y+20,13,on and 8 or 5,on and t()/20 or i/16)
  -- each gift has its own mark in the circle
  if (not on) pal(7,5)
  spr(15+g[3],x-4,y+16)
  pal(7,7)
  center(g[1],x,y+38,on and 7 or 5)
  local w=split(g[2],"\n")
  center(w[1],x,y+48,on and 6 or 5)
  center(w[2],x,y+55,on and 6 or 5)
 end
 center("\139 \145  "..gx.." accept",64,114,8)
end

-- draw her end
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   gx [string]: x button glyph
--   go [string]: o button glyph
--   total [number]: meals in this game
--   st [number]: frames spent on this screen
function drw.dead()
 drawash()
 drawmask(64,44,max(0,1-st/60))
 center("the hunger remains",64,82,8)
 center(total.." devoured",64,92,5)
 if st>60 then
  center(gx.." rise again",64,108,7)
  center(go.." let it end",64,116,5)
 end
end

-- draw her triumph
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   gx [string]: x button glyph
--   total [number]: meals in this game
--   st [number]: frames spent on this screen
function drw.reign()
 sigil(64,46,40+sin(t()/6)*3,8,t()/30)
 sigil(64,46,56,2,-t()/50)
 drawash()
 drawmask(64,46,1)
 center("\^w\^tall is web",64,96,10)
 center(total.." devoured",64,110,6)
 if (st>90) center(gx,64,120,8)
end
