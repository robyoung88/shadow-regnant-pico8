-- shelob ----------------------

-- make shelob, crouching in the middle of her cavern
--
-- she attributes
--   x,y [number]: middle of her body
--   dx,dy [number]: way she faces, one of 8, length 1
--   a [number]: angle she is drawn at, which turns smoothly towards dx,dy
--   st [string]: what she is doing: prowl, strike or feed
--   tm [number]: frames left of a strike or meal [optional] (nil)
--   cool [number]: frames before she can strike again (0)
--   still [number]: frames she has stood still (0)
--   seen [number]: how close she is to being noticed, 0-1 (0)
--   pale [number]: how well the unseen see her. at 1 they tell the hunters (0)
--   hurt [number]: frames left of the red flash after a wound (0)
--   spin [table]: where the line she is laying starts, {x,y} [optional] (nil)
--   felt [number]: piece of web she can feel, see node [optional] (nil)
--   meal [prey]: what she is eating [optional] (nil)
--   feet [table]: list of 8 feet: 4 on her left, 4 on her right, front to back
--
-- foot attributes
--   x,y [number]: where it stands
--   k [number]: frames left of a step (0)
--   glow [number]: frames left of its glow after a vibration (0)
--
-- args: none
-- returns: [she]: a new table
-- callers: newhunt
-- globals: none
function newshe()
 local s={x=64,y=70,dx=0,dy=-1,a=.25,st="prowl",cool=0,still=0,seen=0,pale=0,
  hurt=0,feet={}}
 for i=1,8 do
  local x,y=foothome(s,i)
  add(s.feet,{x=x,y=y,k=0,glow=0})
 end
 return s
end

-- find where a foot wants to stand
-- args:
--   s [she]: shelob, only read
--   i [number]: foot, 1-8
-- returns: [number],[number]: place x,y
-- callers: newshe, stepfeet
-- globals: none
function foothome(s,i)
 local n=(i-1)%4
 local a=s.a+(i<5 and 1 or -1)*(.075+n*.105)
 -- the front and back pairs are the longest
 local r=(n==0 or n==3) and 14 or 11
 return s.x+cos(a)*r,s.y+sin(a)*r
end

-- walk her feet after her body: each one stays put until it is too far away
-- args:
--   s [she]: shelob
-- returns: nothing; changes s in place: feet
-- callers: stepshe
-- globals: none
function stepfeet(s)
 for i,f in ipairs(s.feet) do
  local x,y=foothome(s,i)
  if f.k>0 then
   f.x+=(x-f.x)/f.k
   f.y+=(y-f.y)/f.k
   f.k-=1
  else
   local far=dist(f,x,y)
   -- neighbours take turns, unless one is left far behind
   local o=s.feet[i%4==0 and i-1 or i+1]
   if (far>5 and o.k==0 or far>9) f.k=5
  end
  f.glow=max(0,f.glow-1)
 end
end

-- work out how far she can strike
-- args: none
-- returns: [number]: distance
-- callers: strike, stepstrike
-- globals:
--   have [table]: how many she has of each gift, by key
function range()
 return 17+have.reach*5
end

-- drive shelob with the buttons for one frame
--
-- d-pad=walk, o=start or end a line of silk, x=strike.
--
-- args: none
-- returns: nothing
-- callers: upd.hunt
-- globals:
--   hidespd [number]: her walking speed
--   silkspd [number]: times this on her own silk
--   she [she]: shelob
--   have [table]: how many she has of each gift, by key
function stepshe()
 local s=she
 s.cool,s.hurt=max(0,s.cool-1),max(0,s.hurt-1)
 if s.st=="strike" then
  stepstrike()
 elseif s.st=="feed" then
  s.tm-=1
  if (s.tm<=0) swallow()
 else
  local dx=tonum(btn(1))-tonum(btn(0))
  local dy=tonum(btn(3))-tonum(btn(2))
  if dx!=0 or dy!=0 then
   if (dx!=0 and dy!=0) dx*=.707 dy*=.707
   s.dx,s.dy,s.still=dx,dy,0
   local v=hidespd+have.haste*.15
   if (strandat(s,5)) v*=silkspd
   s.x+=dx*v
   s.y+=dy*v
   confine(s,5)
  else
   s.still+=1
  end
  if (btnp(4)) spin()
  if (btnp(5) and s.cool==0) strike()
 end
 s.a=(s.a+angdiff(atan2(s.dx,s.dy),s.a)*.2)%1
 stepfeet(s)
 feel()
end

-- start a line of silk where she stands, or tie it down if she has started one
-- args: none
-- returns: nothing
-- callers: stepshe
-- globals:
--   she [she]: shelob
function spin()
 local s=she
 if s.spin then
  if (dist(s.spin,s.x,s.y)>8) lay(s.spin.x,s.spin.y,s.x,s.y)
  s.spin=nil
 else
  s.spin={x=s.x,y=s.y}
 end
 sfx(7,3)
