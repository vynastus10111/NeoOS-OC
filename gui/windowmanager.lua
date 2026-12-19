local M={}
function M.new(processes,canvas)
 local wm={windows={},focused=nil}
 function wm.open(name,app)
   for _,w in ipairs(wm.windows) do
     if w.name==name then wm.focused=w.id; wm.bringToFront(w.id); return end
   end
   local n=#wm.windows
   local object={id=processes.start(name),name=name,app=app,
     x=math.min(20+n*3,canvas.w-29),y=3+n%3*2,
     w=math.min(45,canvas.w-21),h=math.min(17,canvas.h-7)}
   object.y=math.min(object.y,canvas.h-object.h)
   table.insert(wm.windows,object);wm.focused=object.id
 end
 function wm.bringToFront(id)
   for i,w in ipairs(wm.windows) do
     if w.id==id then table.remove(wm.windows,i);table.insert(wm.windows,w);wm.focused=id;return end
   end
 end
 function wm.close(id)
   for i,w in ipairs(wm.windows) do
     if w.id==id then
       table.remove(wm.windows,i);processes.stop(id)
       wm.focused=wm.windows[#wm.windows] and wm.windows[#wm.windows].id or nil
       return
     end
   end
 end
 function wm.hit(x,y)
   for i=#wm.windows,1,-1 do
     local w=wm.windows[i]
     if x>=w.x and x<w.x+w.w and y>=w.y and y<w.y+w.h then return w end
   end
 end
 function wm.current()
   for _,w in ipairs(wm.windows) do if w.id==wm.focused then return w end end
 end
 function wm.draw(theme)
   for _,w in ipairs(wm.windows) do
     canvas.fill(w.x,w.y,w.w,w.h,0xE4EAF2)
     canvas.fill(w.x,w.y,w.w,1,theme.accent)
     canvas.text(w.x+2,w.y,w.name,0xFFFFFF,theme.accent)
     canvas.text(w.x+w.w-4,w.y,"[X]",0xFFFFFF,theme.accent)
     w.app.draw(canvas,w)
   end
 end
 return wm
end
return M
