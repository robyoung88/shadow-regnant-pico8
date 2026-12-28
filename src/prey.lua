-- prey ------------------------

-- let prey walk in through one gate, on its way to another
--
-- prey attributes
--   k [number]: kind, see kinds
--   x,y [number]: place
--   st [string]: what it is doing: walk, flee or hunt (blades only)
--   tm [number]: frames left of hunting, or of fear for the last carriers [optional]
--     (nil)
--   path [table]: list of places {x,y,grave} to go to. it leaves at the last one
--   mourn [number]: frames left of standing at a grave (0)
--   walk [number]: distance from gate to grave, for the mournful [optional] (nil)
--   grave [table]: the grave {x,y} it stands at [optional] (nil)
--   h [number]: angle it walks at, which turns smoothly
--   a [number]: angle it looks at
--   look [number]: a of the vigil, measured from h (0)
--   aim [number]: where look is going (0)
--   mate [prey]: the other one of the vigil, or who a guard protects [optional] (nil)
--   side [number]: how far it walks to the side of its mate, who leads [optional]
--     (nil=it leads)
--   on [strand]: silk it is caught in [optional] (nil)
--   buzz [number]: frames before it shakes the silk again (0)
--   r [number]: radius of its light now, 0=none
--   phial [boolean]: it still has its phial (wielders only)
--   spy [boolean]: it has seen her and follows her (unseen only) [optional] (nil)
--   shade [table]: shadows in its light, see findshade [optional] (nil)
--   step [number]: distance walked, for its feet (0)
--   flip [boolean]: looks to the left (false)
--
-- args:
--   k [number]: kind
-- returns: [prey]: a new table
-- callers: mourners_in, enter
-- globals:
--   cw [number]: width of the cavern
--   ch [number]: height of the cavern
--   gates [table]: places {x,y} where prey come and go
function newprey(k)
 local n=1+flr(rnd(4))
 local g,out=gates[n],gates[(n+flr(rnd(3)))%4+1]
 local path={}
 for n=1,2+flr(rnd(2)) do
  -- not inside a pillar, or it would circle that forever
  local o={x=14+rnd(cw-28),y=14+rnd(ch-28)}
  confine(o,4)
  add(path,{o.x,o.y})
 end
 add(path,out)
 return {k=k,x=g[1],y=g[2],st="walk",path=path,buzz=0,r=0,step=0,phial=k==7,
  mourn=0,h=atan2(64-g[1],58-g[2]),a=0,look=0,aim=0}
end

