return function(ctx)
 local app={input="",output="Type help for commands"}
 function app.draw(c,w)
   local bg=0xE4EAF2;local x,y=w.x,w.y
   c.text(x+2,y+2,"NeoOS native shell",0x172536,bg)
   c.text(x+2,y+4,("neo> "..app.input):sub(1,w.w-4),0x172536,bg)
   c.text(x+2,y+6,app.output:sub(1,w.w-4),0x172536,bg)
   c.text(x+2,y+8,"help | ls | pwd | info | clear",0x172536,bg)
 end
 function app.key(ch,key)
   if key==14 then app.input=app.input:sub(1,-2)
   elseif key==28 then
     local cmd=app.input
     if cmd=="help" then app.output="help ls pwd info clear reboot shutdown"
     elseif cmd=="ls" then app.output=table.concat(ctx.fs.list("/")," ")
     elseif cmd=="pwd" then app.output="/"
     elseif cmd=="info" then app.output="NeoOS 0.4 standalone"
     elseif cmd=="clear" then app.output=""
     elseif cmd=="reboot" then computer.shutdown(true)
     elseif cmd=="shutdown" then computer.shutdown(false)
     else app.output="Unknown: "..cmd end
     app.input=""
   elseif ch>=32 and ch<=126 and #app.input<38 then app.input=app.input..string.char(ch) end
 end
 return app
end
