srand(4) _i() newgame() st=99 press(5)
pillars={} she.x,she.y=-90,-90
function wd(x,y) quiet() phials={} newweb() p=newprey(7) p.x,p.y=x,y p.path={{x,y+40},{64,115}} add(preys,p) return p end
wd(20,60) SQ(60,60,0) o=phials[1] ok("throws at noise in range",#phials==1 and DQ(o.x,o.y,60,60)<=11 and not p.phial,o and DQ(o.x,o.y,60,60)) SQ(60,60,0) ok("only one each",#phials==1)
wd(10,60) SQ(118,60,0) ok("too far to hear",#phials==0 and p.phial)
mn,mx,sd=999,0,0 for i=1,200 do wd(10,60) SQ(85,60,0) o=phials[1] d=DQ(o.x,o.y,85,60) mn=min(mn,d) mx=max(mx,d) sd=max(sd,abs(o.y-60)) end ok("falls short beyond its range",mn>13 and mx<37,mn.." to "..mx) ok("not straight",sd>5 and sd<=11,sd)
wd(20,60) SQ(60,60,0) ok("goes to look",DQ(p.path[1][1],p.path[1][2],60,60)<1) wait(5) ok("ember",p.r>0 and p.r<15,p.r)
-- the burst
function bang(dx,ps) quiet() phials={} she.st="prowl" pillars=ps or {} newweb() lay(60,50,60,70) lay(10,100,40,100) HQ({x=60,y=59,path={{0,58}}},60,60) o=phials[1] o.x,o.y=60,60 she.x,she.y=60+dx,60 wait(129) h=hunger tick() return h-hunger end
d=bang(50) ok("burst wounds",d>44,d) ok("burns close silk only",#strands==1,#strands) wait(20) ok("gone",#phials==0)
d=bang(-57) ok("nearly out",d>44,d) d=bang(62) ok("out of reach",d<1,d) d=bang(40,{{x=78,y=60,r=7}}) ok("stone protects",d<1,d)
-- warning agrees with the wound
bad=0 for z=1,30 do srand(z) newhunt() quiet() HQ({x=64,y=60,path={{0,58}}},64+rnd(60)-30,60+rnd(60)-30) o=phials[1] o.n=fusen+1 she.x,she.y=-90,-90 stepphial(o) for i=1,60 do x,y=5+rnd(118),5+rnd(106) she.x,she.y=x,y inr=DQ(o.x,o.y,x,y)<blastr and not blocked(o) sh=false for w in all(o.rows) do if w[3]==flr(y) and x>=w[1] and x<=w[2] then sh=true end end ins=false for q in all(pillars) do if DQ(q.x,q.y,x,y)<q.r+1 then ins=true end end if inr!=sh and not ins and abs(DQ(o.x,o.y,x,y)-blastr)>2 then bad+=1 end end end ok("warning shows the danger",bad<30,bad.." of 1800")
-- time to get away: fed at the noise, or missed and the phial fell short
function flee(n,d) quiet() phials={} pillars={} newweb() she.st="prowl" HQ({x=5,y=60,path={{0,58}}},5+d,60) o=phials[1] o.x,o.y=5+min(d,50),60 she.x,she.y=5+d,60 wait(n) keys={[1]=true} wait(131-n) keys={} return 100-hunger end
d=flee(0,50) ok("escape after a miss",d<20,d) d=flee(50,75) ok("fed, fell short: escape",d<20,d) d=flee(65,50) ok("fed, on target, slow: hit",d>44,d)
wd(20,60) q=newprey(7) q.x,q.y=100,100 add(preys,q) SQ(30,60,0) ok("both hear?",true,#phials) quiet() phials={} p=wd(60,60) she.x,she.y=70,60 she.st="prowl" for i=1,20 do she.still=9 tick() end ok("throws at her when seen",#phials==1,she.seen) printh("done")
