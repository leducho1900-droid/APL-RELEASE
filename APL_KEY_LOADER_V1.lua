-- Anime Pixel Legends | Cloudflare Key Loader V3 (automatic key restore)
-- KEY UI uses verified APL pixel atlas and PressStart2P font from V16.4.105.
-- MAIN V16.4.105 remains a separate, unchanged file stored privately in Cloudflare Workers KV.
-- Install: change the URL below to YOUR deployed Worker URL (HTTPS, no trailing slash).
local WORKER_URL = "https://apl-key-hub.leducho1900.workers.dev"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer
if not localPlayer then return warn("[APL KEY] LocalPlayer missing") end
local playerGui = localPlayer:WaitForChild("PlayerGui")

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.APL_KEY_GATE_CLOSE) == "function" then pcall(env.APL_KEY_GATE_CLOSE) end
local old = playerGui:FindFirstChild("APL_KeyGate_V1")
if old then old:Destroy() end

local alive = true
local busy = false
local gui
-- Keep the original file name so previously saved keys remain compatible.
-- Note: this saves the key in readable text on the local executor filesystem.
-- Physical-device security is not guaranteed (client-controlled environment).
local SAVE_FILE = "APL_KEY_DEVICE_CACHE_V1.txt"
local fileStorage = (type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function")
local function clearSavedKey()
    if type(delfile)=="function" then pcall(delfile,SAVE_FILE)
    elseif type(writefile)=="function" then pcall(writefile,SAVE_FILE,"") end
end
local function loadSavedKey()
    if not fileStorage then return nil end
    local exists=false
    pcall(function() exists=isfile(SAVE_FILE) end)
    if not exists then return nil end
    local ok,saved=pcall(readfile,SAVE_FILE)
    if not ok or type(saved)~="string" then return nil end
    saved=saved:upper():gsub("%s+", "")
    if #saved<20 or #saved>100 then return nil end
    return saved
end
local function storeSavedKey(key)
    if not fileStorage then return false end
    local ok=pcall(writefile,SAVE_FILE,key)
    return ok
end
local connections = {}
local function link(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections,c)
    return c
end
local function closeGate()
    alive = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if gui then pcall(function() gui:Destroy() end) end
    if env.APL_KEY_GATE_CLOSE == closeGate then env.APL_KEY_GATE_CLOSE = nil end
end
env.APL_KEY_GATE_CLOSE = closeGate

local function deviceIdentifier()
    -- A device code can be provided by some client environments. The game does
    -- not expose a reliable physical-HWID API to ordinary LocalScripts.
    for _, f in ipairs({
        type(gethwid) == "function" and gethwid or false,
        type(syn) == "table" and type(syn.gethwid) == "function" and syn.gethwid or false,
    }) do
        if type(f) == "function" then
            local ok,value = pcall(f)
            if ok and type(value) == "string" and #value >= 8 and #value <= 256 then
                return value
            end
        end
    end
    local ok,id = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    if ok and type(id)=="string" and #id>=8 and #id<=256 then return id end
    return nil
end
local function httpRequest()
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
    if type(http) == "table" and type(http.request) == "function" then return http.request end
    if type(http_request) == "function" then return http_request end
    if type(request) == "function" then return request end
    return nil
end
local function postJson(path, payload)
    local requestFunction = httpRequest()
    if not requestFunction then return nil, "NO_HTTPS_REQUEST_API" end
    local ok, result = pcall(requestFunction, {
        Url = WORKER_URL .. path,
        Method = "POST",
        Headers = { ["Content-Type"]="application/json", ["Accept"]="application/json, text/plain" },
        Body = HttpService:JSONEncode(payload)
    })
    if not ok or type(result) ~= "table" then return nil, "NETWORK_ERROR" end
    return result
end
local function jsonResult(response)
    if type(response)~="table" or type(response.Body)~="string" then return nil end
    local success,obj=pcall(function()return HttpService:JSONDecode(response.Body)end)
    if success and type(obj)=="table" then return obj end
    return nil
end

-- All atlas positions, SliceCenter, ScaleType and pixel font below are from
-- verified nativeStyle.slice in APL V16.4.105, not fabricated UI images.
local ATLAS = "rbxassetid://124610969362884"
local PIXEL_FONT = "rbxasset://fonts/families/PressStart2P.json"
local FONT_FALLBACK = Enum.Font.Arcade
local GOLD = Color3.fromRGB(255,210,70)
local GRAY = Color3.fromRGB(110,100,135)
local PURPLE = Color3.fromRGB(18,10,30)
local WHITE = Color3.fromRGB(248,244,255)
local GREEN = Color3.fromRGB(96,220,113)
local RED = Color3.fromRGB(255,126,135)
local function newObj(class,parent,attrs)
    local obj=Instance.new(class)
    for k,v in pairs(attrs or {}) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function nativeSlice(obj,mode)
    obj.Image=ATLAS
    obj.ImageTransparency=0
    obj.ScaleType=Enum.ScaleType.Slice
    obj.ResampleMode=Enum.ResamplerMode.Pixelated
    if mode=="panel" then
        obj.ImageRectOffset=Vector2.new(0,0)
        obj.ImageRectSize=Vector2.new(32,32)
        obj.SliceCenter=Rect.new(9,9,23,23)
        obj.SliceScale=3
        obj.ImageColor3=Color3.new(1,1,1)
    elseif mode=="card" then
        obj.ImageRectOffset=Vector2.new(50,0)
        obj.ImageRectSize=Vector2.new(16,16)
        obj.SliceCenter=Rect.new(3,3,13,12)
        obj.SliceScale=3
        obj.ImageColor3=Color3.new(1,1,1)
    else
        obj.ImageRectOffset=mode=="gold" and Vector2.new(198,0) or Vector2.new(215,0)
        obj.ImageRectSize=Vector2.new(16,14)
        obj.SliceCenter=Rect.new(4,4,12,12)
        obj.SliceScale=3
        obj.ImageColor3=mode=="gold" and GOLD or GRAY
    end
end
local function label(parent,text,x,y,w,h,fontsize,col)
    local t = newObj("TextLabel",parent,{
        BackgroundTransparency=1,BorderSizePixel=0,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        Text=text,TextSize=fontsize or 12,TextColor3=col or WHITE,
        TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,
        Font=FONT_FALLBACK,TextWrapped=true,TextScaled=false,
        ZIndex=12,
    })
    pcall(function()t.FontFace=Font.new(PIXEL_FONT,Enum.FontWeight.Regular,Enum.FontStyle.Normal)end)
    local stroke = newObj("UIStroke",t,{Color=PURPLE,Thickness=1.5,Transparency=0})
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
    return t
end
local function nativeButton(parent,text,x,y,w,h,mode)
    local b=newObj("ImageButton",parent,{
        Name="APL_KeyButton",Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,BorderSizePixel=0,AutoButtonColor=false,Active=true,ZIndex=10,
    })
    nativeSlice(b,mode or "idle")
    label(b,text,2,2,w-4,h-7,11,WHITE)
    return b
end

gui=newObj("ScreenGui",playerGui,{
    Name="APL_KeyGate_V1",ResetOnSpawn=false,IgnoreGuiInset=true,
    DisplayOrder=150,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    Enabled=false, -- Do not flash the KEY GUI on successful automatic login.
})
local shade=newObj("Frame",gui,{
    BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.42,
    BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=7,Active=true,
})
local root=newObj("ImageLabel",shade,{
    Name="KeyPanel",BackgroundTransparency=1,BorderSizePixel=0,
    Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),
    Size=UDim2.fromOffset(540,306),ZIndex=8,Active=true,
})
nativeSlice(root,"panel")
local scale=newObj("UIScale",root,{Scale=1})
local camera=workspace.CurrentCamera
local function resize()
    if not alive then return end
    camera=workspace.CurrentCamera or camera
    if camera then scale.Scale=math.clamp(math.min(camera.ViewportSize.X/590,camera.ViewportSize.Y/380),0.52,1) end
