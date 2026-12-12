-- APL V16.4.93 | GITHUB LOADER
-- CHANGE YOUR_GITHUB_USERNAME to your actual GitHub username.
-- The public GitHub file contains encoded V93. Code is NOT extraction-proof.
local url = "https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/APL-RELEASE/main/APL_V16_4_93_GITHUB_ENCODED_MAIN.lua"
local ok, body = pcall(function() return game:HttpGet(url) end)
if not ok then error("[APL] Cannot download script from GitHub: " .. tostring(body), 0) end
local main, err = loadstring(body)
if not main then error("[APL] Cannot compile downloaded file: " .. tostring(err), 0) end
return main()
