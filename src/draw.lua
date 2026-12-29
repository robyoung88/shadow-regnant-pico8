-- drawing the hunt ------------

-- draw a ritual circle: rings, eight bent legs and a ring of runes
-- args:
--   x,y [number]: middle
--   r [number]: radius
--   c [number]: colour
--   turn [number]: angle
-- returns: nothing
-- callers: drawprey, drawcavern, drw.title, drw.rite, drw.gift, drw.reign
-- globals: none
function sigil(x,y,r,c,turn)
 circ(x,y,r,c)
 circ(x,y,r-2,c)
 circ(x,y,r*.38,c)
 for i=0,7 do
  local a=turn+i/8
  -- a leg: out, and bent back in
  local b=a+(i%2==0 and .05 or -.05)
  local kx,ky=x+cos(b)*r*.72,y+sin(b)*r*.72
  line(x+cos(a)*r*.38,y+sin(a)*r*.38,kx,ky,c)
  line(kx,ky,x+cos(a)*r*.95,y+sin(a)*r*.95,c)
  -- a rune: a stroke and a dot
  local ra=a+.0625
  local rx,ry=x+cos(ra)*r*.82,y+sin(ra)*r*.82
  line(rx,ry-2,rx+i%3-1,ry+1,c)
  pset(rx+1-i%2*2,ry,c)
 end
end

-- find the rows of pixels in a slice of a circle, from two points to the arc
-- between them
-- args:
--   x,y [number]: middle of the circle
--   r [number]: radius
--   lo,hi [number]: angles where the slice starts and ends, less than .5 apart
--   d1,d2 [number]: how far from the middle it starts, along lo and along hi
-- returns: [table],[table]: left and right end of each row, by y
-- callers: findshade, drawlight
-- globals: none
function slice(x,y,r,lo,hi,d1,d2)
 -- walk along the outline to find the left and right end of each row of pixels
 local left,right={},{}
 local px,py=x+cos(hi)*d2,y+sin(hi)*d2
 for i=0,7 do
  -- the first point, 6 on the arc, then back to where it started
  local a,d=lo+(hi-lo)*mid(0,(i-1)/5,1),i==0 and d1 or r
  if (i==7) a,d=hi,d2
  local ex,ey=x+cos(a)*d,y+sin(a)*d
  local x1,y1,x2,y2=px,py,ex,ey
  if (y1>y2) x1,y1,x2,y2=ex,ey,px,py
  if y2>y1 then
   local n,k=ceil(y1),(x2-x1)/(y2-y1)
   -- nearly flat edges need no slope: the edges next to them cover the row
   if (y2-y1<.1) k=0
   x1+=(n-y1)*k
   for n=n,y2 do
    left[n],right[n]=min(left[n] or x1,x1),max(right[n] or x1,x1)
    x1+=k
   end
  end
  px,py=ex,ey
 end
 return left,right
end

-- draw a part of a row of light, except where shadows cross it. if there is a tape,
-- the parts go there
-- args:
--   a,b [number]: left and right end
--   y [number]: row
--   shade [table]: list of shadows, each {left,right} from slice
--   k [number]: first shadow that still has to be cut out
--   c [number]: colour
-- returns: nothing
-- callers: drawlight
-- globals:
--   tape [table]: takes rows of light instead of the screen [optional] (nil)
function drawrow(a,b,y,shade,k,c)
 if (a>b) return
 local s=shade[k]
 if not s then
  if tape then add(tape,{a,b,y}) else rectfill(a,y,b,y,c) end
  return
 end
 local l=s[1][y]
 if l and l<=b and s[2][y]>=a then
  drawrow(a,l-1,y,shade,k+1,c)
  a=s[2][y]+1
 end
 drawrow(a,b,y,shade,k+1,c)
end

