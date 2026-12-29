-- the carriers of notes
function rep(r) mode=2 newgame() rite=r wait(25) press(5) end
function quiet() preys,nextin={},30000 hunger=100 pulses={} end
srand(3) sv[0]=10 _i() ok("no notes",notes==0) mode=1 newgame() rite=9 wait(25) press(5) ok("one in a first game too",due) rite=8 newhunt() ok("not before rite nine",not due) rite=9 newhunt()
lo,hi=9,0 for i=1,60 do rep(9) lo,hi=min(lo,due),max(hi,due) end ok("due after 2-5",lo==2 and hi==5,lo..hi)
function come() nextin=0 preys={} tick() local n=0 for p in all(preys) do if p.k==8 then n+=1 c=p end end return n end
rep(9) eaten=due-1 z=0 for i=1,40 do z+=come() end ok("not too early",z==0) eaten=due ok("comes",come()==1 and #preys==1) ok("bell",nsfx[15]==1) z=0 for i=1,40 do z+=come() end ok("only once",z==0)
function eat() local p=newprey(8) preys={p} pillars={} p.x,p.y=60,60 p.path={{64,115}} she.st,she.cool="prowl",0 she.x,she.y,she.dx,she.dy=60,80,0,-1 press(5) wait(8) return p end
quiet() eat() ok("caught",she.st=="feed" and she.meal.k==8) wait(48) ok("note opens",state=="note" and notes==1 and sv[16]==1,state) x=she wait(20) press(5) ok("time to read",state=="note") wait(45) _d() press(5) ok("back to the hunt",state=="hunt" and she==x and eaten>0)
hunger=.01 tick() wait(101) press(5) wait(25) press(5) ok("no second one after death",state=="hunt" and not due) preys={} eaten=99 tick() ok("gift",state=="gift") wait(31) press(5) wait(25) press(5) ok("none in rite ten after one in nine",rite==10 and not due) preys={} eaten=99 tick() wait(91) press(5) mode=2 wait(21) press(5) wait(25) press(5) ok("one in the next game",rite==9 and due) preys={} eaten=99 tick() wait(31) press(5) wait(25) press(5) ok("in rite ten if missed in nine",rite==10 and due)
hunger=.01 tick() wait(101) press(5) wait(25) press(5) ok("still comes if not eaten",due)
quiet() eaten=rites[10][3]-1 eat() wait(48) ok("note before the end",state=="note" and notes==2) wait(61) press(5) wait(2) ok("then the end",state=="reign",state) wait(91) press(5) wait(21) press(5) wait(25) press(5) ok("again in the next game",due and rite==9)
_i() ok("notes kept",notes==2) for m=1,2 do notes=11 mode=m newgame() rite=9 st=99 press(5) quiet() eat() wait(48) ok("the twelfth",state=="note" and notes==12) _d() nsfx={} wait(61) press(5) ok("the story ends",state=="found") for i=1,200 do tick() _d() end ok("one last beat",nsfx[34]==1) wait(300) ok("back to the title",state=="title") end notes=2 notes=#story rep(9) ok("none when all are found",not due) ok("twelve",#story==12)
w,l,h=0,0,0 for s in all(story) do local n=split(s[1],";") l=max(l,#n) for q in all(n) do w=max(w,#q) end h=max(h,#s[2]) end ok("text fits",w<=29 and l<=6 and h<=31,w.." "..l)
printh("done")
