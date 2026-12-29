srand(3) sv[0]=9 _i() wait(5) press(1) ok("no choices before the end",mode==1)
sv[0]=10 sv[16]=4 _i() wait(5) press(1) press(1) wait(21) press(5) ok("opens at the last one found",state=="note" and page==4) drw.note() press(5) ok("not at once",state=="note") press(1) ok("next",page==5) drw.note() for i=1,20 do press(1) end ok("stops at twelve",page==12) for i=1,20 do press(0) end ok("stops at one",page==1) drw.note() wait(12) press(5) ok("back to the title",state=="title" and mode==3 and notes==4)
sv[16]=0 _i() mode=3 st=30 press(5) ok("none found",state=="note" and page==1) drw.note() go_to("title") mode=2
-- the last three carriers
function last(n) notes=n mode=2 newgame() go_to("rite") wait(25) press(5) pillars={} preys,nextin,strands,nodes={},30000,{},{} local p=newprey(8) add(preys,p) p.x,p.y=15,58 p.path={{20,58},{0,58}} she.x,she.y,she.seen=110,58,0 return p end
p=last(8) for i=1,400 do hunger=100 tick() end ok("the ninth leaves",#preys==0)
for n=9,11 do p=last(n) stop,ran,near,away=0,0,99,0 for i=1,3000 do hunger=100 she.st="prowl" local x,f=p.x,p.st tick() if abs(p.x-x)<.01 and p.st=="walk" then stop+=1 end if f=="walk" and p.st=="flee" then ran+=1 end d=DQ(p.x,p.y,she.x,she.y) near=min(near,d) if ran>0 then away=max(away,d) end inb=(inb!=false) and p.x>4 and p.x<124 and p.y>4 and p.y<112 end
ok(n+1 .." never leaves",#preys==1 and inb) ok(" comes to her",near<44,near) ok(" halting",stop>800,stop) ok(" afraid, again and again",ran>3 and away>50,ran.." away "..away) end
she.x,she.y,she.dx,she.dy,she.cool,she.seen=p.x+14,p.y,-1,0,0,0 press(5) wait(9) ok("can be eaten",she.st=="feed" and she.meal==p) wait(50) ok("twelfth",state=="note" and page==12 and notes==12 and woe==0)
p=last(9) preys={newprey(1)} alarm(preys[1]) for i=1,300 do hunger=100 tick() end ok("others still flee for good",#preys==0)
printh("done")
