local M={}
function M.start(env)
 local lib=env.require
 local drivers=lib("kernel.drivers").init()
 local fs=lib("system.filesystem").create(env)
 local settings=lib("system.settings").load(fs)
 local themes=lib("gui.themes")
 local canvas=lib("gui.widgets").new(drivers)
 local processes=lib("kernel.processes").new()
 local wm=lib("gui.windowmanager").new(processes,canvas)
 local desktop=lib("gui.desktop")
 local ev=lib("system.events")
 local menu=false
 local updater=lib("system.updater")
 local status="Welcome to NeoOS! Click icons; drag title bars to move windows."
-- Automatically check at each boot. Missing Internet Card is handled gracefully.
 status=updater.check(fs)
 local ctx={fs=fs,settings=settings,themes=themes,
   status=function(v) status=v end}
 local function open(name)
   local factory=lib("apps."..name:lower())
   wm.open(name,factory(ctx))
 end
 local function draw()
   desktop.draw(canvas,themes[settings.theme],wm,menu,status)
 end
 local dragging=nil
 local items={"Files","Terminal","Calculator","Settings","System","Notes"}
 draw()
 while true do
   local kind,addr,a,b,c=ev.pull(0.5)
   if kind=="touch" then
     local x,y=a,b
     if y==canvas.h and x<=9 then menu=not menu
     elseif menu then
       local row=y-(canvas.h-8)
       if x<=19 and row>=1 and row<=7 then
         if row==7 then computer.shutdown(false) else open(items[row]) end
       end
       menu=false
     else
       local win=wm.hit(x,y)
       if win then
         wm.bringToFront(win.id)
         if y==win.y and x>=win.x+win.w-5 then wm.close(win.id)
         elseif y==win.y then dragging={id=win.id,x=x-win.x,y=y-win.y}
         elseif win.app.click then win.app.click(win,x,y) end
       else
         for i,name in ipairs(items) do
           if x>=2 and x<=16 and y==2+i*2 then open(name) end
         end
       end
     end
     draw()
   elseif kind=="drag" then
     if dragging and wm.focused==dragging.id then
       local win=wm.current()
       if win then
         win.x=math.max(1,math.min(canvas.w-win.w+1,a-dragging.x))
         win.y=math.max(2,math.min(canvas.h-win.h,b-dragging.y))
       end
       draw()
     end
   elseif kind=="drop" then dragging=nil
   elseif kind=="key_down" then
     local char,key=a,b
     if key==1 then menu=false;dragging=nil
     else
       local win=wm.current()
       if win and win.app.key then win.app.key(char,key)
       elseif not win and char>=49 and char<=54 then open(items[char-48]) end
     end
     draw()
   end
 end
end
return M
