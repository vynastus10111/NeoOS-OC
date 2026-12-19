return function(ctx)
 local app={}
 function app.draw(c,w)
   local bg=0xE4EAF2;local x,y=w.x,w.y
   c.text(x+2,y+2,"NeoOS v0.4 - independent OS",0x172536,bg)
   c.text(x+2,y+4,"Free: "..math.floor(computer.freeMemory()/1024).." KB",0x172536,bg)
   c.text(x+2,y+5,"Total: "..math.floor(computer.totalMemory()/1024).." KB",0x172536,bg)
   c.text(x+2,y+6,"Uptime: "..math.floor(computer.uptime()).." s",0x172536,bg)
   c.text(x+2,y+8,"OpenOS is not loaded.",0x172536,bg)
 end
 return app
end
