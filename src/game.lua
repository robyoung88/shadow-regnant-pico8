-- game ------------------------

-- switch to another screen
-- args:
--   s [string]: screen: title, rite, hunt, note, gift, dead, found
--     or reign
-- returns: nothing
-- callers: newgame, newhunt, upd.title, upd.hunt, upd.note, offer, upd.gift,
--   upd.dead, upd.found, upd.reign, _init
-- globals:
--   woe [number]: how much harder the notes have made it, 0-3; changed here
--   notes [number]: how many notes she has found, saved
--   mode [number]: way to play, 1=all rites, 2=the last two
--   tune [number]: music pattern that was started last; changed here
--   state [string]: current screen; changed here
--   st [number]: frames spent on this screen; changed here
--   cue [boolean]: the next music has yet to start; changed here
function go_to(s)
 state,st=s,0
 -- the notes make the last rites harder, until all of them are found
 woe=mode==2 and notes\3%4 or 0
 -- the hunt only has the low half of the music, so that the web can be heard
 -- and there is silence at the end of the story
 local n=s=="hunt" and 4 or s=="found" and -1 or 0
 -- fade out first. _update60 starts the next one
 if (n!=tune) music(-1,500) tune,cue=n,true
end

-- start a new game, or the last two rites again
--
-- she has no gifts, but can choose one between the last two.
--
-- args: none
-- returns: nothing
-- callers: upd.title
-- globals:
--   rites [table]: the levels
--   gifts [table]: all gifts
--   have [table]: how many she has of each gift, by key; changed here
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
--   noted [boolean]: she has found a note in this game; changed here
--   rite [number]: current level; changed here
--   mode [number]: way to play, 1=all rites, 2=the last two
--   began [number]: when this game started, in seconds; changed here
function newgame()
 have={}
 for g in all(gifts) do have[g[4]]=0 end
 hunger,rite,began=100,mode==2 and #rites-1 or 1,t()
 noted=false
 go_to("rite")
end

-- make the cavern for a rite: pillars, a little web to start from, and nobody yet
-- args: none
-- returns: nothing
-- callers: upd.rite
-- globals:
--   story [table]: all notes
--   pillars [table]: list of pillars; changed here
--   she [she]: the spider; changed here
--   preys [table]: list of prey in the cavern; changed here
--   graves [table]: places {x,y} of meals in this rite; changed here
--   phials [table]: list of thrown phials, see hurl; changed here
--   motes [table]: list of motes, see burst; changed here
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
--   lit [boolean]: she is in somebody's light this frame; changed here
--   eaten [number]: meals in this rite; changed here
--   due [number]: meals before a carrier comes [optional] (nil=none); changed here
--   nextin [number]: frames before more prey comes; changed here
--   noted [boolean]: she has found a note in this game
--   rite [number]: current level
--   notes [number]: how many notes she has found, saved
function newhunt()
 newweb()
 pillars,preys,motes,graves,phials={},{},{},{},{}
 -- one pillar in each corner area, away from the gates
 for i=0,3 do
  add(pillars,{x=i%2*66+24+rnd(14),y=i\2*52+22+rnd(12),r=6+rnd(4)})
 end
 she=newshe()
 -- a strand from each pillar to the middle, and a ring from pillar to pillar, so that
 -- all who come in cross silk
 local fx,fy
 for i in all(split"1,2,4,3,1") do
  local p=pillars[i]
  local dx,dy=toward(p,64,60)
  local x,y=p.x+dx*p.r,p.y+dy*p.r
  if (fx) lay(fx,fy,x,y) lay(x,y,64,60)
  fx,fy=x,y
 end
 hunger=max(hunger,75)
 eaten,nextin,lit=0,60,false
 -- the next note comes after 2-5 meals, in each of the last rites until she has eaten
 -- one. there is only one to find each time they are played
 due=rite>8 and not noted and notes<#story and 2+flr(rnd(4))
 go_to("hunt")
end

upd,drw={},{}

-- check for the x button, with a sound, unless the screen is still too new
-- args:
--   n [number]: frames that have to pass first
-- returns: [boolean]: true if it was pressed, otherwise nil
-- callers: upd.title, upd.rite, upd.note, upd.gift, upd.dead, upd.reign
-- globals:
--   st [number]: frames spent on this screen
function pressed(n)
 if (btnp(5) and st>n) sfx(1,3) return true
end

-- change a number with left and right, with a sound
-- args:
--   v [number]: the number
--   n [number]: how high it can go. the lowest is 1
-- returns: [number]: the new number
-- callers: upd.title, upd.note, upd.gift
-- globals: none
function choose(v,n)
 local o=v
 v=mid(1,v+tonum(btnp(1))-tonum(btnp(0)),n)
 if (o!=v) sfx(0,3)
 return v
end

