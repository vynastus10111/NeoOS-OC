-- NeoOS standalone updater for Minecraft OpenComputers 1.12.2
-- Automatically checks the manifest FILE hosted in Liam's GitHub repository.
local MANIFEST_URL = "https://raw.githubusercontent.com/vynastus10111/NeoOS-OC/main/updates/manifest.txt"
local M = {}
local MAX_MANIFEST, MAX_FILE, MAX_FILES = 12000, 65536, 40
local NETWORK_TIMEOUT = 15

-- Component requests are asynchronous. A pending connection returns false
-- from finishConnect() and a pending body read can return an empty string.
local function fetch(url, limit)
  local address = component.list("internet")()
  if not address then return nil, "No Internet Card" end
  local enabled, http = pcall(component.invoke, address, "isHttpEnabled")
  if not enabled or not http then return nil, "HTTP not enabled" end

  local ok, request, why = pcall(component.invoke, address, "request", url)
  if not ok then return nil, tostring(request) end
  if not request then return nil, tostring(why or "Request failed") end

  local function close()
    pcall(function() request:close() end)
  end

  local success, content = pcall(function()
    local deadline = computer.uptime() + NETWORK_TIMEOUT
    while not request:finishConnect() do
      if computer.uptime() >= deadline then error("Connection timed out") end
      computer.pullSignal(0.05)
    end

    local status = request:response()
    if not status then error("No HTTP response received") end
    if status ~= 200 then error("HTTP status " .. tostring(status)) end

    local parts, size = {}, 0
    deadline = computer.uptime() + NETWORK_TIMEOUT
    while true do
      local chunk = request:read(2048)
      if chunk == nil then break end
      if #chunk == 0 then
        if computer.uptime() >= deadline then error("Download timed out") end
        computer.pullSignal(0.05)
      else
        size = size + #chunk
        if size > limit then error("File exceeds size limit") end
        parts[#parts + 1] = chunk
        deadline = computer.uptime() + NETWORK_TIMEOUT
      end
    end
    return table.concat(parts)
  end)
  close()
  if not success then return nil, tostring(content) end
  return content
end

local function safePath(path)
  if type(path) ~= "string" then return false end
  if path:find("..", 1, true) or not path:match("^[%w_/%-]+%.lua$") then
    return false
  end
  if path == "init.lua" or path == "system/updater.lua" then return false end
  local folder = path:match("^([^/]+)/")
  return folder == "apps" or folder == "kernel" or
         folder == "gui" or folder == "system"
end

local function run(fs)
  if not component.list("internet")() then return "NeoOS: Offline, no Internet Card" end
  local manifest, problem = fetch(MANIFEST_URL, MAX_MANIFEST)
  if not manifest then return "NeoOS update check failed: " .. tostring(problem) end

  local lines = {}
  for line in (manifest .. "\n"):gmatch("([^\r\n]*)[\r\n]") do
    if line ~= "" then lines[#lines + 1] = line end
  end
  local remote = tonumber((lines[1] or ""):match("^version=(%d+)$"))
  if not remote or remote < 1 or remote > 999999 then
    return "NeoOS: Invalid update manifest"
  end
  local current = tonumber(fs.read("/neoos-version.txt")) or 4
  if remote <= current then return "NeoOS: Up to date (build " .. current .. ")" end

  local root = MANIFEST_URL:match("^(.*)/updates/manifest%.txt$")
  if not root then return "NeoOS: Invalid manifest file URL" end
  local names, seen = {}, {}
  for i = 2, #lines do
    local name = lines[i]
    if not safePath(name) or seen[name] then return "NeoOS: Unsafe update file" end
    if not fs.read("/" .. name) then return "NeoOS: Missing file " .. name end
    names[#names + 1], seen[name] = name, true
  end
  if #names == 0 or #names > MAX_FILES then return "NeoOS: Invalid file count" end

  local downloaded, backups = {}, {}
  for _, name in ipairs(names) do
    local code, err = fetch(root .. "/" .. name, MAX_FILE)
    if not code then return "NeoOS download failed: " .. name .. " " .. tostring(err) end
    local fn, syntax = load(code, "=" .. name, "t", {})
    if not fn then return "NeoOS syntax error: " .. name .. " " .. tostring(syntax) end
    downloaded[name] = code
    backups[name] = fs.read("/" .. name)
  end

  local changed = {}
  for _, name in ipairs(names) do
    local ok, err = fs.write("/" .. name, downloaded[name])
    if not ok then
      if backups[name] then fs.write("/" .. name, backups[name]) end
      for i = #changed, 1, -1 do
        local old = changed[i]
        fs.write("/" .. old, backups[old])
      end
      return "NeoOS install failed: " .. name .. " " .. tostring(err)
    end
    changed[#changed + 1] = name
  end

  local ok, why = fs.write("/neoos-version.txt", tostring(remote))
  if not ok then return "NeoOS update installed, version save failed: " .. tostring(why) end
  return "NeoOS updated to build " .. remote .. ". Reboot to apply."
end

function M.check(fs)
  local ok, result = pcall(run, fs)
  if not ok then return "NeoOS updater error: " .. tostring(result) end
  return result
end
return M