-- find the shadows that pillars cast in the light of prey
-- args:
--   p [prey]: who carries the light
-- returns: nothing; changes p in place: shade
-- callers: stepphial, drawcavern
-- globals:
--   kinds [table]: kinds of prey
--   pillars [table]: list of pillars
function findshade(p)
 local hood=kinds[p.k][4]
 p.shade={}
 for q in all(pillars) do
  local dx,dy,d=toward(p,q.x,q.y)
  if d<p.r+q.r then
   -- the sides of a shadow just touch the pillar. it starts inside the pillar,
   -- which is drawn over it later, and ends outside the light
   local a,w=atan2(dx,dy),atan2(sqrt(d*d-q.r*q.r),-q.r)
   if not hood or abs(angdiff(a,p.a))<hood+w then
    local e=d*cos(w)
    add(p.shade,{slice(p.x,p.y,p.r*1.05+2,a-w,a+w,e,e)})
   end
  end
 end
end

-- light up the floor around prey, except in the shadows
--
-- shadows are left out, not painted black, as other light may fall there.
--
-- args:
--   p [prey]: who carries the light, only read
--   core [boolean]: draw the bright core, not the faint outside [optional] (nil)
-- returns: nothing
-- callers: stepphial, drawcavern
-- globals:
--   kinds [table]: kinds of prey
--   tape [table]: takes rows of light instead of the screen [optional] (nil)
function drawlight(p,core)
 local star,r=p.k==4,p.r
 local c=star and 1 or 3
 if core then
  -- a star glass loses its core while it is dim enough to bite
  if (star and not bright(p)) return
  r*=.62
  c=star and 13 or 5
 end
 if (r<=0) return
 local hood,left,right=kinds[p.k][4],{},{}
 if hood then
  left,right=slice(p.x,p.y,r,p.a-hood,p.a+hood,0,0)
 elseif #p.shade==0 and not tape then
  circfill(p.x,p.y,r,c)
 else
  for n=ceil(p.y-r),p.y+r do
   local w=sqrt(r*r-(n-p.y)*(n-p.y))
   left[n],right[n]=p.x-w,p.x+w
  end
 end
 for n,e in pairs(left) do
  drawrow(e,right[n],n,p.shade,1,c)
 end
end

-- check whether a point is in anybody's light
-- args:
--   o [table]: point, anything with x,y
-- returns: [boolean]: true if it is, otherwise nil
-- callers: drawshe, drawcavern
-- globals:
--   preys [table]: list of prey in the cavern
function inlight(o)
 for p in all(preys) do
  if (shines(p,o)) return true
 end
end

-- draw the silk, and the vibrations in the piece she can feel
-- args: none
-- returns: nothing
-- callers: drawcavern
-- globals:
--   wearn [number]: frames of struggling that break a strand
--   nodes [table]: list of nodes of the web
--   strands [table]: list of strands, oldest first
--   pulses [table]: list of vibrations
--   she [she]: the spider
--   st [number]: frames spent on this screen
function drawweb()
 for s in all(strands) do
  local a,b=s.a,s.b
  -- worn silk goes red before it breaks
  line(a.x,a.y,b.x,b.y,s.wear>wearn*.6 and 8 or a.comp==she.felt and 6 or 5)
  -- it shines where light falls on it: on the floor next to it, only light has odd
  -- colours. that is much faster than to ask every prey
  for n=0,s.len,3 do
   local x,y=a.x+s.ux*n,a.y+s.uy*n
   if (pget(x-s.uy*2,y+s.ux*2)%2==1) pset(x,y,7)
  end
 end
 for n in all(nodes) do
  pset(n.x,n.y,n.comp==she.felt and 7 or 6)
 end
 for p in all(pulses) do
  local s=p.s
  if s.a.comp==she.felt then
   -- a ripple across the strand, wider when it is strong
   for i=-6,6,2 do
    local n=p.pos+i
    if n>=0 and n<=s.len then
     local w=sin(i/6)*cos(i/24)*(1+p.amp*3)
     pset(s.a.x+s.ux*n-s.uy*w,s.a.y+s.uy*n+s.ux*w,p.amp>.45 and 7 or 14)
    end
   end
  end
 end
 if she.spin then
  line(she.spin.x,she.spin.y,she.x,she.y,st%8<4 and 7 or 6)
 end
end

