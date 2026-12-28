-- web -------------------------
--
-- the web is a list of strands between nodes. when something touches a strand it
-- sends out a wave: pulses that run along the silk and spread at every node.
--
-- node attributes
--   x,y [number]: place
--   links [table]: list of strands tied to it
--   comp [number]: which piece of web it belongs to. all nodes that are joined by
--     silk have the same number
--
-- strand attributes
--   a,b [node]: its ends
--   ux,uy [number]: direction from a to b, length 1
--   len [number]: length
--   wear [number]: frames of struggling it has taken (0)
--
-- wave attributes
--   seen [table]: strands it has been on, as keys, so that it never turns back
--
-- pulse attributes
--   s [strand]: strand it is on
--   pos [number]: how far along it, from a
--   dir [number]: way it runs: 1=to b -1=to a
--   amp [number]: strength, 0-1
--   w [wave]: wave it is part of

-- clear the web
-- args: none
-- returns: nothing
-- callers: newhunt
-- globals:
--   nodes [table]: list of nodes of the web; changed here
--   strands [table]: list of strands, oldest first; changed here
--   pulses [table]: list of vibrations; changed here
function newweb()
 nodes,strands,pulses={},{},{}
end

-- find the strand closest to a point
-- args:
--   o [table]: place, anything with x,y
--   r [number]: how far to look
-- returns: [strand],[number]: the strand, and how far along it the closest point
--   is; or nil if there is none
-- callers: knot, stepshe, feel, tangle, stepphial
-- globals:
--   strands [table]: list of strands, oldest first
function strandat(o,r)
 local found,bp
 for s in all(strands) do
  local a=s.a
  local pos=mid(0,(o.x-a.x)*s.ux+(o.y-a.y)*s.uy,s.len)
  local d=dist(o,a.x+s.ux*pos,a.y+s.uy*pos)
  if (d<r) found,bp,r=s,pos,d
 end
 return found,bp
end

-- tie two nodes together
-- args:
--   a,b [node]: the ends
--   i [number]: place in the list of strands, oldest first [optional] (the end)
-- returns: [strand]: the new strand, nil if it would be too short
-- callers: knot, lay
-- globals:
--   strands [table]: list of strands, oldest first
function tie(a,b,i)
 local ux,uy,len=toward(a,b.x,b.y)
 if (len<2) return
 local s={a=a,b=b,ux=ux,uy=uy,len=len,wear=0}
 add(strands,s,i or #strands+1)
 add(a.links,s)
 add(b.links,s)
 return s
end

-- remove a strand, and its ends if nothing else is tied to them
-- args:
--   s [strand]: strand to remove
-- returns: nothing
-- callers: knot, lay, tangle, stepphial
-- globals:
--   nodes [table]: list of nodes of the web
--   strands [table]: list of strands, oldest first
--   pulses [table]: list of vibrations
function cut(s)
 del(strands,s)
 for n in all({s.a,s.b}) do
  del(n.links,s)
  if (#n.links==0) del(nodes,n)
 end
 for p in all(pulses) do
  if (p.s==s) del(pulses,p)
 end
end

-- get a node to tie silk to: one that is close, a new knot in a strand, or a new
-- one on the bare stone
-- args:
--   x,y [number]: place
-- returns: [node]: the node
-- callers: lay
-- globals:
--   nodes [table]: list of nodes of the web
--   strands [table]: list of strands, oldest first
function knot(x,y)
 for n in all(nodes) do
  if (dist(n,x,y)<6) return n
 end
 local n={x=x,y=y,links={},comp=0}
 local s,pos=strandat(n,5)
 if s then
  -- replace the strand by its two halves, just as old
  n.x,n.y=s.a.x+s.ux*pos,s.a.y+s.uy*pos
  local i=1
  while (strands[i]!=s) i+=1
  -- the halves go in first, so that the ends aren't removed with the strand
  local h1,h2=tie(s.a,n,i),tie(n,s.b,i)
  if (h1) h1.wear=s.wear
  if (h2) h2.wear=s.wear
  cut(s)
 end
 add(nodes,n)
 return n
end

-- number the pieces of the web, so that joined silk has the same number
-- args: none
-- returns: nothing
-- callers: lay, tangle, stepphial
-- globals:
--   nodes [table]: list of nodes of the web
function relabel()
 local function spread(n,c)
  if (n.comp==c) return
  n.comp=c
  for s in all(n.links) do
   spread(s.a,c)
   spread(s.b,c)
  end
 end
 for n in all(nodes) do n.comp=0 end
 for i,n in ipairs(nodes) do
  if (n.comp==0) spread(n,i)
 end
end

-- lay a line of silk between two places
--
-- she can only keep so much of it up: the oldest strands fall when it's too much.
--
-- args:
--   ax,ay [number]: one end
--   bx,by [number]: other end
-- returns: nothing
-- callers: spin, newhunt
-- globals:
--   nodes [table]: list of nodes of the web
--   strands [table]: list of strands, oldest first
function lay(ax,ay,bx,by)
 local a,b=knot(ax,ay),knot(bx,by)
 if (a!=b) tie(a,b)
 while silkused()>silkmax() and #strands>1 do cut(strands[1]) end
 -- a node that was made but never tied
 for n in all(nodes) do
  if (#n.links==0) del(nodes,n)
 end
 relabel()
end

-- add up the silk that is in use
-- args: none
-- returns: [number]: length of all strands together
-- callers: lay, drawneeds
-- globals:
--   strands [table]: list of strands, oldest first
function silkused()
 local n=0
 for s in all(strands) do n+=s.len end
 return n
end

-- work out how much silk she can keep up
-- args: none
-- returns: [number]: length
-- callers: lay, drawneeds
-- globals:
--   have [table]: how many she has of each gift, by key
function silkmax()
 return 520+have.silk*110
end

-- send a vibration both ways along a strand
-- args:
--   s [strand]: strand that was touched
--   pos [number]: where, from its end a
--   amp [number]: strength, 0-1
-- returns: nothing
-- callers: tangle
-- globals:
--   pulses [table]: list of vibrations
function pluck(s,pos,amp)
 if (#pulses>60) return
 local w={seen={[s]=true}}
 for dir=-1,1,2 do
  add(pulses,{s=s,pos=pos,dir=dir,amp=amp,w=w})
 end
end

-- move all vibrations by one frame, and spread them at the knots
-- args: none
-- returns: nothing
-- callers: upd.hunt
-- globals:
--   wavespd [number]: speed of a vibration
--   fade [number]: strength a vibration keeps per frame
--   pass [number]: strength a vibration keeps at a knot
--   pulses [table]: list of vibrations
function stepweb()
 for p in all(pulses) do
  p.pos+=p.dir*wavespd
  p.amp*=fade
  local s=p.s
  if p.pos<0 or p.pos>s.len then
   del(pulses,p)
   local n=p.dir<0 and s.a or s.b
   for o in all(n.links) do
    if not p.w.seen[o] then
     p.w.seen[o]=true
     local up=o.a==n
     add(pulses,{s=o,pos=up and 0 or o.len,dir=up and 1 or -1,
      amp=p.amp*pass,w=p.w})
    end
   end
  elseif p.amp<.08 then
   del(pulses,p)
  end
 end
end
