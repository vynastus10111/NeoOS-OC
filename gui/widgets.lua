local M={}
function M.new(drivers)
 local g=drivers.gpu;local W,H=drivers.w,drivers.h
 local canvas={w=W,h=H}
 function canvas.fill(x,y,w,h,bg)
   if x<1 or y<1 or w<1 or h<1 or x>W or y>H then return end
   component.invoke(g,"setBackground",bg)
   component.invoke(g,"fill",x,y,math.min(w,W-x+1),math.min(h,H-y+1)," ")
 end
 function canvas.text(x,y,s,fg,bg)
   if x<1 or y<1 or x>W or y>H then return end
   component.invoke(g,"setBackground",bg)
   component.invoke(g,"setForeground",fg)
   component.invoke(g,"set",x,y,tostring(s):sub(1,W-x+1))
 end
 function canvas.button(x,y,w,s,bg)
   canvas.fill(x,y,w,1,bg)
   canvas.text(x+1,y,s,0xFFFFFF,bg)
 end
 return canvas
end
return M
