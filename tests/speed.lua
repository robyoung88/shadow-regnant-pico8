-- update and draw together must stay under half of a 30 fps frame, for 60 fps
srand(8) sv[0]=10 _i() mode=2 newgame() notes=9 go_to("rite") st=99 press(5)
top=0 function measure() flip() local a=stat(1) _u() _d() local e=stat(1) if e>a then top=max(top,e-a) end end
for v=1,6 do preys={} phials={} graves={{64,60}} enter(8) enter(({5,6,7,4,9,7})[v]) if v>4 then enter(({9,9,9,9,4,6})[v]) end
 top=0 for i=1,200 do hunger=100 nextin=9999 for p in all(preys) do p.x=mid(12,p.x,116) p.y=mid(12,p.y,104) if #p.path<2 then add(p.path,{20+rnd(88),20+rnd(76)},1) end end she.seen=0 if state!="hunt" then go_to("hunt") end tick() if i%5==0 then measure() end end
 ok("crowd "..v,top<.5,top) end
mode=1 newgame() rite=6 newhunt() pillars[1].x,pillars[1].y=34,30
hunger=70 she.x,she.y,she.dx,she.dy=64,84,0,-1 lay(64,84,64,60) lay(20,96,64,84) lay(64,84,110,96)
function put(k,x,y,path) local p=newprey(k) p.x,p.y,p.path=x,y,path add(preys,p) end
put(1,48,34,{{60,60},{0,58}}) put(4,100,60,{{90,20},{0,58}}) put(3,30,85,{{34,110},{0,58}}) put(1,30,40,{{40,60},{34,110},{0,58}}) nextin=9999
top=0 for i=1,240 do hunger=100 tick() if i%8==0 then measure() end end ok("busy web",top<.5,top)
printh("done")
