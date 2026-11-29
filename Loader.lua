local URL = "https://raw.githubusercontent.com/Thienbao47/AZUE-PANEL/main/main.lua"

local success, result = pcall(function()
    return game:HttpGet(URL)
end)

if success then
    local run = loadstring(result)
    if run then
        run()
    end
else
    warn("AZUE: Cannot load main.lua")
end
