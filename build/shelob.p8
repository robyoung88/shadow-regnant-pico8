pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- daughter of the unlight
-- the dark is fed
function rows(s)
local t={}
for r in all(split(s,"\n")) do add(t,split(r,"|")) end
return t
end
for r in all(rows[[cw|128|width of the cavern
ch|116|height. the strip below it shows hunger and silk
hidespd|.75|walking speed
silkspd|1.35|times this on her own silk
striken|8|frames a strike lasts
bitr|8|prey this close to a strike is caught
restn|12|frames of standing still before she can feel the web
notice|.07|how much of her is noticed per frame in light, 1=seen
starve|.0585|hunger lost per frame, of 100
wavespd|1.7|speed of a vibration along silk
fade|.993|strength it keeps per frame (0-1)
pass|.8|strength it keeps at a knot (0-1)
wearn|300|frames of struggling that break a strand
glassr|24|a star glass burns her mouth while its light is larger than this
mourners|3|how many mournful come at once, up to 4
mournn|200|frames they stay at a grave
bown|60|frames of that with their heads bowed, before they look around
scan|.375|how far the vigil look to each side, as an angle
scanspd|.005|how fast they turn their heads, per frame
spyr|40|how far the unseen see her
spyd|30|how far from her they stay once they have seen her
hearr|100|how far the wielders hear a loud noise
throwr|50|how far they can throw. for noises beyond, the phial falls short
missr|11|how far off a phial can land at full range. less when closer
flyn|30|frames a phial flies
fusen|100|frames it lies there before it bursts
blastr|60|how far the burst reaches
blast|60|hunger lost to it, of 100
burnr|18|silk this close to it burns]]) do _ENV[r[1]]=r[2] end
gates=rows[[127|58
64|0
0|58
64|115]]
kinds=rows[[25|.3|26
22|.36|32
0|.3|38
30|.26|45
40|.31|34|.1
36|.34|36|.07
26|.3|40
36|.4|60]]
wards=split"1,4"
rites=rows[[the pilgrims|1,1|5|2|their light makes them run.;wait at its edge, then strike.;;lay silk across their way,;rest a leg on it, and listen.
the unseen|3,3,1|5|2|something small has come;wearing nothing but absence.;;my eyes are no use.;the web will show me where.
the blades|2,2,1|6|2|these ones cut my lines,;and hunt what they can see.;;strike first.
the watcher|9,9,1|6|3|one i cannot see tells;the blades where i am.;;a pale eye means it has me.;hide behind stone, or eat it.
the mournful|5,5,1|6|2|they come from every side;to the last place i fed.;;their hoods hide everything;but what they face.;;i will come from behind.
the light|4,1,3|7|2|an old star in a glass.;it swells and it fades.;;bright, it burns my mouth.;strike when the glass is dim.
the vigil|6,6,1|6|2|two walk as one, each watching;where the other does not.;;neither of them;ever looks behind.
the phials|7,7,1|6|3|two guard another. one hunts,;one throws a star at any noise.;;when it lands, i run,;or put stone between us.
the encroaching|1,2,4,5,6,7,7,9,9|8|3|they come together now.;;one scream will scatter them.
the envelopment|2,4,5,6,7,7,9,9|10|3|no more hiding what i am.;;feed, until the dark;has only my name.]]
numerals=split"i,ii,iii,iv,v,vi,vii,viii,ix,x,xi,xii"
modes=split"a new hunger,the last rites,grave goods"
story=rows[[he was lost in the utter dark;where bravery fears to tread.;;he must be saved.|my dark.
something dwells in the dark.;it is hungry.;it sees the light;and hunts it.;;he must be saved.|they have forgotten my name.
we know where he is not.;he may have fallen;or been taken by the dark.;;he must be saved.|all dark is mine.
hope is fading;with the dwindling light.;as above, so below.;;he must be recovered.|still it burns.
he carries our fate.;we must bear it onwards.;;he must be recovered.|fate is mine to weave.
beware of the shadow;and the silken thread;twice wolf in alacrity;twice viper in toxicity.;;he must be recovered.|they know my face.
you must claim it;for the good of mankind.;the world wanes;;bring back the light.|preserve the dark.
it will be yours;face down your fear;she is finite;;bring back the light.|i will die with the world.
all is lost;but we may have retribution.;;bring back the light.|their flesh is thin.
suffering, we endure;our love outlasts the cold;we seek the light;that they do not;;bury it.|their love is thin gruel.
fear not the creature;your tribute gives us hope;a new day will come.;;bury the old.|their hope is bitter.
the tale is obscured;a hidden place in the dark;let her suffer alone;;it is forgotten.|it has been found.]]
gifts=rows[[reach|strike;further|1|reach
haste|walk;faster|2|haste
silk|longer;lines|3|silk
tremor|feel as;you walk|4|tremor
shroud|harder;to see|5|shroud
patience|hunger;slower|6|patience]]
gx,go="\151","\142"
function dist(a,x,y)
local dx,dy=(a.x-x)/8,(a.y-y)/8
return sqrt(dx*dx+dy*dy)*8
end
function toward(a,x,y)
local d=dist(a,x,y)
if (d<.1) return 0,0,0
return (x-a.x)/d,(y-a.y)/d,d
end
function angdiff(a,b)
return (a-b+.5)%1-.5
end
function confine(o,r)
for p in all(pillars) do
local dx,dy,d=toward(p,o.x,o.y)
if d<p.r+r then
o.x,o.y=p.x+dx*(p.r+r),p.y+dy*(p.r+r)
end
end
o.x,o.y=mid(o.x,r,cw-r),mid(o.y,r,ch-r)
end
function center(s,y,c,x)
print(s,(x or 64)-print(s,0,-20)/2,y,c)
end
function drawash()
for i=1,24 do
local y=(i*37-t()*(4+i%5*2))%136
pset((i*53+sin(t()/9+i/7)*5)%128,y,i%4==0 and 8 or i%3==0 and 5 or 2)
end
end
function newweb()
nodes,strands,pulses={},{},{}
end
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
function tie(a,b,i)
local ux,uy,len=toward(a,b.x,b.y)
if (len<2) return
local s={a=a,b=b,ux=ux,uy=uy,len=len,wear=0}
add(strands,s,i or #strands+1)
add(a.links,s)
add(b.links,s)
return s
end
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
function knot(x,y)
for n in all(nodes) do
if (dist(n,x,y)<6) return n
end
local n={x=x,y=y,links={},comp=0}
local s,pos=strandat(n,5)
if s then
n.x,n.y=s.a.x+s.ux*pos,s.a.y+s.uy*pos
local i=1
while (strands[i]!=s) i+=1
local h1,h2=tie(s.a,n,i),tie(n,s.b,i)
if (h1) h1.wear=s.wear
if (h2) h2.wear=s.wear
cut(s)
end
add(nodes,n)
return n
end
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
function lay(ax,ay,bx,by)
local a,b=knot(ax,ay),knot(bx,by)
if (a!=b) tie(a,b)
while silkused()>silkmax() and #strands>1 do cut(strands[1]) end
for n in all(nodes) do
if (#n.links==0) del(nodes,n)
end
relabel()
end
function silkused()
local n=0
for s in all(strands) do n+=s.len end
return n
end
function silkmax()
return 520+have.silk*110
end
function pluck(s,pos,amp)
if (#pulses>60) return
local w={seen={[s]=true}}
for dir=-1,1,2 do
add(pulses,{s=s,pos=pos,dir=dir,amp=amp,w=w})
end
end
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
function newshe()
local s={x=64,y=70,dx=0,dy=-1,a=.25,st="prowl",cool=0,still=0,seen=0,pale=0,
hurt=0,feet={}}
for i=1,8 do
local x,y=foothome(s,i)
add(s.feet,{x=x,y=y,k=0,glow=0})
end
return s
end
function foothome(s,i)
local n=(i-1)%4
local a=s.a+(i<5 and 1 or -1)*(.075+n*.105)
local r=(n==0 or n==3) and 14 or 11
return s.x+cos(a)*r,s.y+sin(a)*r
end
function stepfeet(s)
for i,f in ipairs(s.feet) do
local x,y=foothome(s,i)
if f.k>0 then
f.x+=(x-f.x)/f.k
f.y+=(y-f.y)/f.k
f.k-=1
else
local far=dist(f,x,y)
local o=s.feet[i%4==0 and i-1 or i+1]
if (far>5 and o.k==0 or far>9) f.k=5
end
f.glow=max(0,f.glow-1)
end
end
function range()
return 17+have.reach*5
end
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
function strike()
local s=she
local near=range()+bitr
for p in all(preys) do
local dx,dy,d=toward(s,p.x,p.y)
if p.k!=3 and not bright(p) and d<near and dx*s.dx+dy*s.dy>.5 then
near,s.dx,s.dy=d,dx,dy
end
end
s.st,s.tm,s.spin,s.still="strike",striken,nil,0
sfx(4,3)
end
function stepstrike()
local s=she
s.x+=s.dx*range()/striken
s.y+=s.dy*range()/striken
confine(s,5)
for p in all(preys) do
if dist(s,p.x,p.y)<bitr then
if bright(p) then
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
function bite(p)
del(preys,p)
add(graves,{p.x,p.y})
she.st,she.tm,she.meal,she.seen="feed",50,p,0
burst(p,24)
scare(p,30)
sfx(5,3)
end
function swallow()
local s=she
hunger=min(100,hunger+kinds[s.meal.k][3]*(woe>2 and .6 or 1))
eaten+=1
if (s.meal.k==8) notes+=1 noted,page=true,notes dset(16,notes)
s.st,s.meal,s.cool="prowl",nil,10
end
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
if abs(f.x-x)<4 and q.a.comp==s.felt and f.glow<8 and dist(f,x,y)<4 then
f.glow=16
sfx(p.amp>.45 and 3 or 2,2)
end
end
end
end
function wound(n)
hunger-=n
if (she.hurt==0) sfx(9,3)
she.hurt=20
end
function newprey(k)
local n=1+flr(rnd(4))
local g,out=gates[n],gates[(n+flr(rnd(3)))%4+1]
local path={}
for n=1,2+flr(rnd(2)) do
local o={x=14+rnd(cw-28),y=14+rnd(ch-28)}
confine(o,4)
add(path,{o.x,o.y})
end
add(path,out)
return {k=k,x=g[1],y=g[2],st="walk",path=path,buzz=0,r=0,step=0,phial=k==7,
mourn=0,h=atan2(64-g[1],58-g[2]),a=0,look=0,aim=0}
end
function mourners_in()
local g,n,far,group=graves[#graves],flr(rnd(4)),0,{}
local turn=atan2(gates[n+1][1]-g[1],gates[n+1][2]-g[2])
for i=0,mourners-1 do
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
function enter(k)
if (k==9) enter(2) k=3
if (k==5) mourners_in() return
local p=add(preys,newprey(k==7 and rnd(wards) or k))
if (k==8) sfx(15,3) return
if (k<6) return
for side in all(k==6 and {10} or {-14,14}) do
local q=add(preys,newprey(side<0 and 2 or k))
q.h=p.h
q.x,q.y=p.x-cos(p.h)*9-sin(p.h)*side,p.y-sin(p.h)*9+cos(p.h)*side
q.mate,q.side,q.path=p,side,{p.path[#p.path]}
if (k==6) p.mate=q
end
end
function stepprey(p)
local kind=kinds[p.k]
p.r=kind[1]
if (p.k==7 and not p.phial) p.r=13
if (woe>0 and p.k%4>0) p.r*=1.15
if (p.r>0) p.r+=p.k==4 and sin(t()/5)*12 or sin(t()*1.7+p.step/9)
if p.mourn>0 and p.st=="walk" then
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
if p.spy and p.st=="walk" then
local a=atan2(p.x-she.x,p.y-she.y)+sin(t()/6)*.1
local o={x=she.x+cos(a)*spyd,y=she.y+sin(a)*spyd}
confine(o,6)
goal,keep={o.x,o.y},true
v*=1.7
end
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
function gaze(p)
if p.k==6 then
p.look+=mid(-scanspd,p.aim-p.look,scanspd)
local w=scan-kinds[6][4]
if (p.look==p.aim) p.aim=rnd(w*2)-w
end
p.a=p.h+p.look
end
function bright(p)
return p.k==4 and p.r>glassr
end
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
s.wear+=p.k==2 and 9 or 1
if s.wear>=wearn then
cut(s)
relabel()
sfx(8,3)
end
return .4
end
function watch(p)
if (she.st!="prowl") return
local d=dist(p,she.x,she.y)
if p.k==3 then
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
she.seen+=notice*(woe>1 and p.k<8 and 1.5 or 1)/(1+have.shroud*.6)
if she.seen>=1 then
if (p.st=="walk") sfx(6,3)
alarm(p)
scare(p,30)
end
end
end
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
function shines(p,o)
local x,y,r=o.x,o.y,p.r
if (abs(p.x-x)>=r or abs(p.y-y)>=r) return false
local w=kinds[p.k][4]
return dist(p,x,y)<r and
(not w or abs(angdiff(atan2(x-p.x,y-p.y),p.a))<w)
end
function alarm(p)
if (p.phial) hurl(p,she) return
if (p.st!="walk") return
if p.k==2 then
p.st,p.tm="hunt",200
return
end
p.st,p.tm="flee",60
if (p.mate) alarm(p.mate)
local near=999
for g in all(gates) do
local d=dist(p,g[1],g[2])
if (d<near) near,p.path=d,{g}
end
end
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
function blocked(o)
local dx,dy,d=toward(o,she.x,she.y)
for p in all(pillars) do
local n=mid(0,(p.x-o.x)*dx+(p.y-o.y)*dy,d)
if (dist(p,o.x+dx*n,o.y+dy*n)<p.r-1) return true
end
end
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
function stepphial(o)
o.n-=1
if o.n==fusen then
tape={}
findshade(o)
drawlight(o)
o.rows,tape=tape
elseif o.n==0 then
sfx(13,2)
burst(o,30)
local s=she
if s.hurt<21 and dist(o,s.x,s.y)<blastr and not blocked(o) then
wound(blast)
s.hurt=21
end
for i=1,9 do
local s=strandat(o,burnr)
if (s) cut(s)
end
relabel()
scare(o,0)
elseif o.n<-14 then
del(phials,o)
elseif o.n>0 and o.n<fusen and o.n%(o.n>45 and 20 or 8)==0 then
sfx(12,2)
end
end
function go_to(s)
state,st=s,0
woe=mode==2 and notes\3%4 or 0
local n=s=="hunt" and 4 or s=="found" and -1 or 0
if (n!=tune) music(-1,500) tune,cue=n,true
end
function newgame()
have={}
for g in all(gifts) do have[g[4]]=0 end
hunger,rite,began=100,mode==2 and #rites-1 or 1,t()
noted=false
go_to("rite")
end
function newhunt()
newweb()
pillars,preys,motes,graves,phials={},{},{},{},{}
for i=0,3 do
add(pillars,{x=i%2*66+24+rnd(14),y=i\2*52+22+rnd(12),r=6+rnd(4)})
end
she=newshe()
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
due=rite>8 and not noted and notes<#story and 2+flr(rnd(4))
go_to("hunt")
end
upd,drw={},{}
function pressed(n)
if (btnp(5) and st>n) sfx(1,3) return true
end
function choose(v,n)
local o=v
v=mid(1,v+tonum(btnp(1))-tonum(btnp(0)),n)
if (o!=v) sfx(0,3)
return v
end
function upd.title()
if (best==#rites) mode=choose(mode,#modes)
if pressed(20) then
if mode==3 then page=max(1,notes) go_to("note")
else newgame() end
end
end
function upd.rite()
if (pressed(20)) newhunt()
end
function upd.hunt()
local r,n=rites[rite],notes
lit=false
foreach(preys,stepprey)
foreach(phials,stepphial)
if (not lit) she.seen-=.02
she.seen=mid(0,she.seen,1)
she.pale=mid(0,she.pale-.02,1)
stepshe()
stepweb()
stepmotes()
nextin-=1
if nextin<=0 and #preys<r[4] then
local k=rnd(split(r[2]))
if (k==5 and #graves==0) k=1
if (due and eaten>=due) k,due=8
enter(k)
nextin=200
end
if (she.st!="feed") hunger-=starve/(1+have.patience*.35)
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
function upd.note()
if mode==3 then
page=choose(page,#story)
if (pressed(10)) go_to("title")
elseif pressed(60) then go_to(notes<#story and "hunt" or "found") end
end
function offer()
local all6={}
for g in all(gifts) do
if (g[4]!="tremor" or have.tremor==0) add(all6,g)
end
choice,pick={},2
for i=1,3 do
add(choice,del(all6,rnd(all6)))
end
go_to("gift")
end
function upd.gift()
pick=choose(pick,3)
if pressed(30) then
have[choice[pick][4]]+=1
rite+=1
go_to("rite")
end
end
function upd.dead()
if (pressed(100)) hunger=100 go_to("rite")
if (btnp(4) and st>100) go_to("title")
end
function upd.found()
if (st==150) sfx(34,3)
if (st>450) go_to("title")
end
function upd.reign()
if (pressed(90)) mode=2 go_to("title")
end
function burst(o,n)
for i=1,n do
local a,v=rnd(),.2+rnd(1.3)
add(motes,{x=o.x,y=o.y,vx=cos(a)*v,vy=sin(a)*v,n=20+rnd(30),
c=rnd({8,14,8,7})})
end
end
function stepmotes()
for m in all(motes) do
m.x+=m.vx m.y+=m.vy
m.vx*=.93 m.vy*=.93
m.n-=1
if (m.n<=0) del(motes,m)
end
end
function sigil(x,y,r,c,turn)
circ(x,y,r,c)
circ(x,y,r-2,c)
circ(x,y,r*.38,c)
for i=0,7 do
local a=turn+i/8
local b=a+(i%2==0 and .05 or -.05)
local kx,ky=x+cos(b)*r*.72,y+sin(b)*r*.72
line(x+cos(a)*r*.38,y+sin(a)*r*.38,kx,ky,c)
line(kx,ky,x+cos(a)*r*.95,y+sin(a)*r*.95,c)
local ra=a+.0625
local rx,ry=x+cos(ra)*r*.82,y+sin(ra)*r*.82
line(rx,ry-2,rx+i%3-1,ry+1,c)
pset(rx+1-i%2*2,ry,c)
end
end
function slice(x,y,r,lo,hi,d1,d2)
local left,right={},{}
local px,py=x+cos(hi)*d2,y+sin(hi)*d2
for i=0,7 do
local a,d=lo+(hi-lo)*mid(0,(i-1)/5,1),i==0 and d1 or r
if (i==7) a,d=hi,d2
local ex,ey=x+cos(a)*d,y+sin(a)*d
local x1,y1,x2,y2=px,py,ex,ey
if (y1>y2) x1,y1,x2,y2=ex,ey,px,py
if y2>y1 then
local n,k=ceil(y1),(x2-x1)/(y2-y1)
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
function findshade(p)
local hood=kinds[p.k][4]
p.shade={}
for q in all(pillars) do
local dx,dy,d=toward(p,q.x,q.y)
if d<p.r+q.r then
local a,w=atan2(dx,dy),atan2(sqrt(d*d-q.r*q.r),-q.r)
if not hood or abs(angdiff(a,p.a))<hood+w then
local e=d*cos(w)
add(p.shade,{slice(p.x,p.y,p.r*1.05+2,a-w,a+w,e,e)})
end
end
end
end
function drawlight(p,core)
local star,r=p.k==4,p.r
local c=star and 1 or 3
if core then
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
function inlight(o)
for p in all(preys) do
if (shines(p,o)) return true
end
end
function drawweb()
for s in all(strands) do
local a,b=s.a,s.b
line(a.x,a.y,b.x,b.y,s.wear>wearn*.6 and 8 or a.comp==she.felt and 6 or 5)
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
function drawshe()
local s=she
local open=inlight(s) or s.st!="prowl"
local x,y,c,s1=s.x,s.y,cos(s.a),sin(s.a)
local leg,body,mark=open and 6 or 13,open and 4 or 2,open and 10 or 5
if (s.hurt%6>3) leg,body=14,8
for i,f in ipairs(s.feet) do
local n=2-(i-1)%4
local hx,hy=x+c*n,y+s1*n
local kx,ky=(hx+f.x)/2,(hy+f.y)/2-4
local lc=f.glow>0 and (f.glow>8 and 7 or 14) or leg
line(hx,hy,kx,ky,lc)
line(kx,ky,f.x,f.y,lc)
if (f.glow>8) circ(f.x,f.y,17-f.glow,8)
end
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
local e=max(s.seen,s.pale)
if e>0 and s.st=="prowl" then
local h,c=e*3,s.pale>s.seen and 12 or e>.6 and 14 or 7
y-=17
ovalfill(x-5,y-h,x+5,y+h,0)
oval(x-5,y-h,x+5,y+h,c)
circfill(x,y,e,c)
end
end
function drawprey(p)
if (p.k==3) return
if kinds[p.k][4] and sin(p.a)<-.4 then
local c=p.k==5 and 13 or 8
pal(1,c)
pal(10,c)
end
if p.k==4 then
if bright(p) then circ(p.x,p.y-2,7+t()*8%2,10)
else pal(10,5) pal(7,6) end
end
if (p.k==8) sigil(p.x,p.y-3,9+t()*4%2,10,t()/4)
if (p.k==7 and not p.phial) palt(7,true)
if (p.k==6 and p.mate and p.side) line(p.x,p.y,p.mate.x,p.mate.y,8)
spr(p.k*2-1+p.step\4%2,p.x-4,p.y-6,1,1,p.flip)
pal(1,1) pal(10,10) pal(7,7) palt()
if p.st=="hunt" and she.pale>.9 then
oval(p.x-4,p.y-14,p.x+3,p.y-9,12)
pset(p.x,p.y-11,12)
elseif p.st!="walk" then
print("!",p.x-1,p.y-13,p.st=="hunt" and 14 or 7)
end
end
function drawburst(o,flash)
if (not o.rows or flash!=(o.n<=0) or o.n>0 and o.n%(o.n>45 and 20 or 8)<4) return
local c=not flash and 1 or o.n>-6 and 7 or 12
for w in all(o.rows) do rectfill(w[1],w[3],w[2],w[3],c) end
end
function drawphial(o)
if (o.n<=0) return
local f=max(0,(o.n-fusen)/flyn)
local x,y=o.x+(o.fx-o.x)*f,o.y+(o.fy-o.y)*f+sin(f/2)*18
circfill(x,y,1.5,12)
line(x,y-3,x,y+3,7)
line(x-3,y,x+3,y,7)
if (f==0) circ(x,y,o.n%20/2,12)
end
function drawcavern()
sigil(64,60,50,2,0)
for o in all(phials) do drawburst(o,false) end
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
local m=s.meal
spr(m.k*2-1,m.x-4,m.y-6)
local n=50-s.tm
for i=1,n\5 do line(m.x-5,m.y-7+i,m.x+4,m.y-8+i*1.2,7) end
circ(m.x,m.y-2,n%25,n<25 and 14 or 8)
end
for m in all(motes) do pset(m.x,m.y,m.c) end
end
function drawneeds()
rectfill(0,ch,127,127,0)
line(0,ch,127,ch,2)
local w=hunger*.27
rect(26,119,82,122,2)
rectfill(54-w,120,54+w,121,hunger<25 and st%20<10 and 7 or 8)
local left=1-silkused()/silkmax()
for i=0,9 do
line(4+i*2,119,4+i*2,122,i<left*10 and 6 or 2)
end
local need=rites[rite][3]
for i=1,need do
local x=126-(need-i+1)*4
if i<=eaten then rectfill(x,119,x+1,122,14)
else rect(x,119,x+1,122,2) end
end
end
function drw.hunt()
if (she.st=="feed" and she.tm>42 or she.hurt>12) camera(rnd(4)-2,rnd(4)-2)
drawcavern()
camera()
drawneeds()
end
function drawmask(x,y,k)
ovalfill(x-14,y-22,x+14,y+16,0)
sspr(0,64,71,59,x-35,y-26)
for i=-6,6,12 do
ovalfill(x+i-4,y-6-k*3,x+i+4,y-6+k*3,0)
if (k>.5) circfill(x+i,y-6,1,14)
end
end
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
function drw.rite()
sigil(64,56,52,3,t()/120)
drawash()
center("\^w\^t"..numerals[rite],10,8)
center(rites[rite][1],25,7)
line(44,34,84,34,2)
for i,l in ipairs(split(rites[rite][5],";")) do
if (st>i*14) center(l,36+i*8,st>i*14+10 and 6 or 5)
end
if rite==1 then
center(go.." start and end a line of silk",94,13)
center(gx.." strike",102,13)
end
for i=1,woe do center(story[i*3][2],82+i*8,13) end
center(gx,118,st%80<56 and 8 or 2)
end
function drw.note()
drawash()
center("\^t"..(mode<3 and "a discovered note" or numerals[page]),8,10)
if (page<=notes) rectfill(1,22,126,82,6)
rect(3,24,124,80,5)
if (mode==3) center("\139 \145  "..gx,118,7)
if (page>notes) return
local w=split(story[page][1],";")
for i,l in ipairs(w) do center(l,46-#w*4+i*8,0) end
if (mode==3 or st>60 and page<#story) center(story[page][2],94,8)
if (st>60 and mode<3) center(gx,118,7)
end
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
function drw.dead()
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
function drw.found()
center(story[#story][2],max(61,129-st/2),7)
end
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
function _init()
cartdata("robyoung88_dotu_1")
best,notes,runs,mode=dget(0),dget(16),dget(17),1
poke(0x5f5c,255)
pal({[0]=0,129,130,128,132,133,134,7,136,4,9,11,12,141,8,15},1)
menuitem(1,"leave the dark",function() go_to("title") end)
go_to("title")
end
function _update60()
st+=1
if (cue and st>30) music(tune,500,3) cue=false
upd[state]()
end
function _draw()
cls()
drw[state]()
end
__gfx__
000000000066600000666000004440070044400700000000000000000077700000777000000dd000000dd0000088800000888000000700000007000000fff000
000000000666660006666600044444070444440700ddd00000ddd000077777000777770000dddd0000dddd0008aaa80008aaa80000777000007770000fffff00
00000000067776000677760004666407046664070dd7dd000dd7dd0007aaa70007aaa7000dddddd00dddddd08aa1aa808aa1aa8000070000000700000ff7ff00
00000000061716000617160004868407048684070d1d1d000d1d1d00071a1707071a17070d1a1dd00d1a1dd008aaa80008aaa80000999090009990900f1f1fa0
00000000067776000677760004666406046664060dd7dd000dd7dd0007aaa77707aaa7770dd1ddd00dd1ddd0008880000088800009191900091919000ff7f777
00000000066766000667660004464404044644040ddddda00ddddda0077a7707077a77070d5dd5d00d5dd5d008888800088888000999990009999900077fffa0
00000000066666000666660004444440044444400ddddd000ddddd0007777700077777000d5dd5d00d5dd5d008888800088888000999990009999900077fff00
00000000060006000060600004000400004040000d000d0000d0d00007000700007070000d0000d000d00d00080008000080800009000900009090000f000f00
00fff000000700000700700070070070000000000000000007777700000000000000000000000000000000000000000000000000000000000000000000000000
0fffff00007770000070070007070700007000000077770007000700000000000000000000000000000000000000000000000000000000000000000000000000
0ff7ff00070707000007007000777000070700000700007000707000000000000000000000000000000000000000000000000000000000000000000000000000
0f1f1fa0000700000070070077777770070700707007700700070000000000000000000000000000000000000000000000000000000000000000000000000000
0ff7f777000700000700700000777000700070770700007000707000000000000000000000000000000000000000000000000000000000000000000000000000
077fffa0000700000000000007070700000007000077770007070700000000000000000000000000000000000000000000000000000000000000000000000000
077fff00007070000777777070070070000007007000000707777700000000000000000000000000000000000000000000000000000000000000000000000000
00f0f000070007000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000060000000000000000000000000000000000000006000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000066000000000000000000000000000000000000066000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000606000000000000000000000000000000000000060600000000000000000000000000000000000000000000000000000000000000000000000
00000000000000600600000000000000000000000000000000000600600000000000000000000000000000000000000000000000000000000000000000000000
00000000000000600600000000000000000000000000000000000600600000000000000000000000000000000000000000000000000000000000000000000000
00000000000006000060000000000000777877700000000000006000060000000000000000000000000000000000000000000000000000000000000000000000
00000000000006000006000000000077777877777000000000060000060000000000000000000000000000000000000000000000000000000000000000000000
00000000000006000006000000000777778887777700000000060000060000000000000000000000000000000000000000000000000000000000000000000000
00000000000006000000600000007777787878777770000000600000006000000000000000000000000000000000000000000000000000000000000000000000
00000000000060000000600000077777787878777777000000600000006000000000000000000000000000000000000000000000000000000000000000000000
00000000000060000000060000777777787878777777700006000000006000000000000000000000000000000000000000000000000000000000000000000000
00000000000060000000006007777777778887766667770060000000006000000000000000000000000000000000000000000000000000000000000000000000
00000000000600000000006077077770777877707777077060000000000600000000000000000000000000000000000000000000000000000000000000000000
00000000005600000000000070007700077877000660007000000000000650000000000000000000000000000000000000000000000000000000000000000000
00000000005550000000000077077770777877707777077000000000005550000000000000000000000000000000000000000000000000000000000000000000
00000000005005000000000777777777777877776666777700000000050050000000000000000000000000000000000000000000000000000000000000000000
00000000005000550000000777777777777877777777777700000005500050000000000000000000000000000000000000000000000000000000000000000000
00000000005000005500000777777777777877777666677700000550000050000000000000000000000000000000000000000000000000000000000000000000
00000000050000000050007777777777777877777777777770005000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000005507777777777777877777666667770550000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007770000000007870000000007770000000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007777777777777877777766666770000000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007777777777777877777777777770000000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007777777777777877777776666670000000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007777777777777877777777777770000000000005000000000000000000000000000000000000000000000000000000000000000000
00000000050000000000007777777777777877777766666770000000000005000000000000000000000000000000000000000000000000000000000000000000
00000666666000000000007777777a77777877777a77777770000000000066666600000000000000000000000000000000000000000000000000000000000000
00000600500666666666600777777a77777877777a66667700666666666600500600000000000000000000000000000000000000000000000000000000000000
00000600500000000000000777777a77777877777a77777700000000000000500600000000000000000000000000000000000000000000000000000000000000
000006005000000000000007777777a777787777a666677700000000000000500600000000000000000000000000000000000000000000000000000000000000
000006005000000000000000777777a777787777a777777000000000000000500600000000000000000000000000000000000000000000000000000000000000
000006000000000000000000777777a777787777a666777000000000000000000600000000000000000000000000000000000000000000000000000000000000
000006000000000000000000777777a777787777a777777000000000000000000600000000000000000000000000000000000000000000000000000000000000
000006000000000000000000077777a777787777a666770000000000000000000600000000000000000000000000000000000000000000000000000000000000
0000060000000000000055550077777a7778777a7777700555500000000000000600000000000000000000000000000000000000000000000000000000000000
0000060000000000555500000007777a7078707a6667000000055550000000000600000000000000000000000000000000000000000000000000000000000000
0000006000055555000000000007777a7078707a7770000000000005555500006000000000000000000000000000000000000000000000000000000000000000
00000065555000000000000000007777707870666600000000000000000055556000000000000000000000000000000000000000000000000000000000000000
00055550000000000000000000007777707870777700000000000000000000005555000000000000000000000000000000000000000000000000000000000000
55500060000000000000000000000777707870666000000000000000000000006000555000000000000000000000000000000000000000000000000000000000
50000060000000000000000000000077707870770000000000000000000000006000005000000000000000000000000000000000000000000000000000000000
50000060000000000000000000000077777877770000000000000000000000006000005000000000000000000000000000000000000000000000000000000000
05000060000000000000000000000007777877700000000000000000000000006000050000000000000000000000000000000000000000000000000000000000
05000060000000000000000000000007777877700000000000000000000000006000050000000000000000000000000000000000000000000000000000000000
05000060000000000000000000000000777877000000000000000000000000006000050000000000000000000000000000000000000000000000000000000000
05000000000000000000000000000000077770000000000000000000000000000000050000000000000000000000000000000000000000000000000000000000
05000000000000000000000000000000000000000000000000000000000000000000050000000000000000000000000000000000000000000000000000000000
00500000000000000000000000000000000000000000000000000000000000000000500000000000000000000000000000000000000000000000000000000000
00500000000000000000000000000000000000000000000000000000000000000000500000000000000000000000000000000000000000000000000000000000
00500000000000000000000000000000000000000000000000000000000000000000500000000000000000000000000000000000000000000000000000000000
00500000000000000000000000000000000000000000000000000000000000000000500000000000000000000000000000000000000000000000000000000000
00050000000000000000000000000000000000000000000000000000000000000005000000000000000000000000000000000000000000000000000000000000
00050000000000000000000000000000000000000000000000000000000000000005000000000000000000000000000000000000000000000000000000000000
00050000000000000000000000000000000000000000000000000000000000000005000000000000000000000000000000000000000000000000000000000000
00050000000000000000000000000000000000000000000000000000000000000005000000000000000000000000000000000000000000000000000000000000
00050000000000000000000000000000000000000000000000000000000000000005000000000000000000000000000000000000000000000000000000000000
00005000000000000000000000000000000000000000000000000000000000000050000000000000000000000000000000000000000000000000000000000000
00005000000000000000000000000000000000000000000000000000000000000050000000000000000000000000000000000000000000000000000000000000
00005000000000000000000000000000000000000000000000000000000000000050000000000000000000000000000000000000000000000000000000000000
__label__
0000000000000000000000000000000000000000000000000000000000iiiiiiiiiiiii000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000iiiii0000000000000iiiii0000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000iii00000iiiiiiiiiiiii00000iii0000000000000000000000000000000000000000000000000
00000000000000000000000l00000000000000000000000iii000iiiii0000000000000iiiii000iii0000000000000000000000000000000000000000000000
000000000000000000000000000000000000o00000000ii000iii0000i000000000000000000iii000ii00000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000ii000ii000000i0000000000000000000000ii000ii000000000000000000000000000000000000000000
00000000000000000000000000000000000000000ii000ii00000000i000000000000000000000000ii000ii0000000000000000000000000000000000000000
0000000000000000000000000000000000000000i000ii000000000i00000000000000000i000000000ii000i000000000000000000000000000000000000000
000000000000000000000000000000000000000i00ii0000000000i000000000000000000i00000000000ii00i00000000000000000000000000000000000000
0000000000000000000000000000000000000ii00i000000000000i00000000000000000ii0000000000000i00ii000000000000000000000000000000000000
000000000000000000000000000000000000i00ii0000i0000000i0000000000000000000i00000000000000ii00i00000000000000000000000000000000000
00000000000000000000000000000000000i00i000000i000000i000000000000000000000000000000000000ii00i0000000000000000000000000000000000
0000000000000000000000000000000000i00i00000000i00000i000000000000000000000000000000000000i0i00i000000000000000000000000000000000
000000000000000000000000000000000i00i000000000i0000i0000000000000000000000000000000000000i00i00i00000000000000000000000000000000
00000000000000000000000000000000i00i000000000000000i0000000000000000000000000000000000000i000i00i0000000000000000000000000000000
0000000000000000000000000000000i00i000000000000000i0000000000000000i000000000000000000000i0000i00i000000000000000000000000000000
000000000000000000000000000000i00i00000000000000000i0000000000000000000000000000000000000i00000i00i00000000000000000000000000000
00000000000000000000000000000i00i0000000000000000000i000000000000000000000000000000000000i000000i00i0000000000000000000000000000
00000000000000000000000000000iiiiiiiiiiiiiiimi0000000i000000000000000000000000000000m0000i0000000i0i0000000000000000000000000000
0000000000000000000000000000i0i0000000000000mm00000000i0000000000000000000000000000mm0000i00000000i0i000000000000000000000000000
000000000000000000000000000i00i000000000000m0mi00000000i000000000000000000000000000m0m000i00000000i00i00000000000000000000000o00
00000000000000000000000000i00i0000000000000m00m00000000i00000000000000000000000000m00m000i000000000i00i0000000000000000000000000
00000000000000000000000000i0i00000000000000m00m000000000i0000000000000000000000000m00m000i0000000000i0i0000000000000000000000000
0000000000000000000000000i00i0000000000000m0000m000000000i000777o7770000000000000m0000m00i00000i0000i00i000000000000000000000000
0000000000000000000000000i0i00000000000000m0000im000000000077777o777770000000000m00000m00i00000i00000i0i000000000000000000000000
000000000000000000000000i00i00000000000000m0000imi0000000077777ooo77777000000000m00000m0ii0000i0i0000i00i00000000000000000000000
000000000000000000000000i0i000000000000000m00000im000000077777o7o7o777770000000m00000iim000000i0000000i0i00000000000000000000000
00000000000000000000000i00i00000000000000m000000im000000777777o7o7o777777000000m00iii00m00000000000000i00i0000000000000000000000
00000000000000000000000i0i000000000000000m000000i0m00007777777o7o7o77777770000miii00000m000000000000000i0i0000000000000000000000
00000000000000000000000i0i000000000000000m0000000i0m00777777777ooo77mmmm7770imi00000000m000000000000000i0i0000000000000000000000
0000000000000000000000i0i000000000000000m00000000i0m077077770777o777077770770m0000000000m000i00000000000i0i000000000000000000000
0000000000000000000000i0i00000000000000lm00000000i00070007700077o77000mm0007000000000000ml0i0ii000000000i0i000000000000000000000
0000000000000000000000i0i0000i000000000lll00000000i0077077770777o7770777707700000000000llli0000ii0000000i0i000000000000000000000
000000000000000000000i0i00000i000000000l00l0000000i0777777777777o7777mmmm7777000000000l00l0000000i0000000i0i00000000000000000000
000000000000000000000i0i0000i0000000000l000ll0000000777777777777o7777777777770000000ll00il00000000ii00000i0i00000000000000000000
000000000000000000000i0i0000i0000000000l00000ll00000777700000777o77700000m77700000ll00ii0l0000000000i0000i0i00000000000000000000
000000000000000000000i0i00000000000000l00000000l0007777000000077o770000000777700ol000i0000l0000000000ii00i0i00000000000000000000
000000000000000000000i0i00000000000000l000000000ll07770000800007o70000800007770ll000i00000l00l000000000iii0i00000000000000000000
00000000000000000000i0i000000000000000l0000000000i07770008880007o70008880007770i000i000000l00000000000000ii0i0000000000000000000
00000000000000000000i0i000000000000000l0000000000i07770000800007o7000080000m770i00i0000000l000000000000000i0i0000000000000000000
00000000000000000000i0i000000000000000l0000000000i07777000000077o77000000077770i0i00000000l000000000000000i0i0000000000000000000
0000000000i000000000i0i000000000000000l000000000i007777700000777o77700000mmmm700i000000000l000000000000000i0i0000000000000000000
00000000000000000000i0i000000000000000l000000000i007777777777777o777777777777700i000000000l000000000000000i0i0000000000000000000
00000000000000000000i0i000000000000000l000000000i007777777777777o777777mmmmm7700i000000000l000000000000000i0i0000000000000000000
00000000000000000000i0i00000000000mmmmmm00000000i007777777977777o777779777777700i00000000mmmmmm00000000000i0i0000000000000000000
00000000000000000000i0i00000000000m00l00mmmmmmmmmm00777777977777o777779mmmm7700mmmmmmmmmm00l00m00000000000i0i0000000000000000000
00000000000000000000i0i00000000000m00l000000000ii000777777977777o777779777777000i0000000000l00m00000000000i0i0000000000000000000
00000000000000000000i0i00000000000m00l00000000i0i000777777797777o77779mmmm777000i0000000000l00m00000000000i0i0000000000000000000
00000000000000000000i0i00000000000m00l0000000i000i00077777797777o77779777777000i00000000000l00m00000000000i0i000000000000000o000
00000000000000000000i0i00000000000m000000000i0000i00077777797777o77779mmm777000i00000000000000m00000000000i0i0000000000000000000
00000000000000000000i0iii000000000m00000000i00000i00077777797777o77779777777000i00000000000000m00000000000i0i0000000000000000000
000000000000000000000i0i0ii0000000m000000ii0000000i0007777797777o77779mmm77000i000000000000000m000i000000i0i00000000000000000000
000000000000000000000i0i000i00000om00000i00000000llll00777779777o77797777700llll00000000000000m000i000000i0i00000000000000000000
000000000000000000000i0i0000ii0000m0000i00000llll00i000077779707o7079mmm70000i00llll0000000000m00ii000000i0i00000000000000000000
000000000000000000000i0i000000i0000m00i0lllll0000000i00077779707o70797770000ii000000lllll0000m0000i000000i0i00000000000000000000
000000000000000000000i0i0000000ii00mllll000000000000i00007777707o70mmmm00000ii00000000000llllm00000000000i0i00000000000000000000
0000000000000000000000i0i0000000lllli0000000000000000ii007777707o707777000ii00i00000000000000llll0000000i0i000000000000000000000
0000000000000000000000i0i0000lll000m0000000000000000ii0i00777707o70mmm000i0000i00000000000000m000lll0000i0i000000000000000000000
0000000000000000000000i0i0000l00000m0000000000000iii0000ii077707o707700ii00000i00000000000000m00000l0000i0i000000000000000000000
00000000000000000000000i0i000l00000m0000000000iii000000000i77777o77770i00000000i0000000000000m00000l000i0i0000000000000000000000
00000000000000000000000i0i0000l0i00m0000000iii000000000000007777o77700000000000i0000000000000m0000l0000i0i0000000000000000000000
00000000000000000000000i00i000l0i00m0000iii000000000000000007777o77700000000000i0000000000000m0000l000i00i0000000000000000000000
000000000000000000000000i0i000l0ii0m00ii000000000000000000000777o770i00000000000i000000000000m0000l000i0i00000000000000000000000
000000000000000000000000i00i00l0i00000i000000000000000000000007777000i0000000000i00000000000000000l00i00i00000000000000000000000
0000000000000000000000000i0i00l0000000i0000000000000000000000000000000i000000000i00000000000000000l00i0i000000000000000000000000
0000000000000000000000000i00i00l000000i00000000000000000000000000000000i000000000i000000000000000l00i00i000000000000000000000000
00000000000000000000000000i0i00l000000i00000000000000000000000000000000i000000000i000000000000000l00i0i0000000000000000000000000
00000000000000000000000000i00i0l000000i000000000000000000000000000000000i00000000i000000000000000l0i00i0000000000000000000000000
000000000000000000000000000i00il000000i0000000000000000000000000000000000i00000000i00000000000000li00i00000000000000000000000000
000000000i000000000000000000i0i0l00000i00000000000000000000000000000000000i0000000iiiiiiiiiiiiiilii0i000000000000000000000000000
00000000000000000000000000000i0il00000i000000000000000000000000000000000000i00000000000000000000li0i0000000000000000000000000000
00000000000000000000000000000i00l00000i0000000000000000000000000000000000000i0000000000000000000l00i0000000000000000000000000000
000000000000000000000000000000i0li0000i00000000000000000000000000000000000000i00000000000000000il0i00000000000000000000000000000
0000000000000000000000000000000il0i000i0000000000000000000000000000000000000i00000i00000000000i0li000000000000000000000000000000
00000000000000000000000000000000il0i00i00000000000000000000l0000000000000000i00000i0000000000i0li0000000000000000000000000000000
000000000000000000000000000000000l00i0i000000000000000000000000000000000000i00000i0i00000000i00l00000000000000000000000000000000
000000000000000000000000000000000li00ii000000000000000i00000000000000000000i00000i000000000i00il00000000000000000000000000000000
00000000000000000000000000000000000i00i000000000000000i0000000000000000000i000000000000000i00i0000000000000000000000000000000000
000000000000000000000000000000000000i00ii000000000000i0i00000000000000000i00000000000000ii00i00000000000000000000000000000000000
0000000000000000000000000000000000000ii00i0000000000000i00000000000000000i0000000000000i00ii000000000000000000000000000000000000
000000000000000000000000000000000000000i00ii0000000000000000000000000000i000000000000ii00i00000000000000000000000000000000000000
0000000000000000000000000000000000000000i000ii0000000000000000000000000i00000000000ii000i000000000000000000000000000000000000000
00000000000000000000000000000000000000000ii000ii00000000000000000000000i000000000ii000ii0000000000000000000000000000000000000000
0000000000000000000000000000000000000000000ii000ii00000000000000000000i00000000ii000ii000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000ii000iii00000000000000000i00000iii000ii00000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000iii000iiiii00000000000i0iiiii000iii00l0000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000iii00000iiiiiiiiiiiii00000iii000000000000000000i000000000000000000000000000000
000000000000000000000000000000007777000077777700770077iiii7777007700770i77777700777777007777770000000000000000000000000000000000
00000000000000000000000000000000777700007777770077007700007777ii77ii77i077777700777777007777770000000000000000000000000000000000
00000000000000000000000000000000770077007700770077007700770000007700770000770000770000007700770000000000000000000000000000000000
0000000000000000000000i000000000770077007700770077007700770000007700770000770000770000007700770000000000000000000000000000000000
00000000000000000000000000000000770l77007777770077007700770000007777770000770000777700007777000000000000000000000000000000000000
00000000000000000000000000000000770077007777770077007700770000007777770000770000777700007777000000000000000000000000000000000000
00000000000000000000000000000000770077007700770077007700770077007700770000770000770000007700770000000000000000000000000000000000
00000000000000000000000000000000770077007700770077007700770077007700770000770000770000007700770000000000000000000000000000000000
00000000000000000000000000000000777777007700770000777700777777007700770000770000777777007700770000000000000000000000000000000000
00000000000000000000000000000000777777007700770000777700777777007700770000770000777777007700770000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000007777007777770000000000777777007700770077777700000000007700770077770000770000007777770000777700770077007777770000000000
00000000007777007777770000000000777777007700770077777700000000007700770077770000770000007777770000777700770077007777770000000000
00000000770077007700000000000000007700007700770077000000000000007700770077007700770000000077000077000000770077000077000000000000
00000000770077007700000000000000007700007700770077000000000000l07700770077007700770000000077000077000000770077000077000000000000
00000000770077007777000000000000007700007777770077770000000000007700770077007700770000000077000077000000777777000077000000000000
00000000770077007777000000000000007700007777770077770000000000007700770077007700770000000077000077000000777777000077000000000000
00000000770077007700000000000000007700007700770077000000000000007700770077007700770000000077000077007700770077000077000000000000
00000000770077007700000000000000007700007700770077000000000000007700770077007700770000000077000077007700770077000077000000000000
00000000777700007700000000000000007700007700770077777700000000000077770077007700777777007777770077777700770077i00077000000000000
00000000777700007700000000000000007700007700770077777700000000000077770077007700777777007777770077777700770077000077000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000ttt0t0t0ttt00000tt00ttt0ttt0t0t00000ttt0t0t00tt0ttt00000ttt0ttt00000ttt0ttt0tt00000000000000000000000000
0000000000000000000000000t00t0t0t0000000t0t0t0t0t0t0t0t00000ttt0t0t0t0000t000000t0t0t0000000t000t000t0t0000000000000000000000000
0000000000000000000000000t00ttt0tt000000t0t0ttt0tt00tt000000t0t0t0t0ttt00t000000tt00tt000000tt00tt00t0t0000000000000000000000000
0000000000000000000000000t00t0t0t0000000t0t0t0t0t0t0t0t00000t0t0t0t000t00t000000t0t0t0000000t000t000t0t0000000000000000000000000
0000000000000000000000000t00t0t0ttt00000ttt0t0t0t0t0t0t00000t0t00tt0tt000t000000ttt0ttt00000t000ttt0ttt0000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000i000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000ooo0ooo0ooo00oo00oo000000ooooo00000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000o0o0o0o0o000o000o0000000oo0o0oo0000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000ooo0oo00oo00ooo0ooo00000oooiooo0000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000o000o0o0o00000o000o00000oo0o0oo000000000o000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000o000o0o0ooo0oo00oo0000000ooooo00000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
000400001d03500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000c0000111451d0451d0251d01500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002902529015000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400001d253240451d0250000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200000c63018650246401862500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000500000866310453056530b63304625000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300002b7502c7502b7402c7402b7352c7150000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300002403530025000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200003405318635000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00050000104530c443086350000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000600000516300000031530000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0003000024720287302c740307302c725000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300003453534515000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00060000306702467318663106530a643056250000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00050000302312f241312322e21500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000c000030050300352b0502b04537040370253701500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001a00000e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2200e2200e2200e2200e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2300e2200e2200e2200e220
001a00000a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2200a2200a2200a2200a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2300a2200a2200a2200a220
001a00000723007230072300723007230072300723007230072300723007230072300722007220072200722007230072300723007230072300723007230072300723007230072300723007220072200722007220
001a00000923009230092300923009230092300923009230092300923009230092300922009220092200922009230092300923009230092300923009230092300923009230092300923009220092200922009220
001a00001a0401a0252103021025260302602529030290252804028025260302602521030210251d0301d0251a0401a0252103021025260302602529030290252804028025260302602521030210251d0301d025
001a000016040160251d0301d02522030220252603026025240402402522030220251d0301d0251a0301a02516040160251d0301d02522030220252603026025240402402522030220251d0301d0251a0301a025
001a000013040130251a0301a0251f0301f025220302202521040210251f0301f0251a0301a025160301602513040130251a0301a0251f0301f025220302202521040210251f0301f0251a0301a0251603016025
001a000015040150251c0301c02521030210252503025025240402402521030210251c0301c025190301902515040150251c0301c02521030210252503025025240402402521030210251c0301c0251903019025
001a00002d5342d5302d5302d5302d5202d5202d5202d525295342953029520295252853428530285202852529534295302953029530295302953029530295302952029520295202952029520295202952029525
001a00002653426530265302653026520265202652026525295342953029520295252b5342b5302b5202b52529534295302953029530295302953029520295202952029520295202952528534285302852028525
001a00002653426530265302653026530265302652026520265202652026520265252253422530225202252521534215302153021530215302153021530215302152021520215202152021520215202152021525
001a0000255342553025530255302553025530255202552025520255202552025525285342853028520285252d5342d5302d5302d5302d5302d5302d5302d5302d5202d5202d5202d5202d5202d5202d5202d525
001a00000e15300000000000e153000000000000000000000e15300000000000e153000000000000000000000e15300000000000e153000000000000000000000e15300000000000e15300000000000000000000
001a00000a15300000000000a153000000000000000000000a15300000000000a153000000000000000000000a15300000000000a153000000000000000000000a15300000000000a15300000000000000000000
001a00000715300000000000715300000000000000000000071530000000000071530000000000000000000007153000000000007153000000000000000000000715300000000000715300000000000000000000
001a00000915300000000000915300000000000000000000091530000000000091530000000000000000000009153000000000009153000000000000000000000915300000000000915300000000000000000000
1a0d002000000000000000000000000000000000000000002a67500000000002a62500000000002a635000000000000000000002a625000000000000000000002a67500000000000000000000000002a63500000
1a0d002000000000000000000000000000000000000000002a67500000000002a62500000000002a635000000000000000000002a625000000000000000000002a67500000000002a635000002a6352a6452a655
300a00000e073050730206500000000000000000000000000c043030450000000000000000000000000000000c023030250000000000000000000000000000000c01303015000000000000000000000000000000
__music__
01 10141844
00 11151944
00 12161a44
02 13171b44
01 101c4320
00 111d4320
00 121e4320
02 131f4321
