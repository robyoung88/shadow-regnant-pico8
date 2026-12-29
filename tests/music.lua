-- the music fades out before the next one starts
_i() ok("quiet at first",nmus==-1) wait(35) ok("then the title",nmus==0) nmus=9 newgame() wait(40) ok("goes on into the rite",nmus==9)
press(5) ok("fades",state=="hunt" and nmus==-1) wait(20) ok("not yet",nmus==-1) wait(20) ok("the hunt",nmus==4) nmus=9 wait(100) ok("only started once",nmus==9)
page=1 go_to("note") ok("fades to a note",nmus==-1) wait(40) ok("note",nmus==0) go_to("hunt") wait(5) go_to("title") wait(40) ok("quick change",nmus==0)
printh("done")
