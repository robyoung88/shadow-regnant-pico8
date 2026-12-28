-- nobody walks around a pillar forever. FROM and TO are caverns
_i() newgame() stuck=0 worst=0 n=0
for c=FROM,TO do srand(c) newhunt() newweb() she.x,she.y,she.st=-90,-90,"feed"
 for k=1,#kinds do if k!=2 then for z=1,3 do preys={} srand(c*50+k*7+z) p=newprey(k) add(preys,p) f=0 n+=1
  while #preys>0 and f<3500 do f+=1 stepprey(p) end
  worst=max(worst,f) if f>=3500 then stuck+=1 end
 end end end end
ok("nobody is stuck",stuck==0,n.." walkers, "..stuck.." stuck, longest "..worst) printh("done")
