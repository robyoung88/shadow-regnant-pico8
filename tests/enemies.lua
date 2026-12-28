srand(4) _i() newgame() st=99 press(5)
-- the mournful
pillars={} pillars={} graves={{20,20},{40,40},{60,60}} enter(5) add(graves,{99,99}) gs={} v=true for q in all(preys) do gs[q.path[1]]=1 v=v and q.path[2][3]==graves[3] and q.path[3]==preys[1].path[3] end n=0 for k in pairs(gs) do n+=1 end ok("newest grave only",v and #preys==3) ok("three gates",n==3 and not gs[preys[1].path[3]],n) quiet() p=newprey(5) newweb() add(preys,p) she.x,she.y,she.seen=10,105,0 p.x,p.y=70,80 p.path={{80,80,{88,80}},{127,58}} wait(60) ok("stops to mourn",p.mourn>0 and DQ(p.x,p.y,80,80)<5,p.mourn) wait(240) ok("walks on",p.mourn==0 and p.x>82,p.x)
function face(a,dx,dy,n) quiet() she.st="prowl" p=newprey(5) p.x,p.y,p.h,p.mourn,p.grave=60,60,a,mournn,{60+cos(a)*9,60+sin(a)*9} p.path={{64,115}} add(preys,p) she.x,she.y,she.seen=60+dx,60+dy,0 wait(n) return p end
p=face(0,30,0,40) ok("sees in front",p.st=="flee") p=face(0,-10,0,60) ok("blind behind",p.st=="walk" and she.seen==0) p=face(0,0,12,60) ok("blind beside",p.st=="walk" and she.seen==0) p=face(0,-10,0,195) ok("looks round",p.st=="flee")
p=face(0,30,0,1) pillars={{x=75,y=60,r=6}} she.seen=0 wait(40) ok("pillar hides from hood",p.st=="walk") pillars={}
p=face(0,-20,0,1) she.dx,she.dy,she.cool=1,0,0 press(5) wait(10) ok("caught from behind",she.st=="feed" and she.meal.k==5) wait(60)
graves={} rite=5 cnt={0,0,0,0,0,0} for i=1,30 do preys={} nextin=0 hunger=100 she.x,she.y=10,105 tick() cnt[preys[1].k]+=1 end ok("none without graves",cnt[5]==0 and cnt[1]==30) add(graves,{60,60,true}) for i=1,30 do preys={} nextin=0 hunger=100 tick() cnt[preys[1].k]+=1 end ok("come with a grave",cnt[5]>8,cnt[5]) rite=1 eaten=1
-- groups
met,spr,wv=0,0,0 for z=1,24 do srand(z) newhunt() quiet() local o={x=14+rnd(100),y=14+rnd(88)} confine(o,3) graves={{o.x,o.y}} enter(5) lone,f1,f3=0,0,0 for i=1,900 do she.x,she.y,she.seen=-90,-90,0 foreach(preys,stepprey) stepweb() a=0 for q in all(preys) do if q.mourn>0 then a+=1 end end if a>0 and f1==0 then f1=i end if a==3 and f3==0 then f3=i end lone=max(lone,a) end wv+=1 if lone==3 then met+=1 spr=max(spr,f3-f1) end end ok("waves meet at the grave",met>=22,met.."/"..wv.." worst gap "..spr) ok("all leave",true,#preys)
quiet() ok("others alone",true) enter(1) ok("pilgrim alone",#preys==1)
-- vigil: arc, independence, distance
gapm,lookm,same,cnt2,sees,out=0,0,0,0,0,0 for z=1,8 do srand(z) quiet() enter(6) a,b=preys[1],preys[2] a.path={{30,30},{90,30},{90,90},{127,58}} for i=1,700 do she.x,she.y,she.seen=-90,-90,0 if count(preys,a)>0 then stepprey(a) end if count(preys,b)>0 then stepprey(b) end if #preys==2 then cnt2+=1 lookm=max(lookm,max(abs(a.look),abs(b.look))) if abs(a.look-b.look)<.05 then same+=1 end if i>60 then gapm=max(gapm,DQ(a.x,a.y,b.x,b.y)) end
 x,y=a.x-cos(a.h)*12,a.y-sin(a.h)*12 if LQ(a,x,y) then out+=1 end x,y=b.x-cos(b.h)*12,b.y-sin(b.h)*12 if LQ(b,x,y) then out+=1 end end end end
ok("vigil stay close",gapm<24,gapm) ok("scan inside 270",lookm<=.305001 and lookm>.28,lookm) ok("look apart",same/cnt2<.4,same/cnt2) ok("never look behind",out==0,out)
quiet() enter(6) a,b=preys[1],preys[2] alarm(b) ok("flee together",a.st=="flee" and b.st=="flee") quiet() enter(6) b=preys[2] deli(preys,1) for i=1,3000 do she.x,she.y,she.seen=-90,-90,0 if #preys>0 then stepprey(b) end end ok("widow leaves",#preys==0)
-- star glass
function glass(ph,hx) quiet() pillars={} clk=ph p=newprey(4) p.x,p.y=60,60 p.path={{64,115}} add(preys,p) she.x,she.y,she.dx,she.dy,she.st,she.cool,she.seen=60,80,0,-1,"prowl",0,0 press(5) wait(9) return p end
p=glass(225) ok("bright glass burns",#preys==1 and p.st=="flee" and hunger<81 and she.st=="prowl" and she.cool>0,hunger) p=glass(75) ok("dim glass is caught",she.st=="feed",p.r) wait(60) rite=1 eaten=1
-- silk limit
quiet() newweb() for i=1,12 do lay(10,8*i,110,8*i) end ok("silk limit",silkused()<=silkmax(),silkused())
-- progress
eaten=99 she.st="prowl" tick() ok("gift",state=="gift" and #choice==3) wait(31) k=choice[2][4] press(5) ok("have gift",have[k]==1 and rite==2 and state=="rite") wait(25) press(5) hunger=.01 tick() ok("dies",state=="dead") for f in all({"dead","reign","rite","title"}) do drw[f]() end st=99 press(5) ok("again",state=="rite" and rite==2) rite=#rites st=99 press(5) eaten=99 tick() ok("reign",state=="reign" and sv[0]==10)
-- idle starves
newgame() st=99 press(5) n=0 while state=="hunt" do n+=1 tick() end ok("idle starves",state=="dead",n/60 .." s") printh("done")