-- draw the spider: hardly more than eyes in the dark, all of her in the light
-- args: none
-- returns: nothing
-- callers: drawcavern, drw.dead
-- globals:
--   she [she]: the spider
function drawshe()
 local s=she
 local open=inlight(s) or s.st!="prowl"
 local x,y,c,s1=s.x,s.y,cos(s.a),sin(s.a)
 local leg,body,mark=open and 6 or 13,open and 4 or 2,open and 10 or 5
 if (s.hurt%6>3) leg,body=14,8
 for i,f in ipairs(s.feet) do
  -- from the hip over a raised knee to the foot
  local n=2-(i-1)%4
  local hx,hy=x+c*n,y+s1*n
  local kx,ky=(hx+f.x)/2,(hy+f.y)/2-4
  local lc=f.glow>0 and (f.glow>8 and 7 or 14) or leg
  line(hx,hy,kx,ky,lc)
  line(kx,ky,f.x,f.y,lc)
  if (f.glow>8) circ(f.x,f.y,17-f.glow,8)
 end
 -- abdomen with a mark, then the head
 local bx,by,fx,fy=x-c*5,y-s1*5,x+c*2,y+s1*2
 circfill(bx,by,5,0)
 circfill(bx,by,4,body)
 line(x-c*3,y-s1*3,x-c*8,y-s1*8,mark)
 circfill(bx,by,1,mark)
 circfill(fx,fy,3,0)
 circfill(fx,fy,2,body)
 for i=-1.5,1.5,3 do
  pset(x+c*4-s1*i,y+s1*4+c*i,14)
 end
 -- an eye opens above her while she is being noticed: a pale one by the unseen
 local e=max(s.seen,s.pale)
 if e>0 and s.st=="prowl" then
  local h,c=e*3,s.pale>s.seen and 12 or e>.6 and 14 or 7
  y-=17
  ovalfill(x-5,y-h,x+5,y+h,0)
  oval(x-5,y-h,x+5,y+h,c)
  circfill(x,y,e,c)
 end
end

-- draw prey. the unseen are left out
-- args:
--   p [prey]: who to draw, only read
-- returns: nothing
-- callers: drawcavern
-- globals:
--   kinds [table]: kinds of prey
--   she [she]: the spider
function drawprey(p)
 if (p.k==3) return
 -- walking away, a hood shows no face
 if kinds[p.k][4] and sin(p.a)<-.4 then
  local c=p.k==5 and 13 or 8
  pal(1,c)
  pal(10,c)
 end
 -- a dim glass is grey, a bright one has a ring
 if p.k==4 then
  if bright(p) then circ(p.x,p.y-2,7+t()*8%2,10)
  else pal(10,5) pal(7,6) end
 end
 -- the carrier of a note has rays around its lamp
 if (p.k==8) sigil(p.x,p.y-3,9+t()*4%2,10,t()/4)
 -- hands without a phial are empty
 if (p.k==7 and not p.phial) palt(7,true)
 -- the cord between the vigil
 if (p.k==6 and p.mate and p.side) line(p.x,p.y,p.mate.x,p.mate.y,8)
 spr(p.k*2-1+p.step\4%2,p.x-4,p.y-6,1,1,p.flip)
 pal(1,1) pal(10,10) pal(7,7) palt()
 -- hunters that are told where she is have the pale eye too
 if p.st=="hunt" and she.pale>.9 then
  oval(p.x-4,p.y-14,p.x+3,p.y-9,12)
  pset(p.x,p.y-11,12)
 elseif p.st!="walk" then
  print("!",p.x-1,p.y-13,p.st=="hunt" and 14 or 7)
 end
end

-- show where a phial will burst, or its flash
-- args:
--   o [phial]: see hurl, only read
--   flash [boolean]: draw only the flash, or only the warning [optional] (nil)
-- returns: nothing
-- callers: drawcavern
-- globals: none
function drawburst(o,flash)
 -- the warning blinks faster in the end
 if (not o.rows or flash!=(o.n<=0) or o.n>0 and o.n%(o.n>45 and 20 or 8)<4) return
 local c=not flash and 1 or o.n>-6 and 7 or 12
 for w in all(o.rows) do rectfill(w[1],w[3],w[2],w[3],c) end
end

