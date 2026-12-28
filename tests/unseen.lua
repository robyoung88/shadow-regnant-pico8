srand(4) _i() newgame() st=99 press(5)
function sc(d) quiet() phials={} pillars={} newweb() she=newshe() she.x,she.y=60,60 u=newprey(3) u.x,u.y=60+d,60 b=newprey(2) b.x,b.y=10,10 add(preys,u) add(preys,b) end
-- hold everybody in place, she walks on the spot
function hold(n,walk) for i=1,n do she.x,she.y=60,60 u.x,u.y=60+D,60 u.path,b.path={{60+D,110}},{{10,110}} keys={[i%2]=walk} tick() end keys={} end
D=30 sc(D) hold(20,true) ok("eye opens first",she.pale>.4 and b.st=="walk",she.pale) hold(25,true) ok("betrayed",b.st=="hunt" and she.seen==0) x=b.x hold(60,true) ok("comes to her",DQ(b.x,b.y,60,60)<25,DQ(b.x,b.y,60,60))
sc(D) hold(60,false) ok("still: seen too",b.st=="hunt") D=45 sc(D) hold(60,true) ok("too far",b.st=="walk") D=30 sc(D) pillars={{x=76,y=60,r=6}} hold(60,true) ok("stone hides",b.st=="walk") 
sc(D) hold(45,true) pillars={{x=76,y=60,r=6}} for i=1,120 do b.x,b.y=10,10 hold(1,false) end ok("blade gives up behind stone",b.st=="walk" and she.pale==0,b.st)
sc(D) hold(45,true) del(preys,u) b.x,b.y=10,10 for i=1,95 do she.x,she.y=60,60 b.x,b.y=10,10 keys={[i%2]=true} tick() end keys={} ok("dead watcher: blade gives up",b.st!="hunt",b.st)
sc(D) w=newprey(7) w.x,w.y=100,100 add(preys,w) hold(45,true) ok("wielder is told",#phials==1 and not w.phial)
-- one hit by a blade, not one each frame
sc(D) hold(45,true) hunger=100 b.x,b.y=62,64 hold(30,true) ok("one wound",hunger>78,hunger)
preys={} enter(9) ok("watcher and blade",#preys==2 and preys[1].k==2 and preys[2].k==3) printh("done")
