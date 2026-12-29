-- what every test starts with: a fake keyboard, silent sound, a save of its own and
-- checks. tests call tick() to run one frame of the game.

-- the same as dist, toward..., but with plain numbers
function DQ(a,b,x,y) return dist({x=a,y=b},x,y) end
function TQ(a,b,x,y) return toward({x=a,y=b},x,y) end
function SQ(x,y,r) scare({x=x,y=y},r) end
function HQ(p,x,y) hurl(p,{x=x,y=y}) end
function LQ(p,x,y) return shines(p,{x=x,y=y}) end

_i,_u,_d=_init,_update60,_draw
_init,_update60,_draw=nil,nil,nil
keys,prev={},{}
function btn(b) return keys[b]==true end
function btnp(b) return keys[b]==true and not prev[b] end
nsfx={} function sfx(n) nsfx[n]=(nsfx[n] or 0)+1 end function music(n) nmus=n end
sv={} function dset(a,b) sv[a]=b end function dget(a) return sv[a] or 0 end function cartdata() end
clk=0 function t() return clk/60 end
function tick() clk=(clk+1)%30000 _u() prev={} for b=0,5 do prev[b]=keys[b] end end
function press(b) keys={} tick() keys={[b]=true} tick() keys={} end
function ok(n,v,x) printh((v and "ok   " or "FAIL ")..n.." "..tostr(x or "")) end
function wait(n) for i=1,n do tick() end end

-- nobody comes in, and she is fed
function quiet() preys,nextin={},30000 hunger=100 pulses={} end
-- print the screen, for run.py to turn into a picture
function pg() _d() printh("shot") for y=0,127 do local s="" for x=0,127 do local c=pget(x,y) s..=sub("0123456789abcdef",c+1,c+1) end printh(s) end end
