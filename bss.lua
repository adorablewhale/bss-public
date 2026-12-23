-- bss starter. it asks once whether bss may keep its records, logs in once with discord, fetches the script and starts it.
-- the line people run loads it from github as loader.luau. a script from before the login finds the same file as bss.lua when it updates
-- itself: it has unloaded by then, so whatever goes wrong in here ends with the version it came from running again.
local SITE = "https://beeswarm67.sbs"
local GITHUB = "https://raw.githubusercontent.com/adorablewhale/bss-public/"
local CONSENT_VERSION = 3

if not game:IsLoaded() then game.Loaded:Wait() end
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- a console error is invisible on a phone: say it where the player looks
local function say(text)
    warn("bss loader: " .. text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "bss", Text = text, Duration = 8 })
    end)
end

if game.PlaceId ~= 1537690962 then return say("bss only runs in bee swarm simulator.") end
if type(loadstring) ~= "function" then return say("this executor cannot run bss: it has no loadstring.") end
while not Players.LocalPlayer do task.wait(0.1) end
local player = Players.LocalPlayer
local ROOT = "bss-public-" .. tostring(player.UserId)
local CONSENT_PATH = ROOT .. "/consent.json"
local LOGIN_PATH = ROOT .. "/login.json" -- {key, person, ok: when the site last said yes}
local KEPT = ROOT .. "/bss-last-good.lua" -- a script that ran two healthy minutes here (telemetry.lua moves .pending there)

-- an older version that updates itself says so with these two, a rejoin with its own
local given, update = _G.BSSLoaderConfig, _G.BSSHandoff
if type(given) ~= "table" or given.root ~= ROOT or given.version ~= CONSENT_VERSION or given.consent ~= true
    or type(update) ~= "table" or os.time() - (tonumber(update.at) or 0) > 180 then given, update = nil, nil end
local rejoined = type(_G.BSSReconnectHandoff) == "table"

local function running()
    local m = _G.BSSManager
    return type(m) == "table" and m.alive == true and m.ready == true and m or nil
end

-- after a rejoin bss reloads itself and keeps farming. a loader in autoexec that came second started it again, paused
local function waitForOther()
    local waited = false
    for _ = 1, 20 do
        local ok, h = pcall(function() return TeleportService:GetTeleportSetting("BSSReconnect") end)
        if not ok or type(h) ~= "table" or h.userId ~= player.UserId or os.time() - (tonumber(h.at) or 0) > 600 then break end
        task.wait(0.5)
    end
    while tonumber(_G.BSSLoading) and os.time() - _G.BSSLoading < 180 do
        waited = true
        task.wait(0.5)
    end
    return waited
end
local waited = not update and not rejoined and waitForOther()
local m = running()
if m and m.root ~= ROOT then return say("another bss is running. unload it first.") end
if m and (waited or type(m.state) == "table" and m.state.enabled == true) then return say("bss is already running.") end

local function loadConsent()
    if update then return true end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONSENT_PATH)) end)
    return ok and type(data) == "table" and data.version == CONSENT_VERSION and data.accepted == true
end

-- only a yes is kept: before it, and after a no, nothing is written
local function saveConsent()
    pcall(function() if not (isfolder and isfolder(ROOT)) then makefolder(ROOT) end end)
    pcall(function()
        writefile(CONSENT_PATH, HttpService:JSONEncode({ version = CONSENT_VERSION, accepted = true, decidedAt = os.time(), source = "loader" }))
    end)
end

local BLACK, WHITE, GREY = Color3.new(0, 0, 0), Color3.new(1, 1, 1), Color3.fromRGB
local function make(class, props, parent)
    local x = Instance.new(class)
    for k, v in pairs(props) do x[k] = v end
    x.Parent = parent
    return x
end

