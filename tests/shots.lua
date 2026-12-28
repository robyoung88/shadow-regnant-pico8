-- the screens outside a hunt. every pg() is one picture
srand(8) clk=120 _i() st=30 pg() best=10 mode=3 pg() mode=1 newgame() st=140 pg() mode=2 rite=9 notes=9 go_to("rite") st=140 pg()
offer() st=60 choice={gifts[1],gifts[3],gifts[4]} pg() go_to("dead") st=70 pg() total=33 go_to("reign") st=100 pg()
mode=2 for n in all({1,6}) do notes=n page=n go_to("note") st=99 pg() end mode=3 page=7 pg()
printh("done")