-- title: choose a way to play, if the last rite has been finished, and wait for a
-- button
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   modes [table]: names of the ways to play
--   rites [table]: the levels
--   notes [number]: how many notes she has found, saved
--   mode [number]: way to play, 1=all rites, 2=the last two; changed here
--   best [number]: highest rite finished, saved
--   page [number]: the note on the screen; changed here
function upd.title()
 if (best==#rites) mode=choose(mode,#modes)
 if pressed(20) then
  if mode==3 then page=max(1,notes) go_to("note")
  else newgame() end
 end
end

-- words before a rite: wait for a button
-- args: none
-- returns: nothing
-- callers: _update60
-- globals: none
function upd.rite()
 if (pressed(20)) newhunt()
end

-- the hunt: move everything, let prey in, and watch her hunger
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   starve [number]: hunger lost per frame
--   rites [table]: the levels
--   she [she]: the spider; changed here
--   preys [table]: list of prey in the cavern
--   graves [table]: places {x,y} of meals in this rite
--   phials [table]: list of thrown phials, see hurl
--   have [table]: how many she has of each gift, by key
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
--   lit [boolean]: she is in somebody's light this frame; changed here
--   eaten [number]: meals in this rite
--   due [number]: meals before a carrier comes [optional] (nil=none); changed here
--   nextin [number]: frames before more prey comes; changed here
--   rite [number]: current level
--   notes [number]: how many notes she has found, saved
--   best [number]: highest rite finished, saved; changed here
--   st [number]: frames spent on this screen
--   runs [number]: how often the last rite was finished, saved; changed here
--   began [number]: when this game started, in seconds
--   took [number]: how long the last game took, in seconds; changed here
function upd.hunt()
 local r,n=rites[rite],notes
 lit=false
 foreach(preys,stepprey)
 foreach(phials,stepphial)
 -- eyes on her fade when she is back in the dark
 if (not lit) she.seen-=.02
 she.seen=mid(0,she.seen,1)
 she.pale=mid(0,she.pale-.02,1)
 stepshe()
 stepweb()
 stepmotes()
 nextin-=1
 if nextin<=0 and #preys<r[4] then
  local k=rnd(split(r[2]))
  -- the mournful only come when there is somebody to mourn
  if (k==5 and #graves==0) k=1
  if (due and eaten>=due) k,due=8
  enter(k)
  nextin=200
 end
 -- nothing else can hurt her while she eats
 if (she.st!="feed") hunger-=starve/(1+have.patience*.35)
 -- a heartbeat when it gets dangerous
 if (hunger<25 and st%50==0) sfx(10,3)
 if hunger<=0 then
  hunger=0
  sfx(9,3)
  go_to("dead")
 elseif notes>n then
  go_to("note")
 elseif eaten>=r[3] and she.st=="prowl" then
  best=max(best,rite)
  dset(0,best)
  sfx(1,3)
  if rite==#rites then
   runs+=1
   dset(17,runs)
   took=t()-began
   go_to("reign")
  else offer() end
 end
end

-- a note: the hunt waits until it is read. from the title, left and right turn pages
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   story [table]: all notes
--   notes [number]: how many notes she has found, saved
--   mode [number]: way to play, 1=all rites, 2=the last two
--   page [number]: the note on the screen; changed here
function upd.note()
 if mode==3 then
  page=choose(page,#story)
  if (pressed(10)) go_to("title")
 elseif pressed(60) then go_to(notes<#story and "hunt" or "found") end
end

-- pick three gifts to choose from
-- args: none
-- returns: nothing
-- callers: upd.hunt
-- globals:
--   gifts [table]: all gifts
--   have [table]: how many she has of each gift, by key
--   choice [table]: the three gifts on offer; changed here
--   pick [number]: selected gift, 1-3; changed here
function offer()
 local all6={}
 for g in all(gifts) do
  -- tremor is all or nothing
  if (g[4]!="tremor" or have.tremor==0) add(all6,g)
 end
 choice,pick={},2
 for i=1,3 do
  add(choice,del(all6,rnd(all6)))
 end
 go_to("gift")
end

-- choose a gift, then on to the next rite
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   have [table]: how many she has of each gift, by key; changed here
--   rite [number]: current level; changed here
--   choice [table]: the three gifts on offer; changed here
--   pick [number]: selected gift, 1-3; changed here
function upd.gift()
 pick=choose(pick,3)
 if pressed(30) then
  have[choice[pick][4]]+=1
  rite+=1
  go_to("rite")
 end
end

-- starved: wait for a button, then try the same rite again
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   hunger [number]: strength left, 0-100. at 0 she dies; changed here
--   st [number]: frames spent on this screen
function upd.dead()
 if (pressed(100)) hunger=100 go_to("rite")
 if (btnp(4) and st>100) go_to("title")
end

-- the end of the story: a last beat, then back to the title after a while
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   st [number]: frames spent on this screen
function upd.found()
 if (st==150) sfx(34,3)
 if (st>450) go_to("title")
end

-- the end: wait for a button
-- args: none
-- returns: nothing
-- callers: _update60
-- globals:
--   mode [number]: way to play, 1=all rites, 2=the last two; changed here
function upd.reign()
 -- the title then shows that the last rites can be played again
 if (pressed(90)) mode=2 go_to("title")
end

-- throw blood and ash around a place
--
-- mote attributes: x,y [number]: place, vx,vy [number]: speed, n [number]: frames
-- left, c [number]: colour
--
-- args:
--   o [table]: place, anything with x,y
--   n [number]: how many
-- returns: nothing
-- callers: stepstrike, bite, stepphial
-- globals:
--   motes [table]: list of motes, see burst
function burst(o,n)
 for i=1,n do
  local a,v=rnd(),.2+rnd(1.3)
  add(motes,{x=o.x,y=o.y,vx=cos(a)*v,vy=sin(a)*v,n=20+rnd(30),
   c=rnd({8,14,8,7})})
 end
end

-- move the motes by one frame
-- args: none
-- returns: nothing
-- callers: upd.hunt
-- globals:
--   motes [table]: list of motes, see burst
function stepmotes()
 for m in all(motes) do
  m.x+=m.vx m.y+=m.vy
  m.vx*=.93 m.vy*=.93
  m.n-=1
  if (m.n<=0) del(motes,m)
 end
end