-- one window for the question and for the login. o: name, rows ({text, size, colour, font}), no, yes, beside (a small one at the side while
-- bss is running). w.answer is what was pressed, w.open() whether it is still there
local function window(o)
    local gui = make("ScreenGui", { Name = o.name, ResetOnSpawn = false, DisplayOrder = 2000,
        ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    local placed = false
    for _, where in ipairs({
        function() return gethui() end,
        function() return game:GetService("CoreGui") end,
        function() return player:WaitForChild("PlayerGui", 10) end,
    }) do
        placed = pcall(function()
            local parent = where()
            local old = parent:FindFirstChild(o.name)
            if old then old:Destroy() end
            gui.Parent = parent
        end) and gui.Parent ~= nil
        if placed then break end
    end
    if not placed then say("this executor cannot show a window."); return nil end

    local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = o.beside and 1 or 0.3, BorderSizePixel = 0, Active = not o.beside }, gui)
    local card = make("Frame", { Name = "Card", AnchorPoint = o.beside and Vector2.new(1, 1) or Vector2.new(0.5, 0.5),
        Position = o.beside and UDim2.new(1, -10, 1, -10) or UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = BLACK, BorderSizePixel = 0, ClipsDescendants = true, Active = true }, back)
    make("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
    make("UIStroke", { Color = GREY(132, 132, 132) }, card)
    local grow = make("UIScale", { Scale = 0.94 }, card)
    -- the words scroll, the buttons below them never leave the screen
    local body = make("ScrollingFrame", { Name = "Body", Size = UDim2.new(1, 0, 1, -68), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = GREY(132, 132, 132) }, card)
    make("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, body)
    local stack = make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, body)
    local w = { rows = {}, buttons = {} }
    for i, row in ipairs(o.rows) do
        local label = make(row.select and "TextBox" or "TextLabel", { Name = "Row" .. i, LayoutOrder = i, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Text = row[1], TextSize = row[2], TextColor3 = row[3], TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, body)
        if row.select then pcall(function() label.TextEditable = false; label.ClearTextOnFocus = false end); label.Visible = false end
        pcall(function() label.Font = Enum.Font[row[4]] end)
        w.rows[i] = label
    end
    local function fit()
        local v = back.AbsoluteSize
        card.Size = UDim2.fromOffset(math.min(o.beside and 340 or 430, v.X - 20), math.min(math.max(190, stack.AbsoluteContentSize.Y / grow.Scale + 98), v.Y - 20))
    end
    fit()
    back:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    stack:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)

    local function tween(x, seconds, goal) TweenService:Create(x, TweenInfo.new(seconds, Enum.EasingStyle.Quad), goal):Play() end
    -- resting, under the mouse, held down
    local function button(name, text, answer, x, ink, colors)
        local b = make("TextButton", { Name = name, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(x, x == 0 and 16 or 5, 1, -14), Size = UDim2.new(0.5, -21, 0, 44),
            BackgroundColor3 = colors[1], BorderSizePixel = 0, AutoButtonColor = false, Text = text, TextColor3 = ink, TextSize = 17, ClipsDescendants = true }, card)
        pcall(function() b.Font = Enum.Font.BuilderSansBold end)
        make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
        local over, down = false, false
        local function paint(seconds) tween(b, seconds, { BackgroundColor3 = colors[down and 3 or over and 2 or 1] }) end
        local function press(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
        b.InputBegan:Connect(function(i)
            if press(i) then down = true; paint(0.06) elseif i.UserInputType == Enum.UserInputType.MouseMovement then over = true; paint(0.12) end
        end)
        b.InputEnded:Connect(function(i)
            if press(i) then down = false; paint(0.25) elseif i.UserInputType == Enum.UserInputType.MouseMovement then over = false; down = false; paint(0.2) end
        end)
        b.Activated:Connect(function() if w.answer == nil then w.answer = answer end end)
        w.buttons[name] = b
    end
    button("No", o.no, false, 0, WHITE, { GREY(22, 22, 22), GREY(36, 36, 36), GREY(46, 46, 46) })
    button("Yes", o.yes, true, 0.5, BLACK, { WHITE, GREY(216, 216, 216), GREY(180, 180, 180) })
    if not o.beside then back.BackgroundTransparency = 1; tween(back, 0.2, { BackgroundTransparency = 0.3 }) end
    tween(grow, 0.2, { Scale = 1 })
    function w.open() return gui.Parent ~= nil end
    function w.close() gui:Destroy() end
    return w
end

-- true, false, or nil when a second loader took the question over
local function promptConsent()
    local w = window({ name = "BSSConsentModal", no = "no, cancel", yes = "i agree", rows = {
        { "agree to recording to use bss?", 23, WHITE, "BuilderSansExtraBold" },
        { "bss keeps a record of how it plays on this device: honey, bag, buffs, fields, jobs, settings, errors, hive, inventory and device info. "
            .. "to log you in, beeswarm67.sbs gets your roblox name and id, and keeps when bss last started and in which version. the record is only sent if you switch that on there: then the developer gets it too, to improve the script. "
            .. "it also updates itself.", 16, GREY(184, 184, 184), "BuilderSans" },
        { "no closes it and nothing is kept. bss starts paused, and spending stays off until you allow it.", 14, GREY(132, 132, 132), "BuilderSans" },
    } })
    if not w then return nil end
    while w.answer == nil and w.open() do task.wait(0.05) end
    local decision = w.answer
    w.close()
    return decision
end

if not loadConsent() then
    local answer = promptConsent()
    if answer == nil then return end
    if not answer then return say("closed. bss needs the recording to run, and kept nothing.") end
    saveConsent()
end

local function readJson(path)
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    return ok and type(data) == "table" and data or {}
end
local function writeJson(path, data)
    return pcall(function()
        local folder = path:match("^(.-)/")
        if isfolder and not isfolder(folder) then makefolder(folder) end
        writefile(path, HttpService:JSONEncode(data))
    end)
end
local function decode(text)
    local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
    return ok and type(data) == "table" and data or {}
end

-- status, body and headers (small letters) of the site's answer. status 0: no answer, nil: this executor cannot ask at all
local function ask(method, path, body, key)
    local send = request or http_request or (syn and syn.request) or (http and http.request)
    if type(send) ~= "function" then return nil end
    local headers = { ["Content-Type"] = "application/json", Authorization = key and ("Bearer " .. key) or nil }
    -- an answer that never comes must not leave somebody without a script: a minute and a half, then it counts as none
    local res, back
    coroutine.wrap(function()
        local ok, r = pcall(send, { Url = SITE .. path, Method = method, Headers = headers, Body = body and HttpService:JSONEncode(body) or nil })
        res, back = ok and r, true
    end)()
    for _ = 1, 900 do
        if back then break end
        task.wait(0.1)
    end
    if type(res) ~= "table" then return 0, "", {} end
    local head = {}
    for k, v in pairs(type(res.Headers) == "table" and res.Headers or {}) do head[tostring(k):lower()] = tostring(v) end
    return tonumber(res.StatusCode or res.Status) or 0, type(res.Body) == "string" and res.Body or "", head
end

-- the key of this account: from its own login, or the one somebody pasted for the web report before there was a login
local saved = readJson(LOGIN_PATH)
local function goodKey(k) return type(k) == "string" and #k >= 24 and #k <= 64 and k:match("^bss_[%w_%-]+$") ~= nil end
local function knownKey()
    if goodKey(saved.key) then return saved.key end
    local shared = readJson("bss-shared/hive-report.json")[tostring(player.UserId)]
    if type(shared) == "table" and goodKey(shared.key) then return shared.key end
    local own = readJson(ROOT .. "/cloud.json").key
    return goodKey(own) and own or nil
end

-- sha-256 in plain luau, for executors without one. three million characters take a few seconds, so the game may draw in between
local function plainSha(text)
    local band, bxor, bnot, rotate, shift = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
    local K, H, n, p = {}, {}, 0, 2
    while n < 64 do -- the first 32 bits behind the point of the roots of the first primes
        local prime = true
        for d = 2, math.floor(p ^ 0.5) do if p % d == 0 then prime = false; break end end
        if prime then
            n = n + 1
            K[n] = math.floor(p ^ (1 / 3) % 1 * 4294967296)
            if n <= 8 then H[n] = math.floor(p ^ 0.5 % 1 * 4294967296) end
        end
        p = p + 1
    end
    local data = text .. "\128" .. ("\0"):rep((55 - #text) % 64) .. string.pack(">I8", #text * 8)
    local block = ">" .. ("I4"):rep(16)
    for at = 1, #data, 64 do
        local w = { string.unpack(block, data, at) }
        for i = 17, 64 do
            local a, b = w[i - 15], w[i - 2]
            w[i] = (w[i - 16] + bxor(rotate(a, 7), rotate(a, 18), shift(a, 3)) + w[i - 7] + bxor(rotate(b, 17), rotate(b, 19), shift(b, 10))) % 4294967296
        end
        local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
        for i = 1, 64 do
            local x = h + bxor(rotate(e, 6), rotate(e, 11), rotate(e, 25)) + bxor(band(e, f), band(bnot(e), g)) + K[i] + w[i]
            local y = bxor(rotate(a, 2), rotate(a, 13), rotate(a, 22)) + bxor(band(a, b), band(a, c), band(b, c))
            h, g, f, e, d, c, b, a = g, f, e, (d + x) % 4294967296, c, b, a, (x + y) % 4294967296
        end
        for i, v in ipairs({ a, b, c, d, e, f, g, h }) do H[i] = (H[i] + v) % 4294967296 end
        if at % 65536 == 1 then task.wait() end
    end
    return (("%08x"):rep(8):format(H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]))
end
-- the first one that knows what "abc" is: some executors have a hash that is something else
local hasher
local function sha256(text)
    if not hasher then
        for _, f in ipairs({
            function(t) return crypt.hash(t, "sha256"):lower() end,
            function(t) return hash(t, "sha256"):lower() end,
            plainSha,
        }) do
            local ok, h = pcall(f, "abc")
            if ok and h == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" then hasher = f; break end
        end
    end
    local ok, h = pcall(hasher, text)
    return ok and h or "unknown"
end
_G.BSSSha256 = sha256 -- the script checks its own updates with it

-- the script itself, or nil and why: "login" (nobody, taken back, another account's key), "cannot" (no http), or words for the player.
-- github names the version and its checksum, the site sends the file. nothing runs that github does not name: the site alone, or
-- somebody between it and here, cannot hand out a changed script
local function fetchScript(key)
    local why
    for try = 1, 4 do
        local ok, text = pcall(function() return game:HttpGet(GITHUB .. "main/latest.json?t=" .. os.time()) end)
        local feed = decode(ok and text or "")
        local named = type(feed.script) == "table" and tostring(feed.script.sha256):lower() or ""
        if type(feed.version) ~= "string" or not feed.version:match("^[%w%.%-]+$") or #named ~= 64 then
            why = feed.version and "a new version is just coming online" or "github does not answer"
        else
            local status, body = ask("GET", "/api/script?roblox=" .. player.UserId .. "&version=" .. feed.version, nil, key)
            if status == nil then return nil, "cannot" end
            -- (a page that only stands in front of the site says 403 too, but not with its words)
            if (status == 401 or status == 403) and type(decode(body).error) == "string" then return nil, "login" end
            why = status == 503 and "beeswarm67.sbs is resting" or "beeswarm67.sbs does not answer"
            if status == 200 then
                local chunk, err
                if #body > 10000 and sha256(body) == named then chunk, err = loadstring(body) else err = "it does not match its checksum" end
                if chunk then
                    saved.key, saved.ok = key, os.time()
                    writeJson(LOGIN_PATH, saved)
                    pcall(function() writefile(KEPT .. ".pending", body); writefile(KEPT .. ".pending.txt", feed.version) end)
                    return chunk
                end
                why = "the download did not work: " .. tostring(err):sub(1, 80)
            end
        end
        if try < 4 then task.wait(try * 3) end
    end
    return nil, why
end
-- the site is down: the script that ran here last still starts, for a week
local function keptScript()
    if not goodKey(saved.key) or os.time() - (tonumber(saved.ok) or 0) > 7 * 86400 then return nil end
    local ok, src = pcall(function() return #readfile(KEPT .. ".txt") > 0 and readfile(KEPT) end)
    return ok and type(src) == "string" and #src > 10000 and loadstring(src) or nil
end

-- the login: a link for the browser and four letters to compare. true once this account has a key. the site hears nothing before the
-- button is pressed: a window nobody looks at must not ask it all day
local function login(beside)
    local w = window({ name = "BSSLogin", no = beside and "later" or "close", yes = "copy the link", beside = beside, rows = {
        { beside and "the new bss needs a login" or "log in to use bss", 23, WHITE, "BuilderSansExtraBold" },
        { "", 16, GREY(184, 184, 184), "BuilderSans" },
        { "", 13, GREY(184, 184, 184), "BuilderSans", select = true },
        { "", 14, GREY(132, 132, 132), "BuilderSans" },
    } })
    if not w then return false end
    local copy = setclipboard or toclipboard or set_clipboard or (syn and syn.write_clipboard)
    local hands = type(copy) == "function"
    local link, secret, made, ends, nextAsk
    local function tell(i, text) w.rows[i].Text = text end
    local function hand() -- the link, into the clipboard or to select
        local ok = hands and pcall(copy, link)
        w.rows[3].Visible = not ok
        tell(4, (ok and "copied. " or "select the link above and copy it. ") .. "waiting for you, this closes by itself.")
    end
    local function fresh()
        link = nil
        tell(4, "one moment..")
        local status, body = ask("POST", "/api/pair", { id = player.UserId, name = player.Name })
        local d = decode(body or "")
        if (status == 200 or status == 201) and type(d.link) == "string" and d.link:sub(1, #SITE + 1) == SITE .. "/" and type(d.secret) == "string" then
            made = os.time()
            link, secret, ends, nextAsk = d.link, d.secret, made + (tonumber(d.seconds) or 600), made + 3
            tell(2, "paste the link in your browser, log in with discord and press connect. the page shows the same code as here:  " .. tostring(d.code):upper())
            tell(3, link)
            w.buttons.Yes.Text = hands and "copy it again" or "show the link"
            hand()
        else
            tell(2, status == nil and "this executor cannot log in: it has no http requests."
                or status == 429 and "too many tries. wait a few minutes." or status == 503 and "beeswarm67.sbs is resting. try again later." or "beeswarm67.sbs does not answer.")
            tell(4, "")
            w.buttons.Yes.Text = "try again"
        end
    end
    tell(2, "once for this roblox account: get the link, open it in your browser and log in with discord. there is no key to copy.")
    if not hands then w.buttons.Yes.Text = "get the link" end
    while w.open() do
        if w.answer == false then break end
        if w.answer == true then
            w.answer = nil
            if link then hand() else fresh() end
        end
        if link and os.time() >= ends then
            link = nil
            tell(2, "the link ran out. get a new one.")
            tell(4, "")
            w.rows[3].Visible = false
            w.buttons.Yes.Text = "new link"
        elseif link and os.time() >= nextAsk then
            nextAsk = os.time() + (os.time() - made < 60 and 3 or 5)
            local status, body = ask("POST", "/api/pair/claim", { secret = secret })
            local d = decode(body or "")
            if status == 200 and goodKey(d.key) then
                saved = { key = d.key, person = type(d.person) == "string" and d.person or nil, ok = os.time() }
                writeJson(LOGIN_PATH, saved)
                if d.upload == true then -- they switched the web report on there: the same as pasting a key was
                    local all = readJson("bss-shared/hive-report.json")
                    all[tostring(player.UserId)] = { key = d.key, savedAt = os.time() }
                    if not writeJson("bss-shared/hive-report.json", all) then writeJson(ROOT .. "/cloud.json", { key = d.key, savedAt = os.time() }) end
                end
                w.close()
                say("logged in as " .. (saved.person or "somebody without a name") .. ". " .. (d.upload == true and "your progress goes to the web report." or "how you play is not sent anywhere."))
                return true
            elseif status == 410 then
                ends = 0
            end
        end
        task.wait(0.1)
    end
    w.close()
    return false
end

-- the version an update came from runs again. it is on github, from before the login; a look inside keeps this file from fetching itself
-- kind: "login" (nobody is logged in), "never" (this device cannot run the new one), nil (the site or github, which come back)
local function bringBack(why, kind)
    local from = tostring(update.from)
    local src
    for try = 1, 3 do
        local ok, body = pcall(function() return game:HttpGet(GITHUB .. "v" .. from .. "/bss.lua") end)
        if ok and type(body) == "string" and #body > 10000 and not body:find("/api/pair/claim", 1, true) then src = body; break end
        if try < 3 then task.wait(try * 2) end
    end
    if not src then
        local ok, body = pcall(readfile, KEPT)
        if ok and type(body) == "string" and #body > 10000 and not body:find("/api/pair/claim", 1, true) then src = body end
    end
    pcall(function() delfile(KEPT .. ".pending") end)
    pcall(function() delfile(KEPT .. ".pending.txt") end)
    local chunk = src and loadstring(src)
    if not chunk then return say("the update did not work and the old version could not be loaded. run bss again.") end
    update.at = os.time()
    _G.BSSHandoff, _G.BSSLoaderConfig = update, given
    local ok, result = pcall(chunk)
    local old = _G.BSSManager
    if not ok or type(old) ~= "table" then return say("bss did not start: " .. tostring(result)) end
    -- it finds the same update again in a minute, and every try stops the farm: not before somebody logged in, not at all for one that
    -- does not run here, and after half an hour, one, two, four hours for the rest (it waits 30 minutes from failedAt on)
    local tries = _G.BSSUpdateTries
    if type(tries) ~= "table" or tries.to ~= update.to then tries = { to = update.to, n = 0 } end
    tries.n = tries.n + 1
    _G.BSSUpdateTries = tries
    local u = type(old.Telemetry) == "table" and old.Telemetry.update
    if type(u) == "table" then u.failedFor, u.failedAt = update.to, kind and math.huge or os.clock() + 1800 * (2 ^ math.min(3, tries.n - 1) - 1) end
    if kind ~= "login" then return say("version " .. tostring(update.to) .. " could not start: " .. why .. ". still on " .. from .. ".") end
    task.spawn(function()
        if login(true) and type(u) == "table" then u.failedFor, u.failedAt = nil, nil end -- now it updates by itself, at its next quiet moment
    end)
    return result
end

local mine = os.time() - math.random() -- so two starts in the same second are told apart
_G.BSSLoading = mine
local function done() if _G.BSSLoading == mine then _G.BSSLoading = nil end end
local key = knownKey()
local chunk, why
if key then chunk, why = fetchScript(key) else why = "login" end
if not chunk and why == "login" then
    if update then done(); return bringBack("nobody is logged in", "login") end
    done() -- however long it takes: a start that comes in meanwhile asks for itself and takes this window's place
    if not login() then return end
    _G.BSSLoading = mine
    chunk, why = fetchScript(saved.key)
end
if not chunk and not update then chunk = keptScript() end
if not chunk then
    done()
    local never = why == "cannot" and "never" or nil
    if never then why = "this executor has no http requests" elseif why == "login" then why = "the login was not accepted" end
    if update then return bringBack(why, never) end
    return say("could not get bss: " .. tostring(why) .. ". run it again in a moment.")
end
-- a slow phone is still loading the hive: bss needs the account's stats to start
for _ = 1, 240 do
    if player:FindFirstChild("CoreStats") and game:GetService("ReplicatedStorage"):FindFirstChild("ClientStatCache") then break end
    task.wait(0.5)
end
-- the reload after a rejoin came in while this one was downloading: it knows whether the account was farming
if _G.BSSLoading ~= mine then return end
_G.BSSLoaderConfig = { root = ROOT, version = CONSENT_VERSION, consent = true }
if update then update.at = os.time(); _G.BSSHandoff = update end
-- on its own: roblox stops a script that computes for too long, and with it whoever called it. here somebody is left to notice
local ok, result
local run = task.defer(function() ok, result = pcall(chunk) end)
repeat task.wait() until ok ~= nil or coroutine.status(run) == "dead"
if ok == nil then ok, result = false, "roblox stopped it while it was loading" end
done()
if update then
    local new = _G.BSSManager
    local broken = ok and type(new) == "table" and type(new.loadErrors) == "table" and next(new.loadErrors)
    if not ok or broken then
        if type(new) == "table" then
            if new.Unload then pcall(new.Unload) end
            new.alive = false
        end
        _G.BSSManager, _G.BSS = nil, nil
        return bringBack(ok and "a part of it failed: " .. tostring(broken) or tostring(result):sub(1, 120), "never")
    end
end
if not ok then return say("bss did not start: " .. tostring(result):gsub("^.-:%d+: ", ""):gsub("^bss: ", "")) end
return result
