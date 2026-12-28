pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- daughter of the unlight
-- the dark is fed
cw,ch=128,116
gates={{127,58},{64,0},{0,58},{64,115}}
hidespd=.75
silkspd=1.35
striken=8
bitr=8
restn=12
notice=.07
starve=.045
wavespd=1.7
fade=.993
pass=.8
wearn=300
kinds={
{r=25,spd=.3,food=26},
{r=22,spd=.36,food=32},
{r=0,spd=.3,food=38},
{r=30,spd=.26,food=45},
{r=40,spd=.31,food=34,w=.1},
{r=36,spd=.34,food=36,w=.07},
{r=26,spd=.3,food=40}}
glassr=24
mourners=3
mournn=200
bown=60
scan=.375
scanspd=.005
spyr=40
spyd=30
hearr=100
throwr=50
missr=11
flyn=30
fusen=100
blastr=60
wards=split"1,4"
blast=60
burnr=18
rites={
{"the pilgrims","1",5,2,"their light makes them run.\nwait at its edge, then strike.\n\nlay silk across their way,\nrest a leg on it, and listen."},
{"the unseen","3,3,1",5,2,"something small has come\nwearing nothing but absence.\n\nmy eyes are no use.\nthe web will show me where."},
{"the blades","2,2,1",6,2,"these ones cut my lines,\nand hunt what they can see.\n\nstrike first."},
{"the watcher","8,8,1",6,3,"one i cannot see tells\nthe blades where i am.\n\na pale eye means it has me.\nhide behind stone, or eat it."},
{"the mournful","5,5,1",6,2,"they come from every side\nto the last place i fed.\n\ntheir hoods hide everything\nbut what they face.\n\ni will come from behind."},
{"the light","4,1,3",7,2,"an old star in a glass.\nit swells and it fades.\n\nbright, it burns my mouth.\nstrike when the glass is dim."},
{"the vigil","6,6,1",6,2,"two walk as one, each watching\nwhere the other does not.\n\nneither of them\never looks behind."},
{"the phials","7,7,1",6,3,"two guard another. one hunts,\none throws a star at any noise.\n\nwhen it lands, i run,\nor put stone between us."},
{"the procession","1,2,4,5,6,7,7,8,8",8,3,"they come together now.\n\none scream will scatter them."},
{"the offering","2,4,5,6,7,7,8,8",10,3,"no more hiding what i am.\n\nfeed, until the dark\nhas only my name."}}
numerals=split"i,ii,iii,iv,v,vi,vii,viii,ix,x"
gifts={
{"reach","strike\nfurther",1},
{"haste","walk\nfaster",2},
{"silk","longer\nlines",3},
{"tremor","feel as\nyou walk",4},
{"shroud","harder\nto see",5},
{"patience","hunger\nslower",6}}
gx,go="\151","\142"
function dist(ax,ay,bx,by)
local dx,dy=(ax-bx)/8,(ay-by)/8
return sqrt(dx*dx+dy*dy)*8
end
function toward(ax,ay,bx,by)
local d=dist(ax,ay,bx,by)
if (d<.1) return 0,0,0
return (bx-ax)/d,(by-ay)/d,d
end
function angdiff(a,b)
return (a-b+.5)%1-.5
end
function confine(o,r)
for p in all(pillars) do
local dx,dy,d=toward(p.x,p.y,o.x,o.y)
if d<p.r+r then
o.x,o.y=p.x+dx*(p.r+r),p.y+dy*(p.r+r)
end
end
o.x,o.y=mid(o.x,r,cw-r),mid(o.y,r,ch-r)
end
function center(s,x,y,c)
print(s,x-print(s,0,-20)/2,y,c)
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
function strandat(x,y,r)
local found,bp
for s in all(strands) do
local a=s.a
local pos=mid(0,(x-a.x)*s.ux+(y-a.y)*s.uy,s.len)
local d=dist(a.x+s.ux*pos,a.y+s.uy*pos,x,y)
if (d<r) found,bp,r=s,pos,d
end
return found,bp
end
function tie(a,b,i)
local ux,uy,len=toward(a.x,a.y,b.x,b.y)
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
if (dist(n.x,n.y,x,y)<6) return n
end
local n={x=x,y=y,links={},comp=0}
local s,pos=strandat(x,y,5)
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
local far=dist(f.x,f.y,x,y)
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
if (strandat(s.x,s.y,5)) v*=silkspd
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
if (dist(s.spin.x,s.spin.y,s.x,s.y)>8) lay(s.spin.x,s.spin.y,s.x,s.y)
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
local dx,dy,d=toward(s.x,s.y,p.x,p.y)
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
if dist(s.x,s.y,p.x,p.y)<bitr then
if bright(p) then
burst(p.x,p.y,12)
s.x-=s.dx*14
s.y-=s.dy*14
confine(s,5)
s.st,s.cool="prowl",60
wound(20)
scare(p.x,p.y,34)
else
bite(p)
end
return
end
end
s.tm-=1
if s.tm<=0 then
s.st,s.cool="prowl",45
scare(s.x,s.y,34)
end
end
function bite(p)
del(preys,p)
add(graves,{p.x,p.y})
she.st,she.tm,she.meal,she.seen="feed",50,p,0
burst(p.x,p.y,24)
scare(p.x,p.y,30)
sfx(5,3)
end
function swallow()
local s=she
hunger=min(100,hunger+kinds[s.meal.k].food)
eaten+=1
total+=1
s.st,s.meal,s.cool="prowl",nil,10
end
function feel()
local s=she
s.felt=nil
if (s.st!="prowl" or s.still<restn and have.tremor==0) return
local on=strandat(s.x,s.y,6)
for f in all(s.feet) do
on=on or strandat(f.x,f.y,3)
end
if (not on) return
s.felt=on.a.comp
for p in all(pulses) do
local x,y=pulseat(p)
for f in all(s.feet) do
if abs(f.x-x)<4 and p.s.a.comp==s.felt and f.glow<8 and dist(f.x,f.y,x,y)<4 then
f.glow=16
sfx(p.amp>.45 and 3 or 2,2)
end
end
end
end
function pulseat(p)
local s=p.s
return s.a.x+s.ux*p.pos,s.a.y+s.uy*p.pos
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
q.walk=dist(gate[1],gate[2],o.x,o.y)
far=max(far,q.walk)
add(group,q)
end
for q in all(group) do
local gate=q.path[1]
local dx,dy=toward(64,58,gate[1],gate[2])
q.x,q.y=gate[1]+dx*(far-q.walk),gate[2]+dy*(far-q.walk)
q.h=atan2(-dx,-dy)
add(preys,q)
end
end
function enter(k)
if (k==8) enter(2) k=3
if (k==5) mourners_in() return
local p=add(preys,newprey(k==7 and rnd(wards) or k))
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
p.r=kind.r
if (p.k==7 and not p.phial) p.r=13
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
local v=kind.spd
local goal,keep=p.path[1]
if p.st=="flee" then
v*=2
elseif p.st=="hunt" then
v*=1.7
goal,keep={she.x,she.y},true
p.tm-=1
if (p.tm<=0) p.st="walk"
if dist(p.x,p.y,she.x,she.y)<9 and she.st=="prowl" then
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
elseif m and p.st=="walk" and dist(p.x,p.y,m.x,m.y)>18 then
v*=.3
end
if p.spy and p.st=="walk" then
local a=atan2(p.x-she.x,p.y-she.y)+sin(t()/6)*.1
local o={x=she.x+cos(a)*spyd,y=she.y+sin(a)*spyd}
confine(o,6)
goal,keep={o.x,o.y},true
v*=1.7
end
v*=tangle(p)
local dx,dy,d=toward(p.x,p.y,goal[1],goal[2])
v=min(v,d)
if d<4 and not keep then
deli(p.path,1)
p.grave=goal[3]
if (p.grave) p.mourn=mournn
if (#p.path==0) del(preys,p)
return
end
for q in all(pillars) do
local qx,qy,qd=toward(p.x,p.y,q.x,q.y)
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
local qx,qy,qd=toward(q.x,q.y,p.x,p.y)
if (qd<q.r+3) p.x,p.y=q.x+qx*(q.r+3),q.y+qy*(q.r+3)
end
watch(p)
end
function gaze(p)
if p.k==6 then
p.look+=mid(-scanspd,p.aim-p.look,scanspd)
local w=scan-kinds[6].w
if (p.look==p.aim) p.aim=rnd(w*2)-w
end
p.a=p.h+p.look
end
function bright(p)
return p.k==4 and p.r>glassr
end
function tangle(p)
local s,pos=strandat(p.x,p.y,3)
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
local d=dist(p.x,p.y,she.x,she.y)
if p.k==3 then
if (d<15 and she.still==0) alarm(p)
if (d>70) p.spy=nil
if d<spyr and p.st=="walk" and not blocked(p.x,p.y,she.x,she.y) then
p.spy=true
she.pale+=.05
if (she.pale>=1) betray()
end
elseif shines(p,she.x,she.y) and not blocked(p.x,p.y,she.x,she.y) then
lit=true
if (p.k==4 and t()*8%1<.12) wound(1)
she.seen+=notice/(1+have.shroud*.6)
if she.seen>=1 then
if (p.st=="walk") sfx(6,3)
alarm(p)
scare(p.x,p.y,30)
end
end
end
function betray()
for q in all(preys) do
if q.phial then
hurl(q,she.x,she.y)
elseif q.k==2 and q.st!="flee" then
if (q.st=="walk") sfx(14,3)
q.st,q.tm="hunt",90
end
end
end
function shines(p,x,y)
local r=p.r
if (abs(p.x-x)>=r or abs(p.y-y)>=r) return false
local w=kinds[p.k].w
return dist(p.x,p.y,x,y)<r and
(not w or abs(angdiff(atan2(x-p.x,y-p.y),p.a))<w)
end
function alarm(p)
if (p.phial) hurl(p,she.x,she.y) return
if (p.st!="walk") return
if p.k==2 then
p.st,p.tm="hunt",200
return
end
p.st="flee"
if (p.mate) alarm(p.mate)
local near=999
for g in all(gates) do
local d=dist(p.x,p.y,g[1],g[2])
if (d<near) near,p.path=d,{g}
end
end
function scare(x,y,r)
for p in all(preys) do
local d=dist(p.x,p.y,x,y)
if p.phial then
if (d<hearr) hurl(p,x,y)
elseif d<r then
alarm(p)
end
end
end
function blocked(ax,ay,bx,by)
local dx,dy,d=toward(ax,ay,bx,by)
for p in all(pillars) do
local n=mid(0,(p.x-ax)*dx+(p.y-ay)*dy,d)
if (dist(ax+dx*n,ay+dy*n,p.x,p.y)<p.r-1) return true
end
end
function hurl(p,x,y)
local dx,dy,d=toward(p.x,p.y,x,y)
local o={x=x,y=y}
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
burst(o.x,o.y,30)
local s=she
if s.hurt<21 and dist(o.x,o.y,s.x,s.y)<blastr and not blocked(o.x,o.y,s.x,s.y) then
wound(blast)
s.hurt=21
end
for i=1,9 do
local s=strandat(o.x,o.y,burnr)
if (s) cut(s)
end
relabel()
scare(o.x,o.y,0)
elseif o.n<-14 then
del(phials,o)
elseif o.n>0 and o.n<fusen and o.n%(o.n>45 and 20 or 8)==0 then
sfx(12,2)
end
end
function go_to(s)
state,st=s,0
local n=s=="hunt" and 4 or 0
if (n!=tune) music(n,900,3) tune=n
end
function newgame()
have={}
for g in all(gifts) do have[g[1]]=0 end
hunger,rite,total=100,1,0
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
local dx,dy=toward(p.x,p.y,64,60)
local x,y=p.x+dx*p.r,p.y+dy*p.r
if (fx) lay(fx,fy,x,y) lay(x,y,64,60)
fx,fy=x,y
end
hunger=max(hunger,75)
eaten,nextin,lit=0,60,false
go_to("hunt")
end
upd,drw={},{}
function upd.title()
if (btnp(5) and st>20) sfx(1,3) newgame()
end
function upd.rite()
if (btnp(5) and st>20) sfx(1,3) newhunt()
end
function upd.hunt()
local r=rites[rite]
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
enter(k)
nextin=200
end
if (she.st!="feed") hunger-=starve/(1+have.patience*.35)
if (hunger<25 and st%50==0) sfx(10,3)
if hunger<=0 then
hunger=0
sfx(9,3)
go_to("dead")
elseif eaten>=r[3] and she.st=="prowl" then
best=max(best,rite)
dset(0,best)
sfx(1,3)
if rite==#rites then go_to("reign")
else offer() end
end
end
function offer()
local all6={}
for g in all(gifts) do
if (g[1]!="tremor" or have.tremor==0) add(all6,g)
end
choice,pick={},2
for i=1,3 do
add(choice,del(all6,rnd(all6)))
end
go_to("gift")
end
function upd.gift()
local o=pick
if (btnp(0)) pick-=1
if (btnp(1)) pick+=1
pick=mid(1,pick,3)
if (o!=pick) sfx(0,3)
if btnp(5) and st>30 then
have[choice[pick][1]]+=1
rite+=1
sfx(1,3)
go_to("rite")
end
end
function upd.dead()
if (btnp(5) and st>60) hunger=100 sfx(1,3) go_to("rite")
if (btnp(4) and st>60) go_to("title")
end
function upd.reign()
if (btnp(5) and st>90) go_to("title")
end
function burst(x,y,n)
for i=1,n do
local a,v=rnd(),.2+rnd(1.3)
add(motes,{x=x,y=y,vx=cos(a)*v,vy=sin(a)*v,n=20+rnd(30),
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
local hood=kinds[p.k].w
p.shade={}
for q in all(pillars) do
local dx,dy,d=toward(p.x,p.y,q.x,q.y)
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
local hood,left,right=kinds[p.k].w,{},{}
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
function inlight(x,y)
for p in all(preys) do
if (shines(p,x,y)) return true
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
local open=inlight(s.x,s.y) or s.st!="prowl"
local c,s1=cos(s.a),sin(s.a)
local leg,body=open and 6 or 13,open and 4 or 2
if (s.hurt%6>3) leg,body=14,8
for i,f in ipairs(s.feet) do
local hx,hy=s.x+c*(2-(i-1)%4),s.y+s1*(2-(i-1)%4)
local kx,ky=(hx+f.x)/2,(hy+f.y)/2-4
local lc=f.glow>0 and (f.glow>8 and 7 or 14) or leg
line(hx,hy,kx,ky,lc)
line(kx,ky,f.x,f.y,lc)
if (f.glow>8) circ(f.x,f.y,17-f.glow,8)
end
circfill(s.x-c*5,s.y-s1*5,5,0)
circfill(s.x-c*5,s.y-s1*5,4,body)
line(s.x-c*3,s.y-s1*3,s.x-c*8,s.y-s1*8,open and 10 or 5)
circfill(s.x-c*5,s.y-s1*5,1,open and 10 or 5)
circfill(s.x+c*2,s.y+s1*2,3,0)
circfill(s.x+c*2,s.y+s1*2,2,body)
for i=-1,1,2 do
local ex,ey=s.x+c*4-s1*i*1.5,s.y+s1*4+c*i*1.5
pset(ex,ey,14)
end
local e=max(s.seen,s.pale)
if e>0 and s.st=="prowl" then
local h,c=e*3,s.pale>s.seen and 12 or e>.6 and 14 or 7
ovalfill(s.x-5,s.y-17-h,s.x+5,s.y-17+h,0)
oval(s.x-5,s.y-17-h,s.x+5,s.y-17+h,c)
circfill(s.x,s.y-17,e,c)
end
end
function drawprey(p)
if (p.k==3) return
if kinds[p.k].w and sin(p.a)<-.4 then
local c=p.k==5 and 13 or 8
pal(1,c)
pal(10,c)
end
if p.k==4 then
if bright(p) then circ(p.x,p.y-2,7+t()*8%2,10)
else pal(10,5) pal(7,6) end
end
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
circ(p.x,p.y,p.r,inlight(p.x,p.y) and 6 or 2)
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
for i=-1,1,2 do
for n=0,3 do
local kx,ky=x+i*(20+n*5),y-26+n*13
line(x+i*9,y-8+n*5,kx,ky,n%2==0 and 6 or 5)
line(kx,ky,x+i*(25+n*2),y-10+n*14,n%2==0 and 6 or 5)
end
end
ovalfill(x-14,y-22,x+14,y+16,0)
ovalfill(x-13,y-21,x+13,y+13,7)
for i=0,12 do
line(x-9+i*.6,y+7+i,x+9-i*.6,y+7+i,7)
end
for i=0,28,2 do
line(x+8-abs(i-12)*.3,y-15+i,x+12-abs(i-12)*.4,y-15+i,6)
end
for i=-1,1,2 do
ovalfill(x+i*6-4,y-6-k*3,x+i*6+4,y-6+k*3,0)
if (k>.5) circfill(x+i*6,y-6,1,14)
circfill(x+i*4,y-13,1,0)
circfill(x+i*9,y-13,1,0)
line(x+i*6,y,x+i*4,y+10,10)
line(x+i*2,y+9,x+i*2,y+14,0)
end
line(x,y-21,x,y+18,8)
circ(x,y-17,2,8)
end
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
function drw.rite()
sigil(64,56,52,3,t()/120)
drawash()
center("\^w\^t"..numerals[rite],64,10,8)
center(rites[rite][1],64,25,7)
line(44,34,84,34,2)
for i,l in ipairs(split(rites[rite][5],"\n")) do
if (st>i*14) center(l,64,36+i*8,st>i*14+10 and 6 or 5)
end
if rite==1 then
center(go.." start and end a line of silk",64,94,13)
center(gx.." strike",64,102,13)
end
center(gx,64,118,st%80<56 and 8 or 2)
end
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
function drw.reign()
sigil(64,46,40+sin(t()/6)*3,8,t()/30)
sigil(64,46,56,2,-t()/50)
drawash()
drawmask(64,46,1)
center("\^w\^tall is web",64,96,10)
center(total.." devoured",64,110,6)
if (st>90) center(gx,64,120,8)
end
function _init()
cartdata("robyoung88_dotu_1")
best=dget(0)
poke(0x5f5c,255)
pal({[0]=0,129,130,128,132,133,134,7,136,4,9,11,12,141,8,15},1)
menuitem(1,"leave the dark",function() go_to("title") end)
go_to("title")
end
function _update60()
st+=1
upd[state]()
end
function _draw()
cls()
drw[state]()
end
__gfx__
000000000066600000666000004440070044400700000000000000000077700000777000000dd000000dd0000088800000888000000700000007000000000000
000000000666660006666600044444070444440700ddd00000ddd000077777000777770000dddd0000dddd0008aaa80008aaa800007770000077700000000000
00000000067776000677760004666407046664070dd7dd000dd7dd0007aaa70007aaa7000dddddd00dddddd08aa1aa808aa1aa80000700000007000000000000
00000000061716000617160004868407048684070d1d1d000d1d1d00071a1707071a17070d1a1dd00d1a1dd008aaa80008aaa800009990900099909000000000
00000000067776000677760004666406046664060dd7dd000dd7dd0007aaa77707aaa7770dd1ddd00dd1ddd00088800000888000091919000919190000000000
00000000066766000667660004464404044644040ddddda00ddddda0077a7707077a77070d5dd5d00d5dd5d00888880008888800099999000999990000000000
00000000066666000666660004444440044444400ddddd000ddddd0007777700077777000d5dd5d00d5dd5d00888880008888800099999000999990000000000
00000000060006000060600004000400004040000d000d0000d0d00007000700007070000d0000d000d00d000800080000808000090009000090900000000000
00070000070070007007007000000000000000000777770000000000000000000000000000000000000000000000000000000000000000000000000000000000
00777000007007000707070000700000007777000700070000000000000000000000000000000000000000000000000000000000000000000000000000000000
07070700000700700077700007070000070000700070700000000000000000000000000000000000000000000000000000000000000000000000000000000000
00070000007007007777777007070070700770070007000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00070000070070000077700070007077070000700070700000000000000000000000000000000000000000000000000000000000000000000000000000000000
00070000000000000707070000000700007777000707070000000000000000000000000000000000000000000000000000000000000000000000000000000000
00707000077777707007007000000700700000070777770000000000000000000000000000000000000000000000000000000000000000000000000000000000
07000700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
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
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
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
__music__
01 10141844
00 11151944
00 12161a44
02 13171b44
01 101c4320
00 111d4320
00 121e4320
02 131f4321
