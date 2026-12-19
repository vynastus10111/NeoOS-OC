-- NeoOS-OC standalone automatic updater
-- Repository: vynastus10111/NeoOS-OC
-- Manifest URL is a FILE URL, not a folder URL.
local MANIFEST_URL = "https://raw.githubusercontent.com/vynastus10111/NeoOS-OC/main/updates/manifest.txt"
local M = {}
local MAX_MANIFEST = 12000
local MAX_FILE = 65536
local MAX_FILES = 40

local function fetch(url, limit)
  local internet = component.list("internet")()
  if not internet then return nil, "No Internet Card" end
  local ok, enabled = pcall(component.invoke, internet, "isHttpEnabled")
  if not ok or not enabled then return nil, "HTTP disabled" end

  local reqOK, handle, reason = pcall(component.invoke, internet, "request", url)
  if not reqOK or not handle then
    return nil, tostring(reason or handle or "Request failed")
  end

  local parts, size = {}, 0
  local success, err = pcall(function()
    handle:finishConnect()
    local status = handle:response()
    if status ~= 200 then error("HTTP status " .. tostring(status)) end
    while true do
      local chunk = handle:read(2048)
      if chunk == nil then break end
      if #chunk > 0 then
        size = size + #chunk
        if size > limit then error("Download exceeds size limit") end
        parts[#parts + 1] = chunk
      end
    end
  end)
  pcall(function() handle:close() end)
  if not success then return nil, tostring(err) end
  return table.concat(parts)
end

local function safePath(path)
  if type(path) ~= "string" or path:find("..", 1, true) then return false end
  if not path:match("^[%w_/%-]+%.lua$") then return false end
  if path == "init.lua" or path == "system/updater.lua" then return false end
  local folder = path:match("^([^/]+)/")
  return folder == "apps" or folder == "gui" or
         folder == "kernel" or folder == "system"
end

local function doCheck(fs)
  if not component.list("internet")() then
    return "NeoOS: offline (no Internet Card)"
  end

  local manifest, err = fetch(MANIFEST_URL, MAX_MANIFEST)
  if not manifest then
    return "NeoOS update check failed: " .. tostring(err)
  end

  -- Each nonempty line must be version=N or a relative Lua filename.
  local lines = {}
  for line in (manifest .. "\n"):gmatch("([^\r\n]*)[\r\n]") do
    if line ~= "" then lines[#lines + 1] = line end
  end
  local remote = tonumber((lines[1] or ""):match("^version=(%d+)$"))
  if not remote or remote < 1 or remote > 999999 or remote % 1 ~= 0 then
    return "NeoOS: invalid update manifest"
  end
  local current = tonumber(fs.read("/neoos-version.txt")) or 4
  if remote <= current then
    return "NeoOS: up to date (build " .. current .. ")"
  end

  local files, seen = {}, {}
  for i = 2, #lines do
    local name = lines[i]
    if not safePath(name) or seen[name] then
      return "NeoOS: unsafe filename in manifest"
    end
    if not fs.read("/" .. name) then
      return "NeoOS: target file missing: " .. name
    end
    seen[name] = true
    files[#files + 1] = name
  end
  if #files < 1 or #files > MAX_FILES then
    return "NeoOS: invalid number of update files"
  end

  -- Convert the direct manifest FILE URL to the repository root for file downloads.
  local root = MANIFEST_URL:match("^(.*)/updates/manifest%.txt$")
  if not root then return "NeoOS: invalid manifest URL" end

  -- Stage and syntax-check ALL files before writing any of them.
  local staged, old = {}, {}
  for _, name in ipairs(files) do
    local code, why = fetch(root .. "/" .. name, MAX_FILE)
    if not code then return "NeoOS download failed: " .. name .. ": " .. tostring(why) end
    local fn, syntax = load(code, "=" .. name, "t", {})
    if not fn then return "NeoOS syntax error: " .. name .. ": " .. tostring(syntax) end
    staged[name] = code
    old[name] = fs.read("/" .. name)
  end

  local changed = {}
  for _, name in ipairs(files) do
    local result, why = fs.write("/" .. name, staged[name])
    if not result then
      -- Best-effort restore on failed write.
      if old[name] then fs.write("/" .. name, old[name]) end
      for i = #changed, 1, -1 do
        local previous = changed[i]
        fs.write("/" .. previous, old[previous])
      end
      return "NeoOS install failed: " .. name .. ": " .. tostring(why)
    end
    changed[#changed + 1] = name
  end

  local wrote, why = fs.write("/neoos-version.txt", tostring(remote))
  if not wrote then
    return "NeoOS files updated; version save failed: " .. tostring(why)
  end
  return "NeoOS updated to build " .. remote .. ". Reboot to apply."
end

function M.check(fs)
  local ok, message = pcall(doCheck, fs)
  if not ok then return "NeoOS updater error: " .. tostring(message) end
  return message
end

return M
