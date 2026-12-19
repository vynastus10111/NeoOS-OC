return function(ctx)
 local app={input="",result="Enter e.g. 12*4"}
 function app.draw(c,w)
   c.text(w.x+2,w.y+2,"Calculator",0x172536,0xE4EAF2)
   c.text(w.x+2,w.y+4,("calc> "..app.input):sub(1,w.w-4),0x172536,0xE4EAF2)
   c.text(w.x+2,w.y+6,app.result:sub(1,w.w-4),0x172536,0xE4EAF2)
 end
 function app.key(ch,key)
   if key==14 then app.input=app.input:sub(1,-2)
   elseif key==28 then
     local a,op,b=app.input:match("^%s*([%d%.]+)%s*([%+%-%*/])%s*([%d%.]+)%s*$")
     a,b=tonumber(a),tonumber(b)
     if not a or not b then app.result="Invalid expression"
     elseif op=="+" then app.result=tostring(a+b)
     elseif op=="-" then app.result=tostring(a-b)
     elseif op=="*" then app.result=tostring(a*b)
     elseif b==0 then app.result="Cannot divide by zero"
     else app.result=tostring(a/b) end
     app.input=""
   elseif ch>=32 and ch<=126 and #app.input<25 then app.input=app.input..string.char(ch) end
 end
 return app
end
