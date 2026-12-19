-- BSS public preview. Fetch only the version that matches this consent flow.
assert(game.PlaceId == 1537690962, "bss loader: bee swarm simulator only")
if not game:IsLoaded() then game.Loaded:Wait() end

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local SCRIPT_URL = "https://raw.githubusercontent.com/adorablewhale/bss-public/v2.3.7-beta.1/bss.lua"
local CONSENT_VERSION = 3
local ROOT = "bss-public-" .. tostring(game.Players.LocalPlayer.UserId)
local CONSENT_PATH = ROOT .. "/consent.json"

local _isfile = type(isfile) == "function" and isfile or function() return false end
local _isfolder = type(isfolder) == "function" and isfolder or function() return false end
local _makefolder = type(makefolder) == "function" and makefolder or function() end
local _readfile = type(readfile) == "function" and readfile or function() return "" end
local _writefile = type(writefile) == "function" and writefile or function() end

if not _isfolder(ROOT) then pcall(_makefolder, ROOT) end

local function loadConsent()
    if _isfile(CONSENT_PATH) then
        local ok, data = pcall(function() return HttpService:JSONDecode(_readfile(CONSENT_PATH)) end)
        if ok and type(data) == "table" and data.version == CONSENT_VERSION and type(data.accepted) == "boolean" then
            return data
        end
    end
    return nil
end

local function saveConsent(accepted)
    local data = {
        version = CONSENT_VERSION,
        accepted = accepted == true,
        decidedAt = os.time(),
        source = "loader",
    }
    pcall(_writefile, CONSENT_PATH, HttpService:JSONEncode(data))
    return data
end

local function promptConsent()
    local parent = (type(gethui) == "function" and gethui()) or CoreGui
    local old = parent:FindFirstChild("BSSConsentModal")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BSSConsentModal"
    gui.ResetOnSpawn = false
    gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    gui.DisplayOrder = 2000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
    backdrop.BackgroundTransparency = 0.35
    backdrop.BorderSizePixel = 0
    backdrop.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(480, 340)
    card.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
    card.BorderSizePixel = 0
    card.Parent = backdrop

    local function fit()
        local v = backdrop.AbsoluteSize
        card.Size = UDim2.fromOffset(math.min(480, v.X - 16), math.min(368, v.Y - 16))
    end
    fit()
    local conn = backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = card
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(70, 70, 80)
    stroke.Thickness = 1
    stroke.Parent = card

    local body = Instance.new("ScrollingFrame")
    body.Position = UDim2.fromOffset(16, 12)
    body.Size = UDim2.new(1, -32, 1, -78)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.CanvasSize = UDim2.new()
    body.AutomaticCanvasSize = Enum.AutomaticSize.Y
    body.ScrollingDirection = Enum.ScrollingDirection.Y
    body.ScrollBarThickness = 4
    body.Parent = card
    local stack = Instance.new("UIListLayout")
    stack.Padding = UDim.new(0, 10)
    stack.SortOrder = Enum.SortOrder.LayoutOrder
    stack.Parent = body
    for i, message in ipairs({
        "agree to recording to use bss",
        "bss records your gameplay and every decision the script makes: honey, bag, buffs, fields, jobs, settings, errors, hive, inventory and device info. only a linked key enables uploads to the developer for script improvements.",
        "agreeing is required. no cancels the launch and nothing is recorded.",
        "link a key at beeswarm67.sbs to see your own charts. bss always starts paused and spending stays off until you allow it.",
    }) do
        local l = Instance.new("TextLabel")
        l.LayoutOrder = i
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, -8, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.Text = message
        l.TextSize = i == 1 and 20 or 14
        l.TextColor3 = i == 1 and Color3.new(1, 1, 1) or Color3.fromRGB(195, 204, 224)
        l.Font = i == 1 and Enum.Font.GothamBold or Enum.Font.Gotham
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = body
    end

    local decision = nil
    local function makeBtn(text, primary)
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(primary and 1 or 0, 1)
        b.Position = primary and UDim2.new(1, -12, 1, -12) or UDim2.new(0, 12, 1, -12)
        b.Size = UDim2.new(0.5, -16, 0, 46)
        b.TextWrapped = true
        b.BackgroundColor3 = primary and Color3.new(1, 1, 1) or Color3.fromRGB(24, 24, 30)
        b.Text = text
        b.TextColor3 = primary and Color3.new(0, 0, 0) or Color3.fromRGB(190, 190, 200)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.AutoButtonColor = false
        b.Parent = card
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 21)
        bc.Parent = b
        if not primary then
            local bs = Instance.new("UIStroke")
            bs.Color = Color3.fromRGB(55, 55, 65)
            bs.Parent = b
        end
        return b
    end

    local declineBtn = makeBtn("no, cancel", false)
    local acceptBtn = makeBtn("i agree", true)

    declineBtn.MouseButton1Click:Connect(function() decision = false end)
    acceptBtn.MouseButton1Click:Connect(function() decision = true end)

    repeat task.wait(0.05) until decision ~= nil or not gui.Parent
    assert(decision ~= nil, "Consent closed. Launch cancelled.")
    if conn then conn:Disconnect() end
    gui:Destroy()
    return saveConsent(decision)
end

local consent = loadConsent()
if not (consent and consent.accepted == true) then consent = promptConsent() end
if consent.accepted ~= true then
    pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "bss", Text = "recording consent is required to use bss. launch cancelled.", Duration = 6}) end)
    return
end
_G.BSSLoaderConfig = {
    root = ROOT, version = CONSENT_VERSION, consent = consent.accepted == true,
    scriptUrl = SCRIPT_URL,
}

local function download(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 100 then return body end
    local req = request or http_request or (syn and syn.request) or (http and http.request)
    assert(type(req) == "function", "bss loader: executor needs HttpGet or request")
    local res = req({ Url = url, Method = "GET" })
    assert(type(res) == "table" and tonumber(res.StatusCode or res.Status) == 200 and type(res.Body) == "string", "bss loader: download failed")
    return res.Body
end

local source = download(SCRIPT_URL)
local chunk, compileErr = loadstring(source)
assert(chunk, "bss loader compile error: " .. tostring(compileErr))
return chunk()
