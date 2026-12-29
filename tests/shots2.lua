-- the hunt. every pg() is one picture
srand(8) sv[0]=10 _i() mode=2 newgame() st=99 press(5) quiet() hunger=70 c=newprey(8) add(preys,c) c.x,c.y=60,50 c.path={{100,55},{127,58}} p=newprey(4) add(preys,p) p.x,p.y=18,90 p.path={{64,100}} she.x,she.y=30,55 tick() pg()
preys={} mode=1 newgame() st=99 press(5) quiet() graves={{90,40},{58,60}} she.x,she.y=40,80 enter(5) wait(170) pg() preys={} enter(6) enter(7) wait(60) pg()
hunger=.01 tick() for i=1,9 do tick() end pg() printh("done")