end
resize()
if camera then link(camera:GetPropertyChangedSignal("ViewportSize"),resize) end
local header=newObj("ImageLabel",root,{
    Name="Header",BackgroundTransparency=1,BorderSizePixel=0,
    Position=UDim2.fromOffset(54,8),Size=UDim2.fromOffset(432,68),ZIndex=9,
})
nativeSlice(header,"gold")
label(header,"APL  KEY SYSTEM",8,8,416,41,19)
label(root,"ENTER YOUR KEY",48,84,444,22,12,GOLD)
local inputFrame=newObj("ImageLabel",root,{
    BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(38,117),
    Size=UDim2.fromOffset(464,48),ZIndex=9,
})
nativeSlice(inputFrame,"card")
local input=newObj("TextBox",inputFrame,{
    Name="KeyInput",BackgroundTransparency=1,BorderSizePixel=0,
    Position=UDim2.fromOffset(14,5),Size=UDim2.fromOffset(436,35),
    Font=FONT_FALLBACK,TextSize=15,TextColor3=WHITE,
    PlaceholderColor3=Color3.fromRGB(165,157,190),PlaceholderText="APL-******-******-******-******",
    ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Center,
    Text="",ZIndex=11,
})
pcall(function()input.FontFace=Font.new(PIXEL_FONT)end)
local status=label(root,"ENTER A VALID KEY",31,170,478,34,10,WHITE)
local submit=nativeButton(root,"VERIFY KEY",83,216,374,45,"gold")
label(root,"Key access only. Server inventory is not changed.",35,271,469,19,8,GRAY)