-- let the mournful in, each through another gate, to meet at the newest grave
--
-- they only know of graves that are there when they come in. those with a short walk
-- start further outside, so that all arrive together. afterwards they leave together,
-- through the gate that none of them came in by.
--
-- args: none
-- returns: nothing
-- callers: enter
-- globals:
--   gates [table]: places {x,y} where prey come and go
--   mourners [number]: how many mournful walk together
--   preys [table]: list of prey in the cavern
--   graves [table]: places {x,y} of meals in this rite
function mourners_in()
 local g,n,far,group=graves[#graves],flr(rnd(4)),0,{}
 local turn=atan2(gates[n+1][1]-g[1],gates[n+1][2]-g[2])
 for i=0,mourners-1 do
  -- they stand in a ring, each about on the side it comes from
  local q,gate,a=newprey(5),gates[(n+i)%4+1],turn+i/mourners
  local o={x=g[1]+cos(a)*9,y=g[2]+sin(a)*9}
  confine(o,4)
  q.path={gate,{o.x,o.y,g},gates[(n+3)%4+1]}
  q.walk=dist(o,gate[1],gate[2])
  far=max(far,q.walk)
  add(group,q)
 end
 for q in all(group) do
  local gate=q.path[1]
  local dx,dy=toward({x=64,y=58},gate[1],gate[2])
  q.x,q.y=gate[1]+dx*(far-q.walk),gate[2]+dy*(far-q.walk)
  q.h=atan2(-dx,-dy)
  add(preys,q)
 end
end

-- let prey into the cavern: alone, or a whole group for kinds that keep company
-- args:
--   k [number]: kind, or 9
-- returns: nothing
-- callers: upd.hunt
-- globals:
--   preys [table]: list of prey in the cavern
--   wards [table]: kinds of prey that are guarded
function enter(k)
 -- 9 is an unseen and a blade, each on its own way
 if (k==9) enter(2) k=3
 if (k==5) mourners_in() return
 -- a wielder comes as a guard of other prey, with a blade on the other side
 local p=add(preys,newprey(k==7 and rnd(wards) or k))
 -- a bell for the carrier of a note
 if (k==8) sfx(15,3) return
 if (k<6) return
 for side in all(k==6 and {10} or {-14,14}) do
  -- it comes in beside p, a little behind, and leaves by the same gate
  local q=add(preys,newprey(side<0 and 2 or k))
  q.h=p.h
  q.x,q.y=p.x-cos(p.h)*9-sin(p.h)*side,p.y-sin(p.h)*9+cos(p.h)*side
  q.mate,q.side,q.path=p,side,{p.path[#p.path]}
  if (k==6) p.mate=q
 end
end

-- move one prey by one frame
-- args:
--   p [prey]: who moves
-- returns: nothing; changes p in place
-- callers: upd.hunt
-- globals:
--   mournn [number]: frames the mournful stay at a grave
--   bown [number]: frames of that with bowed heads
--   kinds [table]: kinds of prey
--   pillars [table]: list of pillars
--   she [she]: shelob
--   preys [table]: list of prey in the cavern
--   spyd [number]: how far from her they stay
--   notes [number]: how many notes she has found, saved
--   woe [number]: how much harder the notes have made it, 0-3
function stepprey(p)
 local kind=kinds[p.k]
 -- the light flickers. a star glass slowly swells and fades
 p.r=kind[1]
 -- only an ember is left without the phial
 if (p.k==7 and not p.phial) p.r=13
 -- not a star glass or the carrier of a note, which are hard enough
 if (woe>0 and p.k%4>0) p.r*=1.15
 if (p.r>0) p.r+=p.k==4 and sin(t()/5)*12 or sin(t()*1.7+p.step/9)
 if p.mourn>0 and p.st=="walk" then
  -- head bowed to the grave first, then one slow look all around
  p.mourn-=1
  if p.mourn<mournn-bown then
   p.h+=1/(mournn-bown)
  else
   p.h+=angdiff(atan2(p.grave[1]-p.x,p.grave[2]-p.y),p.h)*.15
  end
  gaze(p)
  watch(p)
  return
 end
 local v=kind[2]
 -- keep: it goes on when it gets there, and does not turn to its next place
 local goal,keep=p.path[1]
 if p.st=="flee" then
  v*=2
 elseif p.st=="hunt" then
  v*=1.7
  goal,keep={she.x,she.y},true
  p.tm-=1
  if (p.tm<=0) p.st="walk"
  if dist(p,she.x,she.y)<9 and she.st=="prowl" then
   wound(18)
   p.st="flee"
  end
 end
 -- the vigil and guards keep beside the one who leads, for as long as it lives. the
 -- leader of the vigil waits if the other falls behind
 local m=p.mate
 if (m and count(preys,m)==0) m,p.mate=nil
 local beside=m and p.side and p.st=="walk"
 if beside then
  goal={m.x-sin(m.h)*p.side,m.y+cos(m.h)*p.side}
  v*=1.6
  keep=true
 elseif m and p.st=="walk" and dist(p,m.x,m.y)>18 then
  v*=.3
 end
 -- an unseen that has found her keeps its distance, swaying from side to side
 if p.spy and p.st=="walk" then
  local a=atan2(p.x-she.x,p.y-she.y)+sin(t()/6)*.1
  local o={x=she.x+cos(a)*spyd,y=she.y+sin(a)*spyd}
  confine(o,6)
  goal,keep={o.x,o.y},true
  v*=1.7
 end
 -- the last three carriers never go back. they come to her, a few steps at a time. in
 -- fear they shrink back from her, but not for long
 if p.k==8 and notes>8 then
  local s=p.st=="flee" and -1 or max(0,sin(t()/3))
  local o={x=p.x+(she.x-p.x)*s,y=p.y+(she.y-p.y)*s}
  confine(o,6)
  goal,keep={o.x,o.y},true
  p.tm=(p.tm or 0)-1
  if (p.tm<=0) p.st="walk"
 end
 v*=tangle(p)
 local dx,dy,d=toward(p,goal[1],goal[2])
 v=min(v,d)
 if d<4 and not keep then
  deli(p.path,1)
  p.grave=goal[3]
  if (p.grave) p.mourn=mournn
  if (#p.path==0) del(preys,p)
  return
 end
 -- go round pillars that are in the way, but not those behind the goal
 for q in all(pillars) do
  local qx,qy,qd=toward(p,q.x,q.y)
  if qd<q.r+9 and qd<d and qx*dx+qy*dy>.3 then
   local side=sgn(qx*dy-qy*dx)
   dx,dy=dx*.4-qy*side,dy*.4+qx*side
  end
 end
 p.x+=dx*v
 p.y+=dy*v
 p.step+=v
 p.h=beside and m.h or p.h+angdiff(atan2(dx,dy),p.h)*.08
 gaze(p)
 if (abs(dx)>.2) p.flip=dx<0
 for q in all(pillars) do
  local qx,qy,qd=toward(q,p.x,p.y)
  if (qd<q.r+3) p.x,p.y=q.x+qx*(q.r+3),q.y+qy*(q.r+3)
 end
 watch(p)
end

-- turn the eyes of prey
--
-- most look where they walk. the vigil turn their heads to one random angle after
-- another, but no part of their light ever falls outside scan.
--
-- args:
--   p [prey]: who looks
-- returns: nothing; changes p in place: a,look,aim
-- callers: stepprey
-- globals:
--   scan [number]: how far the vigil look to each side
--   scanspd [number]: how fast the vigil turn their heads
--   kinds [table]: kinds of prey
function gaze(p)
 if p.k==6 then
  p.look+=mid(-scanspd,p.aim-p.look,scanspd)
  local w=scan-kinds[6][4]
  if (p.look==p.aim) p.aim=rnd(w*2)-w
 end
 p.a=p.h+p.look
end

-- check whether prey is a star glass too bright to bite
-- args:
--   p [prey]: who to check, only read
-- returns: [boolean]: true if it is
-- callers: strike, stepstrike, drawlight, drawprey
-- globals:
--   glassr [number]: a star glass burns while its light is larger
function bright(p)
 return p.k==4 and p.r>glassr
end

-- hold prey back in the silk it walks through, and shake that silk
-- args:
--   p [prey]: who walks
-- returns: [number]: part of its speed that is left, 0-1;
--   changes p in place: on,buzz
-- callers: stepprey
-- globals:
--   wearn [number]: frames of struggling that break a strand
function tangle(p)
 local s,pos=strandat(p,3)
 p.buzz=max(0,p.buzz-1)
 if not s then
  p.on=nil
  return 1
 end
 if p.on!=s or p.buzz==0 then
  pluck(s,pos,p.on!=s and 1 or .7)
  p.buzz=18
 end
 p.on=s
 -- blades cut themselves free
 s.wear+=p.k==2 and 9 or 1
 if s.wear>=wearn then
  cut(s)
  relabel()
  sfx(8,3)
 end
 return .4
end

-- let prey look out for shelob
--
-- it notices her when she has been in its light for too long. the unseen see
-- her in the dark instead, follow her and tell the hunters. a star glass burns her too.
--
-- args:
--   p [prey]: who looks
-- returns: nothing; may change p in place: st,tm,path
-- callers: stepprey
-- globals:
--   notice [number]: how fast she is noticed in light, per frame
--   she [she]: shelob; changed here
--   spyr [number]: how far the unseen see her
--   have [table]: how many she has of each gift, by key
--   lit [boolean]: she is in somebody's light this frame; changed here
--   woe [number]: how much harder the notes have made it, 0-3
function watch(p)
 if (she.st!="prowl") return
 local d=dist(p,she.x,she.y)
 if p.k==3 then
  -- no light, but it sees in the dark, and hears her when she walks too close
  if (d<15 and she.still==0) alarm(p)
  if (d>70) p.spy=nil
  if d<spyr and p.st=="walk" and not blocked(p) then
   p.spy=true
   she.pale+=.05
   if (she.pale>=1) betray()
  end
 elseif shines(p,she) and not blocked(p) then
  lit=true
  if (p.k==4 and t()*8%1<.12) wound(1)
  -- the carrier of a note is on its guard
  she.seen+=notice*(p.k==8 and 2 or woe>1 and 1.5 or 1)/(1+have.shroud*.6)
  if she.seen>=1 then
   if (p.st=="walk") sfx(6,3)
   alarm(p)
   scare(p,30)
  end
 end
end

-- tell all blades and armed wielders where she is
--
-- called again and again while the unseen see her, so blades do not lose her.
--
-- args: none
-- returns: nothing
-- callers: watch
-- globals:
--   she [she]: shelob
--   preys [table]: list of prey in the cavern
function betray()
 for q in all(preys) do
  if q.phial then
   hurl(q,she)
  elseif q.k==2 and q.st!="flee" then
   if (q.st=="walk") sfx(14,3)
   q.st,q.tm="hunt",90
  end
 end
end

-- check whether the light of prey falls on a point, if no pillar is in the way
-- args:
--   p [prey]: who carries the light, only read
--   o [table]: point, anything with x,y
-- returns: [boolean]: true if it does
-- callers: watch, inlight
-- globals:
--   kinds [table]: kinds of prey
function shines(p,o)
 -- most points are far away: rule those out first, as this runs very often
 local x,y,r=o.x,o.y,p.r
 if (abs(p.x-x)>=r or abs(p.y-y)>=r) return false
 local w=kinds[p.k][4]
 -- a hood only lets it out in front
 return dist(p,x,y)<r and
  (not w or abs(angdiff(atan2(x-p.x,y-p.y),p.a))<w)
end

-- frighten one prey: it runs for the closest gate. a blade attacks instead
-- a wielder with a phial throws it at her instead.
--
-- args:
--   p [prey]: who is frightened
-- returns: nothing; changes p in place: st,tm,path
-- callers: watch, scare
-- globals:
--   gates [table]: places {x,y} where prey come and go
--   she [she]: shelob
function alarm(p)
 if (p.phial) hurl(p,she) return
 if (p.st!="walk") return
 if p.k==2 then
  p.st,p.tm="hunt",200
  return
 end
 p.st,p.tm="flee",60
 -- the vigil run together
 if (p.mate) alarm(p.mate)
 local near=999
 for g in all(gates) do
  local d=dist(p,g[1],g[2])
  if (d<near) near,p.path=d,{g}
 end
end

-- make a loud noise: it frightens all prey around it, and wielders throw at it
-- args:
--   o [table]: place, anything with x,y
--   r [number]: how far it frightens. wielders hear it from further away
-- returns: nothing
-- callers: stepstrike, bite, watch, stepphial
-- globals:
--   preys [table]: list of prey in the cavern
--   hearr [number]: how far the wielders hear
function scare(o,r)
 for p in all(preys) do
  local d=dist(p,o.x,o.y)
  if p.phial then
   if (d<hearr) hurl(p,o)
  elseif d<r then
   alarm(p)
  end
 end
end

-- check whether a pillar stands between a point and shelob
-- args:
--   o [table]: first point, anything with x,y
-- returns: [boolean]: true if one does, otherwise nil
-- callers: watch, stepphial
-- globals:
--   pillars [table]: list of pillars
--   she [she]: shelob
function blocked(o)
 local dx,dy,d=toward(o,she.x,she.y)
 for p in all(pillars) do
  local n=mid(0,(p.x-o.x)*dx+(p.y-o.y)*dy,d)
  if (dist(p,o.x+dx*n,o.y+dy*n)<p.r-1) return true
 end
end

-- let a wielder throw its phial, and then go and look what it hit
--
-- the phial falls short if the noise is too far away, and is never thrown quite
-- straight.
--
-- phial attributes
--   x,y [number]: where it lands
--   fx,fy [number]: where it was thrown from
--   n [number]: frames left before it bursts. below 0 is the flash
--   k,r,shade: like prey, to find where its light reaches
--   rows [table]: list of rows {left,right,y} its light reaches [optional] (nil)
--
-- args:
--   p [prey]: the wielder
--   q [table]: where the noise was, anything with x,y
-- returns: nothing; changes p in place: phial,mate,path
-- callers: betray, alarm, scare
-- globals:
--   throwr [number]: how far they can throw
--   missr [number]: how far off a phial can land
--   flyn [number]: frames a phial flies
--   fusen [number]: frames it lies before it bursts
--   blastr [number]: how far the burst reaches
--   phials [table]: list of thrown phials, see hurl
function hurl(p,q)
 local dx,dy,d=toward(p,q.x,q.y)
 local o={x=q.x,y=q.y}
 confine(o,4)
 p.phial,p.mate,p.path=false,nil,{{o.x,o.y},p.path[#p.path]}
 d=min(d,throwr)
 local a,e=rnd(),rnd(4+(missr-4)*d/throwr)
 o={x=p.x+dx*d+cos(a)*e,y=p.y+dy*d+sin(a)*e,fx=p.x,fy=p.y,
  n=flyn+fusen,k=7,r=blastr}
 confine(o,4)
 add(phials,o)
 sfx(11,2)
end

-- move a phial by one frame: it flies, lies there, and bursts
-- args:
--   o [phial]: see hurl
-- returns: nothing; changes o in place: n,shade,rows
-- callers: upd.hunt
-- globals:
--   she [she]: shelob
--   fusen [number]: frames it lies before it bursts
--   blastr [number]: how far the burst reaches
--   blast [number]: hunger lost to it
--   burnr [number]: silk this close to it burns
--   phials [table]: list of thrown phials, see hurl
--   tape [table]: takes rows of light instead of the screen [optional] (nil); changed here
function stepphial(o)
 o.n-=1
 if o.n==fusen then
  -- find where the burst will reach once, as it does not move any more
  tape={}
  findshade(o)
  drawlight(o)
  o.rows,tape=tape
 elseif o.n==0 then
  sfx(13,2)
  burst(o,30)
  local s=she
  -- two that burst together only hurt her once
  if s.hurt<21 and dist(o,s.x,s.y)<blastr and not blocked(o) then
   wound(blast)
   s.hurt=21
  end
  for i=1,9 do
   local s=strandat(o,burnr)
   if (s) cut(s)
  end
  relabel()
  -- it frightens nobody, but other wielders throw at it
  scare(o,0)
 elseif o.n<-14 then
  del(phials,o)
 elseif o.n>0 and o.n<fusen and o.n%(o.n>45 and 20 or 8)==0 then
  sfx(12,2)
 end
end
