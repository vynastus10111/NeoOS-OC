return function(ctx)
 local app={path="/",page=1}
 function app.draw(c,w)
   local bg=0xE4EAF2;local x,y=w.x,w.y
   c.text(x+2,y+2,("Folder: "..app.path):sub(1,w.w-4),0x15202B,bg)
   c.button(x+2,y+3,10,"< Parent",0x366A86)
   local items=ctx.fs.list(app.path)
   local per=math.max(1,w.h-8)
   local pages=math.max(1,math.ceil(#items/per))
   app.page=math.min(app.page,pages)
   for j=1,per do
     local item=items[(app.page-1)*per+j]
     if not item then break end
     c.text(x+2,y+4+j,(""..item):sub(1,w.w-5),0x15202B,bg)
   end
   c.button(x+2,y+w.h-2,10,"< Prev",0x366A86)
   c.button(x+14,y+w.h-2,10,"Next >",0x366A86)
 end
 function app.click(w,x,y)
   if y==w.y+3 then app.path=ctx.fs.parent(app.path);app.page=1;return end
   if y==w.y+w.h-2 then
     if x<w.x+13 then app.page=math.max(1,app.page-1) else app.page=app.page+1 end
     return
   end
   local j=y-(w.y+4)
   local per=math.max(1,w.h-8)
   if j>=1 and j<=per then
     local item=ctx.fs.list(app.path)[(app.page-1)*per+j]
     if item then
       local p=ctx.fs.join(app.path,item:gsub("/$",""))
       if ctx.fs.isdir(p) then app.path=p;app.page=1 else ctx.status("Selected: "..item) end
     end
   end
 end
 return app
end
