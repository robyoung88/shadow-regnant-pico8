
srand(3) sv[0]=10 _i()
function at(n) mode=2 newgame() notes=n go_to("rite") wait(25) press(5) preys,nextin={},30000 pillars={} hunger=50 pulses={} end
function light(k) preys={newprey(k)} preys[1].x,preys[1].y,preys[1].path=60,60,{{64,115}} she.x,she.y=5,110 tick() return preys[1].r end
function near(a,b) return abs(a-b)<1.2 end
function saw(k) preys={} for i=1,30 do she.seen=0 end local p=newprey(k) p.x,p.y,p.path=60,60,{{61,61}} p.a,p.h,p.r=.75,.75,60 she.x,she.y,she.seen,she.st=60,70,0,"prowl" watch(p) return she.seen end
function meal() hunger=20 she.st,she.meal="feed",newprey(1) swallow() return hunger-20 end
b=notice f=kinds[1][3]
for c in all{{0,0},{2,0},{3,1},{5,1},{6,2},{8,2},{9,3},{11,3},{12,0}} do
 local n,w=c[1],c[2] at(n) ok("notes "..n,woe==w,woe)
 ok(" light",near(light(1),25*(w>0 and 1.15 or 1)) and near(light(8),42) and light(3)==0,light(1)) ok(" seen",abs(saw(1)-b*(w>1 and 1.5 or 1))<.001 and abs(saw(8)-b*2)<.001,saw(1)) ok(" meal",abs(meal()-f*(w>2 and .6 or 1))<.01,meal())
end
at(5) ok("before the sixth",woe==1) she.st,she.meal="feed",newprey(8) she.tm=1 preys={} tick() ok("at once with the note",state=="note" and notes==6 and woe==2,woe) wait(61) press(5) ok("back",state=="hunt" and woe==2)
notes=11 mode=1 newgame() ok("never in a full game",woe==0) mode=2 go_to("title") mode=1 press(9) newgame() ok("nor after a replay",woe==0)
printh("done")
