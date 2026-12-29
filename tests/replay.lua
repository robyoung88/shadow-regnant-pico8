-- playing the last rites again
sv={} srand(5) _i() wait(30) keys={[1]=true} tick() keys={} ok("no replay at first",mode==1) drw.title() press(5) ok("starts at one",rite==1)
function win() while state=="rite" do wait(25) press(5) end nextin=30000 preys={} she.st="prowl" eaten=99 tick() if state=="gift" then _d() wait(31) press(5) end end
for i=1,8 do win() end n=0 for g in all(gifts) do n+=have[g[4]] end ok("eight gifts",rite==9 and n==8,n)
win() ok("still locked",best==9) win() ok("reign",state=="reign" and best==10 and runs==1 and sv[17]==1) wait(91) press(5) ok("title offers replay",state=="title" and mode==2) _d()
for z=1,2 do wait(21) press(5) n=0 for g in all(gifts) do n+=have[g[4]] end ok("replay at nine, no gifts",state=="rite" and rite==9 and n==0 and hunger==100,n) wait(25) press(5) ok("hunts",state=="hunt") hunger=.01 tick() ok("dies",state=="dead") _d() wait(61) press(5) ok("bones first",state=="dead") wait(40) press(5) ok("same rite again",state=="rite" and rite==9) win() n=0 for g in all(gifts) do n+=have[g[4]] end ok("one gift into ten",rite==10 and n==1,n) win() ok("reign again",state=="reign" and runs==z+1) ok("time taken",took>2 and took<60,took) wait(91) press(5) end
sv2=sv _i() ok("after restart",best==10 and mode==1) wait(5) press(1) ok("right",mode==2) press(1) press(1) ok("three ways",mode==3) press(0) press(0) press(0) ok("left",mode==1) wait(21) press(5) n=0 for g in all(gifts) do n+=have[g[4]] end ok("new game is new",rite==1 and n==0)
go_to("title") wait(5) press(1) wait(21) press(5) go_to("title") ok("choice stays",mode==2)
printh("done")
