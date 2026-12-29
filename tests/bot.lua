-- a simple hunter plays the last rites for 8 minutes with NOTES notes: it goes to the edge
-- of a light and strikes. for the unseen it needs the web
srand(SEED) tries,frames,maxp,inv,wins,got,lost=0,0,0,0,0,0,0 sv[0]=10 sv[16]=NOTES _i() mode=2
while frames<30000 do
 frames+=1 keys={}
 if state=="hunt" then
  local s=she maxp=max(maxp,#pulses)
  if s.x<4 or s.x>124 or s.y<4 or s.y>112 or #strands>60 then inv+=1 end
  local b,bd=nil,999
  for p in all(preys) do local d=DQ(p.x,p.y,s.x,s.y)
   if (p.k!=3 or p.on and s.felt) and not bright(p) and d<bd then b,bd=p,d end end
  if b then tx,ty=b.x,b.y memo=b.k==3 and 40 or 0 elseif (memo or 0)>0 then memo-=1 bd=DQ(tx,ty,s.x,s.y) end
  if (b or (memo or 0)>0) and s.st=="prowl" then
   local dx,dy=tx-s.x,ty-s.y
   if bd<range()+(b and b.k==3 and 2 or 6) and s.cool==0 and (abs(s.dx*dx+s.dy*dy)>bd*.9) and frames%2==0 then keys[5]=true
   elseif bd<30 and s.cool>0 then keys[dx>0 and 0 or 1]=true
   else if abs(dx)>4 then keys[dx>0 and 1 or 0]=true end if abs(dy)>4 then keys[dy>0 and 3 or 2]=true end end
  elseif s.st=="prowl" and DQ(s.x,s.y,64,64)>8 then keys[s.x<60 and 1 or s.x>68 and 0 or 9]=true keys[s.y<60 and 3 or s.y>68 and 2 or 9]=true end
 elseif st%35==34 then
  if state=="dead" then if st>60 then tries+=1 keys[5]=true end
  else if state=="rite" then end keys[5]=true end
 end
 local o,h=state,nil for p in all(preys) do if p.k==8 then h=p end end
 tick()
 if state!=o and state=="reign" then wins+=1 end
 if state!=o and state=="note" then got+=1 end
 if h and count(preys,h)==0 and she.meal!=h then lost+=1 end
 notes=NOTES
end
printh("-- notes "..notes..": won "..wins..", died "..tries..", carriers caught "..got..", lost "..lost) printh("done")
