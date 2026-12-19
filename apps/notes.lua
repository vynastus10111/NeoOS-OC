return function(ctx)
 local app={input="",message="Type one line, Enter saves"}
 function app.draw(c,w)
   local bg=0xE4EAF2;local x,y=w.x,w.y
   c.text(x+2,y+2,"Saved note:",0x172536,bg)
   c.text(x+2,y+3,((ctx.fs.read("/notes.txt") or "(empty)")):sub(1,w.w-4),0x172536,bg)
   c.text(x+2,y+5,("New: "..app.input):sub(1,w.w-4),0x172536,bg)
   c.text(x+2,y+7,app.message:sub(1,w.w-4),0x172536,bg)
 end
 function app.key(ch,key)
   if key==14 then app.input=app.input:sub(1,-2)
   elseif key==28 then
     local ok,err=ctx.fs.write("/notes.txt",app.input)
     app.message=ok and "Saved!" or ("Error: "..tostring(err))
     app.input=""
   elseif ch>=32 and ch<=126 and #app.input<60 then app.input=app.input..string.char(ch) end
 end
 return app
end
