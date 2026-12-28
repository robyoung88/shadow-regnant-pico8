srand(4) _i() newgame() st=99 press(5)
pillars={} she.x,she.y=-90,-90
-- a wielder and a blade guard other prey
function group(kind) quiet() phials={} she.st="prowl" newweb() wards={kind} enter(7) a,b,c=preys[1],preys[2],preys[3] a.path={{64,60},{100,60},{127,58}} b.path={{127,58}} c.path={{127,58}} w,k=b,c if b.k==2 then w,k=c,b end end
function away(n) for i=1,n do she.x,she.y,she.seen=-90,-90,0 foreach(preys,stepprey) end end
group(1) ok("ward, blade and wielder",#preys==3 and a.k==1 and k.k==2 and w.k==7 and w.phial) ok("in together",DQ(a.x,a.y,b.x,b.y)<18 and DQ(a.x,a.y,c.x,c.y)<18)
far=0 for i=1,240 do away(1) if i>40 then far=max(far,max(DQ(a.x,a.y,b.x,b.y),DQ(a.x,a.y,c.x,c.y))) end end ok("guards keep close",far<22,far) ok("on both sides",DQ(b.x,b.y,c.x,c.y)>20)
she.x,she.y=a.x,a.y bite(a) ok("ward dies: phial and blade",#phials==1 and not w.phial and k.st=="hunt",k.st)
group(1) away(900) ok("all leave",#preys==0,#preys)
group(4) away(60) del(preys,a) away(1500) ok("guards leave alone",#preys==0,#preys)
seen={} wards=split"1,4" for i=1,40 do preys={} enter(7) seen[preys[1].k]=1 end ok("guards of two kinds",seen[1] and seen[4])
printh("done")
