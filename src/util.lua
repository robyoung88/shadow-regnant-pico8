-- measure the distance between two points
--
-- worked out in units of 8 pixels, as the square of the whole screen is too big
-- for a pico-8 number.
--
-- args:
--   a [table]: first point, anything with x,y
--   x,y [number]: second point
-- returns: [number]: distance in pixels
-- callers: toward, strandat, knot, stepfeet, spin, stepstrike, feel,
--   mourners_in, stepprey, watch, shines, alarm, scare, blocked, stepphial
-- globals: none
function dist(a,x,y)
 local dx,dy=(a.x-x)/8,(a.y-y)/8
 return sqrt(dx*dx+dy*dy)*8
end

-- find the direction from one point to another
-- args:
--   a [table]: from, anything with x,y
--   x,y [number]: to
-- returns: [number],[number],[number]: x and y parts of the unit vector from a to x,y,
--   and the distance in pixels. all 0 if they are less than .1 pixels apart
-- callers: confine, tie, strike, mourners_in, stepprey, blocked, hurl, newhunt,
--   findshade
-- globals: none
function toward(a,x,y)
 local d=dist(a,x,y)
 if (d<.1) return 0,0,0
 return (x-a.x)/d,(y-a.y)/d,d
end

-- find how far to turn from one angle to another, the short way round
-- args:
--   a [number]: angle to turn to
--   b [number]: angle to turn from
-- returns: [number]: turn, -.5 to .5
-- callers: stepshe, stepprey, shines, findshade
-- globals: none
function angdiff(a,b)
 return (a-b+.5)%1-.5
end

-- push something round out of the pillars and back inside the cavern
-- args:
--   o [table]: anything with x,y
--   r [number]: its radius
-- returns: nothing; changes o in place: x,y
-- callers: stepshe, stepstrike, newprey, mourners_in, stepprey, hurl
-- globals:
--   cw [number]: width of the cavern
--   ch [number]: height of the cavern
--   pillars [table]: list of pillars
function confine(o,r)
 for p in all(pillars) do
  local dx,dy,d=toward(p,o.x,o.y)
  if d<p.r+r then
   o.x,o.y=p.x+dx*(p.r+r),p.y+dy*(p.r+r)
  end
 end
 o.x,o.y=mid(o.x,r,cw-r),mid(o.y,r,ch-r)
end

-- print text centred on a column of the screen
-- args:
--   s [string]: text, one line
--   y [number]: top, in pixels
--   c [number]: colour
--   x [number]: middle, in pixels [optional] (64)
-- returns: nothing
-- callers: drw.title, drw.rite, drw.note, drw.gift, drw.dead, drw.found,
--   drw.reign
-- globals: none
function center(s,y,c,x)
 -- the first print is off screen, just to measure the width
 print(s,(x or 64)-print(s,0,-20)/2,y,c)
end

-- let ash drift up the screen, behind the words between hunts
-- args: none
-- returns: nothing
-- callers: drw.title, drw.rite, drw.note, drw.gift, drw.dead, drw.reign
-- globals: none
function drawash()
 for i=1,24 do
  local y=(i*37-t()*(4+i%5*2))%136
  pset((i*53+sin(t()/9+i/7)*5)%128,y,i%4==0 and 8 or i%3==0 and 5 or 2)
 end
end