end

-- leap at prey: at the closest one she can see that way, or straight ahead
-- args: none
-- returns: nothing
-- callers: stepshe
-- globals:
--   striken [number]: frames a strike lasts
--   bitr [number]: prey this close to a strike is caught
--   she [she]: shelob
--   preys [table]: list of prey in the cavern
function strike()
 local s=she
 local near=range()+bitr
 for p in all(preys) do
  local dx,dy,d=toward(s,p.x,p.y)
  -- the unseen are left out: for those she has to aim herself. she does not leap
  -- at a bright star glass unless she faces it
  if p.k!=3 and not bright(p) and d<near and dx*s.dx+dy*s.dy>.5 then
   near,s.dx,s.dy=d,dx,dy
  end
 end
 s.st,s.tm,s.spin,s.still="strike",striken,nil,0
 sfx(4,3)
end

-- move a strike by one frame, and catch what it touches
--
-- a miss is loud: everything close by runs. a bright star glass burns her instead
-- of being caught.
--
-- args: none
-- returns: nothing
-- callers: stepshe
-- globals:
--   striken [number]: frames a strike lasts
--   bitr [number]: prey this close to a strike is caught
--   she [she]: shelob
--   preys [table]: list of prey in the cavern
function stepstrike()
 local s=she
 s.x+=s.dx*range()/striken
 s.y+=s.dy*range()/striken
 confine(s,5)
 for p in all(preys) do
  if dist(s,p.x,p.y)<bitr then
   if bright(p) then
    -- it throws her back
    burst(p,12)
    s.x-=s.dx*14
    s.y-=s.dy*14
    confine(s,5)
    s.st,s.cool="prowl",60
    wound(20)
    scare(p,34)
   else
    bite(p)
   end
   return
  end
 end
 s.tm-=1
 if s.tm<=0 then
  s.st,s.cool="prowl",45
  scare(s,34)
 end
end

-- catch prey and start to eat it
-- args:
--   p [prey]: what she caught
-- returns: nothing
-- callers: stepstrike
-- globals:
--   she [she]: shelob; changed here
--   preys [table]: list of prey in the cavern
--   graves [table]: places {x,y} of meals in this rite
function bite(p)
 del(preys,p)
 -- a grave, for the mournful to find
 add(graves,{p.x,p.y})
 she.st,she.tm,she.meal,she.seen="feed",50,p,0
 burst(p,24)
 -- whoever sees it happen runs
 scare(p,30)
 sfx(5,3)
end

-- finish a meal. a carrier leaves its note, which is kept at once
-- args: none
-- returns: nothing
-- callers: stepshe
-- globals:
--   kinds [table]: kinds of prey
--   she [she]: shelob
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
--   eaten [number]: meals in this rite; changed here
--   total [number]: meals in this game; changed here
--   notes [number]: how many notes she has found, saved; changed here
--   woe [number]: how much harder the notes have made it, 0-3
--   page [number]: the note on the screen; changed here
--   noted [boolean]: she has found a note in this game; changed here
function swallow()
 local s=she
 hunger=min(100,hunger+kinds[s.meal.k][3]*(woe>2 and .6 or 1))
 eaten+=1
 total+=1
 if (s.meal.k==8) notes+=1 noted,page=true,notes dset(16,notes)
 s.st,s.meal,s.cool="prowl",nil,10
end

-- find out which piece of web she can feel, and let her legs feel vibrations
--
-- she must stand still, or have the gift of tremor, and touch the silk with a foot
-- or her body.
--
-- args: none
-- returns: nothing
-- callers: stepshe
-- globals:
--   restn [number]: frames of standing still before she feels
--   pulses [table]: list of vibrations
--   she [she]: shelob
--   have [table]: how many she has of each gift, by key
function feel()
 local s=she
 s.felt=nil
 if (s.st!="prowl" or s.still<restn and have.tremor==0) return
 local on=strandat(s,6)
 for f in all(s.feet) do
  on=on or strandat(f,3)
 end
 if (not on) return
 s.felt=on.a.comp
 for p in all(pulses) do
  local q=p.s
  local x,y=q.a.x+q.ux*p.pos,q.a.y+q.uy*p.pos
  for f in all(s.feet) do
   -- most are far away: rule those out first
   if abs(f.x-x)<4 and q.a.comp==s.felt and f.glow<8 and dist(f,x,y)<4 then
    f.glow=16
    -- a strong one sounds different from a faint one
    sfx(p.amp>.45 and 3 or 2,2)
   end
  end
 end
end

-- wound her: it costs strength, so she gets hungrier
-- args:
--   n [number]: hunger lost
-- returns: nothing
-- callers: stepstrike, stepprey, watch, stepphial
-- globals:
--   she [she]: shelob; changed here
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
function wound(n)
 hunger-=n
 if (she.hurt==0) sfx(9,3)
 she.hurt=20
end