local function setStatus(text,col)
    if alive and status then status.Text=tostring(text);status.TextColor3=col or WHITE end
end
local function lockButtons(on)
    busy=on
    if submit and submit.Parent then
        submit.Active=not on
        submit.ImageColor3=on and GRAY or GOLD
    end
end
local codeLabels={
    INVALID_KEY="WRONG KEY", BLOCKED="KEY BLOCKED", LOCKED_OTHER_DEVICE="KEY USED ON ANOTHER DEVICE",
    EXPIRED="KEY EXPIRED", NO_DEVICE_ID="CANNOT READ DEVICE ID",
    SCRIPT_NOT_READY="ADMIN HAS NOT UPLOADED SCRIPT", RATE_LIMIT="TOO MANY TRIES",
    TICKET_INVALID="SESSION EXPIRED", INVALID_REQUEST="INVALID REQUEST",
    SERVER_ERROR="CLOUDFLARE ERROR",
    REENTER_KEY="DEVICE RESET | ENTER KEY AGAIN",
}
local function showGate(message, color)
    if not alive then return end
    gui.Enabled=true
    if message then setStatus(message,color or WHITE) end
end
local function promptAfterFailedAuto(key, code, fallback)
    if code=="REENTER_KEY" or code=="BLOCKED" or code=="INVALID_KEY"
       or code=="LOCKED_OTHER_DEVICE" or code=="EXPIRED" then
        -- Account/key state changed on the server: cached access must stop.
        clearSavedKey()
        input.Text=""
        showGate(codeLabels[code] or "ENTER KEY AGAIN",RED)
    else
        -- Transient network/server failures do NOT erase a previously valid key.
        -- Keep it prefilled so VERIFY KEY retries without requiring re-entry.
        input.Text=key
        showGate(codeLabels[code] or fallback or "CHECK FAILED | RETRY",RED)
    end
