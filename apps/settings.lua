return function(ctx)
 local app={}
 function app.draw(c,w)
   c.text(w.x+2,w.y+2,"Color themes (saved to disk):",0x172536,0xE4EAF2)
   for i,t in ipairs(ctx.themes) do
     c.button(w.x+2,w.y+3+i,20,(ctx.settings.theme==i and "* " or "  ")..i.." "..t.name,t.accent)
   end
 end
 function app.click(w,x,y)
   local i=y-(w.y+3)
   if ctx.themes[i] then
     ctx.settings.theme=i
     local ok,err=ctx.settings.save()
     ctx.status(ok and "Theme saved" or ("Theme changed (save failed: "..tostring(err)..")"))
   end
 end
 function app.key(ch)
   local i=ch-48
   if ctx.themes[i] then
     ctx.settings.theme=i;ctx.settings.save();ctx.status("Theme saved")
   end
 end
 return app
end
