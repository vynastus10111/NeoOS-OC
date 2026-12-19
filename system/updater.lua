-- NeoOS standalone updater for original OpenComputers
-- Set this to YOUR public GitHub repository raw-files URL.
-- Example: https://raw.githubusercontent.com/myname/NeoOS-OC/main
local BASE_URL = "https://raw.githubusercontent.com/YOUR_USERNAME/NeoOS-OC/main"
local M={}
local MAX_FILE=64*1024
local MAX_MANIFEST=12*1024
local MAX_FILES=40

local function fetch(url,limit)
  local address=component.list("internet")()
  if not address then return nil,"No Internet Card" end
  if not component.invoke(address,"isHttpEnabled") then
    return nil,"HTTP is disabled in OpenComputers config"
  end
  local ok,handle=pcall(component.invoke,address,"request",url)
  if not ok or not handle then return nil,"Cannot request update URL" end
  local result={}
  local size=0
  local success,problem=pcall(function()
    handle:finishConnect()
    local status=handle:response()
    if status~=200 then error("HTTP "..tostring(status)) end
    while true do
      local chunk=handle:read(2048)
      if not chunk then break end
      size=size+#chunk
      if size>limit then error("Update file too large") end
      result[#result+1]=chunk
    end
  end)
  pcall(function() handle:close() end)
  if not success then return nil,tostring(problem) end
  return table.concat(result)
end

local function read(fs,path)
  return fs.read(path)
end
local function validPath(name)
  if not name:match("^[%w_/%-]+%.lua$") or name:find("..",1,true) then return false end
  if name=="init.lua" or name=="system/updater.lua" then return false end
  local prefix=name:match("^([^/]+)/")
  return prefix=="kernel" or prefix=="system" or prefix=="gui" or prefix=="apps"
end
local function save(fs,path,data)
  return fs.write(path,data)
end
local function execute(fs)
  if BASE_URL:find("YOUR_USERNAME",1,true) then
    return "Updater not configured: edit system/updater.lua"
  end
  if not BASE_URL:match("^https://raw%.githubusercontent%.com/[%w_.%-]+/[%w_.%-]+/[%w_./%-]+$") then
    return "Invalid GitHub raw URL"
  end
  local addr=component.list("internet")()
  if not addr then return "Offline: no Internet Card" end
  local manifest,err=fetch(BASE_URL.."/updates/manifest.txt",MAX_MANIFEST)
  if not manifest then return "Update check failed: "..tostring(err) end
  local lines={}
  for line in (manifest.."\n"):gmatch("([^\r\n]*)[\r\n]") do
    if line~="" then lines[#lines+1]=line end
  end
  local remote=tonumber((lines[1] or ""):match("^version=(%d+)$"))
  if not remote or remote>999999 or remote<1 then return "Invalid update manifest" end
  local current=tonumber(read(fs,"/neoos-version.txt")) or 4
  if remote<=current then return "NeoOS up-to-date (build "..current..")" end
  local names={}
  local seen={}
  for i=2,#lines do
    local line=lines[i]
    if not validPath(line) or seen[line] then return "Unsafe update manifest" end
    if not read(fs,"/"..line) then return "Target file missing: "..line end
    names[#names+1]=line;seen[line]=true
  end
  if #names<1 or #names>MAX_FILES then return "Invalid update file count" end
  local staged={}
  for _,name in ipairs(names) do
    local data,downloadError=fetch(BASE_URL.."/"..name,MAX_FILE)
    if not data then return "Update download failed: "..name.." ("..tostring(downloadError)..")" end
    local compiled,compileError=load(data,"="..name,"t",{})
    if not compiled then return "Update syntax error: "..name.." "..tostring(compileError) end
    staged[name]=data
  end
  -- Download everything before changing any installed program files.
  local originals={}
  for _,name in ipairs(names) do originals[name]=read(fs,"/"..name) end
  local changed={}
  for _,name in ipairs(names) do
    local ok,reason=save(fs,"/"..name,staged[name])
    if not ok then
      for i=#changed,1,-1 do
        local p=changed[i]
        if originals[p] then save(fs,"/"..p,originals[p]) end
      end
      return "Install failed: "..name.." ("..tostring(reason)..")"
    end
    changed[#changed+1]=name
  end
  local ok,reason=save(fs,"/neoos-version.txt",tostring(remote))
  if not ok then return "Files updated, version marker failed: "..tostring(reason) end
  return "Updated to build "..remote..". Reboot to activate."
end
function M.check(fs)
  local ok,result=pcall(execute,fs)
  if not ok then return "Updater error: "..tostring(result) end
  return result
end
return M
