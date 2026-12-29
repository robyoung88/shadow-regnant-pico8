-- the screens outside a hunt. every pg() is one picture
srand(8) clk=120 _i() st=30 pg() best=10 mode=3 pg() mode=1 newgame() st=140 pg() mode=2 rite=9 notes=9 go_to("rite") st=140 pg()
offer() st=60 choice={gifts[1],gifts[3],gifts[4]} pg() go_to("dead") st=110 pg() runs,notes,noted,took=3,4,true,760 go_to("reign") st=100 pg()
mode=2 for n in all({1,12}) do notes=n page=n go_to("note") st=99 pg() end go_to("found") for n in all({60,150}) do st=n pg() end mode=3 notes=6 page=6 go_to("note") pg()
printh("done")
