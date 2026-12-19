local M={}
function M.draw(canvas,theme,wm,menu,status)
 canvas.fill(1,1,canvas.w,canvas.h,theme.wall)
 canvas.fill(1,1,canvas.w,2,theme.bar)
 canvas.text(3,1,"NeoOS 0.4  |  Standalone Desktop",0xFFFFFF,theme.bar)
 local names={"Files","Terminal","Calculator","Settings","System","Notes"}
 for i,name in ipairs(names) do
   canvas.button(2,2+i*2,15,"["..i.."] "..name,theme.accent)
 end
 canvas.text(2,canvas.h-2,status:sub(1,canvas.w-4),0xFFFFFF,theme.wall)
 canvas.fill(1,canvas.h,canvas.w,1,theme.bar)
 canvas.button(1,canvas.h,9,"START",theme.accent)
 canvas.text(12,canvas.h,"Windows: "..#wm.windows,0xFFFFFF,theme.bar)
 wm.draw(theme)
 if menu then
   local top=canvas.h-8
   canvas.fill(1,top,19,8,theme.bar)
   canvas.text(2,top,"NeoOS Menu",0xFFFFFF,theme.bar)
   for i,name in ipairs({"Files","Terminal","Calculator","Settings","System","Notes","Shutdown"}) do
     canvas.text(2,top+i,name,0xFFFFFF,theme.bar)
   end
 end
end
return M