end
local function applyKey(key, automatic)
    if not alive or busy then return end
    key=tostring(key or ""):upper():gsub("%s+","")
    if WORKER_URL:find("REPLACE_WITH_YOUR_WORKER",1,true) then
        showGate("SET CLOUDFLARE URL FIRST",RED);return
    end
    if #key<20 or #key>100 then
        if automatic then clearSavedKey() end
        input.Text=""
        showGate("WRONG KEY",RED)
        return
    end
    local device=deviceIdentifier()
    if not device then showGate("DEVICE ID UNAVAILABLE",RED);return end
    if not httpRequest() then showGate("HTTPS POST NOT SUPPORTED",RED);return end
    lockButtons(true)
    setStatus(automatic and "RESTORING KEY..." or "VERIFYING KEY...",GOLD)
    task.spawn(function()
        local response,err=postJson("/api/validate",{
            key=key,device=device,robloxUserId=tostring(localPlayer.UserId),
            auto=automatic==true, -- Worker treats auto login differently after Reset Device.
        })
        if not alive then return end
        if not response then
            lockButtons(false)
            if automatic then promptAfterFailedAuto(key,nil,err or "NETWORK ERROR | RETRY")
            else showGate(err or "NETWORK ERROR",RED) end
            return
        end
        local data=jsonResult(response)
        if not data or data.ok~=true then
            lockButtons(false)
            if automatic then promptAfterFailedAuto(key,data and data.code,"KEY CHECK FAILED | RETRY")
            else showGate(codeLabels[data and data.code] or "KEY CHECK FAILED",RED) end
            return
        end
        local ticket=data.ticket
        if type(ticket)~="string" then
            lockButtons(false)
            showGate("INVALID SERVER TICKET",RED)
            return
        end
        setStatus("KEY CORRECT  |  LOADING...",GREEN)
        local scriptResponse,scriptErr=postJson("/api/script",{ticket=ticket,device=device})
        if not alive then return end
        if not scriptResponse then
            lockButtons(false)
            showGate(scriptErr or "SCRIPT DOWNLOAD FAILED",RED)
            return
        end
        if tonumber(scriptResponse.StatusCode)~=200 or type(scriptResponse.Body)~="string" then
            local errorBody=jsonResult(scriptResponse)
            lockButtons(false)
            showGate(codeLabels[errorBody and errorBody.code] or "SCRIPT DOWNLOAD FAILED",RED)
            return
        end
        if type(loadstring)~="function" then
            lockButtons(false)
            showGate("LOADSTRING NOT AVAILABLE",RED)
            return
        end
        local compiled,compileError=loadstring(scriptResponse.Body,"@APL_PROTECTED_MAIN")
        if type(compiled)~="function" then
            lockButtons(false)
            showGate("MAIN COMPILE ERROR",RED)
            warn("[APL KEY] Compilation failed:",compileError)
            return
        end
        -- Save automatically only AFTER validation and MAIN download/compile
        -- succeeded. Every later launch still checks Cloudflare online.
        if not storeSavedKey(key) then
            warn("[APL KEY] File persistence unavailable. Auto-login on next game session cannot be guaranteed.")
        end
        setStatus("KEY CORRECT  |  STARTING...",GREEN)
        closeGate()
        task.spawn(function()
            local ok,launchErr=pcall(compiled)
            if not ok then warn("[APL KEY] MAIN execution failed:",launchErr) end
        end)
    end)
end
link(submit.Activated,function()applyKey(input.Text,false)end)
link(input.FocusLost,function(enter) if enter then applyKey(input.Text,false) end end)

-- Launch in a hidden state when we have a saved key. The user sees MAIN
-- directly after a successful online verification; no SAVE toggle is needed.
local saved=loadSavedKey()
if saved then
    input.Text=saved
    task.defer(function()
        if alive then applyKey(saved,true) end
    end)
else
    showGate(fileStorage and "ENTER A VALID KEY" or "KEY STORAGE NOT AVAILABLE | ENTER KEY",WHITE)
end