-- draw a phial in the air or on the floor
-- args:
--   o [phial]: see hurl, only read
-- returns: nothing
-- callers: drawcavern
-- globals:
--   flyn [number]: frames a phial flies
--   fusen [number]: frames it lies before it bursts
function drawphial(o)
 if (o.n<=0) return
 local f=max(0,(o.n-fusen)/flyn)
 local x,y=o.x+(o.fx-o.x)*f,o.y+(o.fy-o.y)*f+sin(f/2)*18
 circfill(x,y,1.5,12)
 line(x,y-3,x,y+3,7)
 line(x-3,y,x+3,y,7)
 if (f==0) circ(x,y,o.n%20/2,12)
end

-- draw everything in the cavern
-- args: none
-- returns: nothing
-- callers: drw.hunt
-- globals:
--   gates [table]: places {x,y} where prey come and go
--   pillars [table]: list of pillars
--   she [she]: the spider
--   preys [table]: list of prey in the cavern
--   graves [table]: places {x,y} of meals in this rite
--   phials [table]: list of thrown phials, see hurl
--   motes [table]: list of motes, see burst
function drawcavern()
 sigil(64,60,50,2,0)
 for o in all(phials) do drawburst(o,false) end
 -- all cores after all outsides, so that no light hides the core of another
 for p in all(preys) do findshade(p) drawlight(p) end
 for p in all(preys) do drawlight(p,true) end
 for g in all(gates) do
  circ(g[1],g[2],9,2)
  circ(g[1],g[2],6,2)
 end
 for o in all(phials) do drawburst(o,true) end
 for p in all(pillars) do
  circfill(p.x,p.y,p.r,0)
  circ(p.x,p.y,p.r,inlight(p) and 6 or 2)
  circ(p.x,p.y,p.r-3,3)
 end
 -- graves: a dry stain and a husk
 for g in all(graves) do
  ovalfill(g[1]-4,g[2]-1,g[1]+4,g[2]+2,2)
  line(g[1]-2,g[2],g[1]+2,g[2]-1,8)
  pset(g[1],g[2]-2,6)
 end
 drawweb()
 foreach(preys,drawprey)
 drawshe()
 foreach(phials,drawphial)
 local s=she
 if s.meal then
  -- it shows itself in the end, wrapped in silk
  local m=s.meal
  spr(m.k*2-1,m.x-4,m.y-6)
  local n=50-s.tm
  for i=1,n\5 do line(m.x-5,m.y-7+i,m.x+4,m.y-8+i*1.2,7) end
  circ(m.x,m.y-2,n%25,n<25 and 14 or 8)
 end
 for m in all(motes) do pset(m.x,m.y,m.c) end
end

-- draw her hunger, her silk and the meals she needs, below the cavern
-- args: none
-- returns: nothing
-- callers: drw.hunt
-- globals:
--   ch [number]: height of the cavern
--   rites [table]: the levels
--   hunger [number]: strength left, 0-100. at 0 she dies
--   eaten [number]: meals in this rite
--   rite [number]: current level
--   st [number]: frames spent on this screen
function drawneeds()
 rectfill(0,ch,127,127,0)
 line(0,ch,127,ch,2)
 -- hunger, from the middle out, like a mouth closing
 local w=hunger*.27
 rect(26,119,82,122,2)
 rectfill(54-w,120,54+w,121,hunger<25 and st%20<10 and 7 or 8)
 -- silk that is left
 local left=1-silkused()/silkmax()
 for i=0,9 do
  line(4+i*2,119,4+i*2,122,i<left*10 and 6 or 2)
 end
 -- one mark for each meal
 local need=rites[rite][3]
 for i=1,need do
  local x=126-(need-i+1)*4
  if i<=eaten then rectfill(x,119,x+1,122,14)
  else rect(x,119,x+1,122,2) end
 end
end

-- draw the hunt
-- args: none
-- returns: nothing
-- callers: _draw
-- globals:
--   she [she]: the spider
function drw.hunt()
 -- the screen shakes with a bite or a wound
 if (she.st=="feed" and she.tm>42 or she.hurt>12) camera(rnd(4)-2,rnd(4)-2)
 drawcavern()
 camera()
 drawneeds()
end
