srand(4) _i() ok("title",state=="title") wait(25) press(5) ok("rite",state=="rite") wait(25) press(5) ok("hunt",state=="hunt") ok("web to start",#strands==8 and #nodes==5 and silkused()<silkmax(),#strands..","..#nodes.." silk "..silkused())
function quiet() preys,nextin={},30000 hunger=100 pulses={} end
quiet() c=nodes[1].comp for n in all(nodes) do if n.comp!=c then bad=true end end ok("web joined",not bad)
she.x,she.y=40,100 pillars={} press(4) ok("spinning",she.spin!=nil) keys={[1]=true} wait(40) keys={} n=#strands press(4) ok("line laid",#strands==n+1 and she.spin==nil,strands[#strands].len) ok("separate piece",strands[#strands].a.comp!=strands[1].a.comp)
-- tie into the middle of a strand
newweb() lay(20,50,100,50) lay(60,50,60,100) ok("split",#strands==3 and #nodes==4,#strands) c=nodes[1].comp for n in all(nodes) do if n.comp!=c then bad=true end end ok("joined after split",not bad)
-- wave reaches her foot
she.x,she.y=60,95 she.still=0 wait(20) ok("feels web",she.felt==strands[1].a.comp,she.felt) pluck(strands[1],2,1) g=0 for i=1,90 do tick() for f in all(she.feet) do g=max(g,f.glow) end end ok("foot glows",g>10,g) wait(400) ok("wave dies",#pulses==0,#pulses)
keys={[2]=true} wait(5) ok("no feeling when walking",she.felt==nil) keys={} have.tremor=1 keys={[3]=true} wait(3) ok("tremor",she.felt!=nil) keys={} have.tremor=0
-- unseen crossing makes waves
quiet() p=newprey(3) p.x,p.y=30,44 p.path={{30,70},{30,120}} add(preys,p) she.x,she.y=60,95 m=0 for i=1,200 do tick() m=max(m,#pulses) end ok("unseen shakes web",m>=2 and (nsfx[2] or 0)+(nsfx[3] or 0)>0,m) ok("no light",p.r==0 and she.seen==0)
-- blade cuts
quiet() n=#strands p=newprey(2) p.x,p.y=85,45 p.path={{85,56},{85,110}} add(preys,p) wait(200) ok("blade cuts",#strands==n-1,#strands)
-- seen, flee
quiet() newweb() p=newprey(1) p.x,p.y=60,60 p.path={{100,60},{64,115}} add(preys,p) she.x,she.y=66,72 wait(40) ok("seen and flees",p.st=="flee",she.seen) wait(300) ok("escaped",#preys==0)
-- hidden outside light and behind pillar
p=newprey(1) p.x,p.y=60,60 p.path={{110,58},{127,58}} add(preys,p) she.x,she.y=60,90 she.still=0 she.seen=0 wait(30) ok("dark is safe",she.seen==0 and p.st=="walk") p.x,p.y=60,60 pillars={{x=60,y=72,r=6}} she.x,she.y=60,83 wait(20) ok("pillar hides",she.seen==0 and DQ(p.x,p.y,she.x,she.y)<p.r,p.r) pillars={}
-- strike from the edge
quiet() p=newprey(1) p.x,p.y=60,60 p.path={{64,58},{64,115}} add(preys,p) she.x,she.y,she.dx,she.dy=60,83,0,-1 hunger=50 press(5) wait(10) ok("caught",she.st=="feed" and #preys==0) wait(60) ok("fed",eaten==1 and hunger>74,hunger)
-- strike unseen
p=newprey(3) p.x,p.y=60,60 p.path={{60,70},{64,115}} add(preys,p) she.x,she.y,she.dx,she.dy=60,80,0,-1 she.cool=0 press(5) wait(9) ok("caught unseen",she.st=="feed" and she.meal.k==3) wait(60)
-- blade fights, miss is loud
quiet() she.x,she.y=20,20 wait(60) p=newprey(2) p.x,p.y=32,20 p.path={{100,20},{127,58}} add(preys,p) wait(70) ok("blade hurts",hunger<90 and nsfx[9]>0,hunger)
quiet() she.cool=0 she.x,she.y,she.dx,she.dy=60,60,1,0 p=newprey(1) p.x,p.y=70,88 p.path={{70,110},{64,115}} add(preys,p) press(5) wait(12) ok("miss scares",p.st=="flee" and she.cool>0)
quiet() ok("grave where caught",#graves==2 and graves[1][1]>50 and graves[1][1]<70,#graves)
printh("done")
