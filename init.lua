-- NeoOS-OC 0.4 - standalone entrypoint (no OpenOS required)
local fs = computer.getBootAddress and computer.getBootAddress()
if not fs or not component.invoke(fs, "exists", "/kernel/kernel.lua") then
  for address in component.list("filesystem") do
    if component.invoke(address, "exists", "/kernel/kernel.lua") then fs=address; break end
  end
end
assert(fs, "NeoOS boot drive not found")
local function readFile(path)
  local handle, err = component.invoke(fs, "open", path, "r")
  if not handle then return nil, err end
  local chunks={}
  while true do
    local chunk=component.invoke(fs,"read",handle,2048)
    if not chunk then break end
    chunks[#chunks+1]=chunk
  end
  component.invoke(fs,"close",handle)
  return table.concat(chunks)
end
local cache={}
local function neoRequire(name)
  if cache[name] then return cache[name] end
  local path="/"..name:gsub("%.","/")..".lua"
  local source,err=readFile(path)
  assert(source, "NeoOS missing "..path..": "..tostring(err))
  local fn,syntax=load(source,"="..path,"t",_G)
  assert(fn,syntax)
  local result=fn()
  cache[name]=result or true
  return cache[name]
end
local env={fsAddress=fs,readFile=readFile,require=neoRequire}
neoRequire("kernel.kernel").start(env)
