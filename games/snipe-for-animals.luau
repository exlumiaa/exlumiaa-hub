-- Snipe For Animals - Exlumiaa Hub
-- universe 10776692342 / place 134649509355224
-- Client-side only. Auto snipe, animal ESP, auto train, gun/upgrade automation.

if tostring(game.GameId) ~= "10776692342" then return end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local WS = workspace

local alive = true
local lastBoost = 0
local function stale() return false end
-- ================================================================
-- KEY SYSTEM (Panda Auth) - same pattern as the other Exlumia Hub games
-- ================================================================
if not _G._hubKeyValidated then
    local PUSL_SERVICE_ID = "exlumiaa"
    local PUSL_LIB_URL = "https://secure.pandauth.com/pv4/lib"
    local KEYSYSTEM_STORE_PATH = "ExlumiaHub/panda_key_snipeforanimals.txt"
    local PUSL = nil

    local function pxLoad()
        if PUSL then return true end
        local okGet, src = pcall(function() return game:HttpGet(PUSL_LIB_URL) end)
        if not okGet or type(src) ~= "string" or #src == 0 then return false end
        local chunk = loadstring(src)
        if type(chunk) ~= "function" then return false end
        local okCall, lib = pcall(chunk)
        if not okCall or type(lib) ~= "table" or type(lib.configure) ~= "function" then return false end
        PUSL = lib
        local okCfg = pcall(function()
            PUSL.configure({
                serviceId = PUSL_SERVICE_ID,
                debug = false,
                kickOnDetect = false,
            })
        end)
        if not okCfg then PUSL = nil; return false end
        return true
    end

    local function ksReadStore()
        if type(isfile) == "function" and isfile(KEYSYSTEM_STORE_PATH) then
            local okData, data = pcall(readfile, KEYSYSTEM_STORE_PATH)
            if okData and type(data) == "string" then
                local key = string.gsub(string.sub(data, 1, 80), "%s+", "")
                if #key > 0 then return key end
            end
        end
        return nil
    end

    local function ksWriteStore(key)
        if type(writefile) == "function" then
            return pcall(writefile, KEYSYSTEM_STORE_PATH, tostring(key))
        end
        return false
    end

    local function ksValidate(key)
        if not pxLoad() then return false, "Could not load Panda library (check internet)" end
        for attempt = 1, 4 do
            local okCall, ok, reason = pcall(function() return PUSL.validateEx(tostring(key)) end)
            if not okCall then break end
            if ok then return true, "" end
            if reason == "INVALID_KEY" or reason == "NO_KEY" or reason == "NO_SERVICE" then
                return false, "Invalid / expired / wrong device key"
            end
            task.wait(attempt * 1.5)
        end
        return false, "Network / server error"
    end

    local KEY_PAGE_URL = "https://pandauth.com/getkey/" .. PUSL_SERVICE_ID

    local function ksGetKeyLink()
        if pxLoad() then
            local ok, link = pcall(function() return PUSL.getKeyUrl() end)
            if ok and type(link) == "string" and #link > 0 then
                -- the library hands back a site-relative path, prefix it before it goes out
                if link:sub(1, 1) == "/" then return "https://pandauth.com" .. link end
                return link
            end
        end
        return KEY_PAGE_URL
    end

    local function ksShowGate(onSuccess)
        -- >>> EXLUMIAA KEY GATE (generated from keygate/luau, do not hand-edit) >>>
        local Gate = (function()
        --!nocheck
        -- ============================================================
        --  Exlumiaa Hub -- Key Gate UI v3
        -- ============================================================
        --  Direction (anti-slop gate):
        --    Product   : access gate for hub users, in-game, often on weak hardware
        --    Character : exact, mechanical, quietly warm
        --    World     : night terminal -- ink panels, one cerise signal,
        --                restrained sizing
        --    Moments   : the identity row tucked under the headline; the one accented action key
        --    Texture   : flat ink panel, hairline borders, one coloured action button
        --    Signature : a progress hairline that only exists while a key is being checked
        --  No violet gradient, no gradient text, no hover fades, no eyebrow chip,
        --  no perpetual decoration loops. One bright element: the Apply key button.
        --
        --  Usage from a game script:
        --
        --    local Gate = <this module>
        --    Gate.open({
        --        title     = "Exlumiaa Hub",
        --        brand     = "VOXEL WARS",                     -- small overline
        --        accent    = Color3.fromRGB(232, 163, 61),
        --        guiName   = "VoxelWarsKeyGate",
        --        savedKey  = saved,                          -- string | nil
        --        validate  = function(key) return ok, msg end,
        --        getKeyUrl = function() return url end,      -- optional
        --        storeKey  = function(key) end,              -- optional
        --        onSuccess = function() end,                 -- required
        --    })
        -- ============================================================
        
        local TweenService = game:GetService("TweenService")
        local Players = game:GetService("Players")
        local LP = Players.LocalPlayer
        
        local KeyGate = {}
        
        -- Arimo: bold for signage and the one bright button, regular for everything else.
        local FONT_DISPLAY = Enum.Font.ArimoBold
        local FONT_DATA = Enum.Font.Arimo
        
        -- Palette "ink / cerise": one accent, used on under 5% of the surface.
        local C = {
            panel = Color3.fromRGB(18, 14, 16),
            input = Color3.fromRGB(12, 9, 11),
            hairline = Color3.fromRGB(48, 36, 41),
            edge = Color3.fromRGB(70, 52, 58),
            ink = Color3.fromRGB(240, 230, 233),
            dim = Color3.fromRGB(160, 142, 150),
            accent = Color3.fromRGB(196, 57, 107),
            accentHot = Color3.fromRGB(217, 74, 124),
            reject = Color3.fromRGB(236, 128, 120),
            accept = Color3.fromRGB(126, 208, 150),
            onAccent = Color3.fromRGB(255, 240, 246),
        }
        
        local DEFAULTS = {
            title = "Exlumiaa Hub",
            subtitle = "Enter your access key",
            brand = "",
            accent = C.accent,
            guiName = "ExlumiaKeyGate",
            footer = "One key per device",
            discord = "https://discord.gg/aKxnSwhRxx",
            premium = "https://discord.gg/aKxnSwhRxx",
            showInfo = true,
            host = "auto",
            savedKey = nil,
            validate = nil,
            getKeyUrl = nil,
            storeKey = nil,
            onSuccess = nil,
        }
        
        -- ---------------------------------------------------------------- helpers
        local function make(class, props, parent)
            local o = Instance.new(class)
            if props then
                for k, v in pairs(props) do
                    o[k] = v
                end
            end
            if parent then
                o.Parent = parent
            end
            return o
        end
        
        local function tween(o, dur, props, style)
            local t = TweenService:Create(o, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
            t:Play()
            return t
        end
        
        local function corner(o, r)
            return make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
        end
        
        local function border(o, color, thickness, transparency)
            return make("UIStroke", {
                Color = color or C.hairline,
                Thickness = thickness or 1,
                Transparency = transparency or 0,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }, o)
        end
        
        local function text(parent, size, pos, value, font, textSize, color, align)
            return make("TextLabel", {
                Size = size,
                Position = pos,
                BackgroundTransparency = 1,
                Text = value or "",
                Font = font or FONT_DATA,
                TextSize = textSize or 11,
                TextColor3 = color or C.dim,
                TextXAlignment = align or Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, parent)
        end
        
        local function esc(s)
            s = tostring(s or "")
            s = string.gsub(s, "&", "&amp;")
            s = string.gsub(s, "<", "&lt;")
            s = string.gsub(s, ">", "&gt;")
            return s
        end
        
        -- ---------------------------------------------------------------- the gate
        function KeyGate.open(opts)
            opts = opts or {}
            local cfg = {}
            for k, v in pairs(DEFAULTS) do
                cfg[k] = v
            end
            for k, v in pairs(opts) do
                cfg[k] = v
            end
        
            local accent = cfg.accent
        
            local pg = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 10)
            if not pg then
                return nil
            end
            local host = pg
            if cfg.host ~= "playergui" then
                pcall(function()
                    local cg = game:GetService("CoreGui")
                    if cg then
                        host = cg
                    end
                end)
            end
        
            for _, container in ipairs({ host, pg }) do
                local stale = container and container:FindFirstChild(cfg.guiName)
                if stale then
                    pcall(function()
                        stale:Destroy()
                    end)
                end
            end
        
            local sc = make("ScreenGui", {
                Name = cfg.guiName,
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                DisplayOrder = 999,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            }, nil)
            local okParent = pcall(function()
                sc.Parent = host
            end)
            if not okParent or not sc.Parent then
                sc.Parent = pg
            end
        
            local dead = false
            local conns = {}
            local function hook(signal, fn)
                local c = signal:Connect(fn)
                conns[#conns + 1] = c
                return c
            end
            local function destroy()
                if dead then
                    return
                end
                dead = true
                for _, c in ipairs(conns) do
                    pcall(function()
                        c:Disconnect()
                    end)
                end
                pcall(function()
                    sc:Destroy()
                end)
            end
            KeyGate._destroy = destroy
        
            -- ---- backdrop: dim only, no blur, no glow
            local overlay = make("Frame", {
                Name = "Scrim",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(4, 5, 7),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            }, sc)
        
            -- ============================================== panel
            local W, H = 720, 272
            local card = make("Frame", {
                Name = "Panel",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(W, H),
                BackgroundColor3 = C.panel,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 2,
            }, sc)
            corner(card, 10)
            local cardBorder = border(card, C.hairline, 1, 1)
        
            local scale = make("UIScale", { Scale = 1 }, card)
        
            -- ============================================== left: identity manifest
            local brand = text(card, UDim2.fromOffset(264, 12), UDim2.fromOffset(24, 24),
                string.upper(tostring(cfg.brand)), FONT_DATA, 10, C.dim)
            brand.TextTransparency = 1
            brand.Visible = (#tostring(cfg.brand) > 0)
        
            local title = text(card, UDim2.fromOffset(264, 34), UDim2.fromOffset(24, 38),
                cfg.title, FONT_DISPLAY, 26, C.ink)
            title.TextTransparency = 1
        
            local subtitle = text(card, UDim2.fromOffset(264, 16), UDim2.fromOffset(24, 76),
                cfg.subtitle, FONT_DATA, 11, C.dim)
            subtitle.TextTransparency = 1
        
            local hairTop = make("Frame", {
                Size = UDim2.fromOffset(264, 1),
                Position = UDim2.fromOffset(24, 104),
                BackgroundColor3 = C.hairline,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 3,
            }, card)
        
            local executorName = "unknown"
            if type(identifyexecutor) == "function" then
                local okExec, en = pcall(identifyexecutor)
                if okExec and type(en) == "string" and #en > 0 then
                    executorName = string.lower(en)
                end
            end
        
            local gameName = ""
            pcall(function()
                gameName = tostring(game.Name or "")
            end)
            if gameName == "" then
                gameName = "place " .. tostring(game.PlaceId)
            end
        
            local avatar = make("ImageLabel", {
                Name = "Avatar",
                Size = UDim2.fromOffset(48, 48),
                Position = UDim2.fromOffset(24, 120),
                BackgroundColor3 = C.input,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150",
                ImageTransparency = 1,
                ZIndex = 4,
            }, card)
            corner(avatar, 4)
            local avatarRing = border(avatar, accent, 1, 1)
        
            local who = text(card, UDim2.fromOffset(186, 18), UDim2.fromOffset(84, 118),
                LP.DisplayName .. "  @" .. LP.Name, FONT_DATA, 13, C.ink)
            who.TextTruncate = Enum.TextTruncate.AtEnd
            who.TextTransparency = 1
        
            local execLine = make("TextLabel", {
                Size = UDim2.fromOffset(186, 14),
                Position = UDim2.fromOffset(84, 136),
                BackgroundTransparency = 1,
                RichText = true,
                Text = "exec " .. esc(executorName),
                Font = FONT_DATA,
                TextSize = 10,
                TextColor3 = C.dim,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextTransparency = 1,
                ZIndex = 4,
            }, card)
        
            local gameLine = make("TextLabel", {
                Size = UDim2.fromOffset(186, 14),
                Position = UDim2.fromOffset(84, 152),
                BackgroundTransparency = 1,
                RichText = true,
                Text = "game " .. esc(gameName),
                Font = FONT_DATA,
                TextSize = 10,
                TextColor3 = C.dim,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextTransparency = 1,
                ZIndex = 4,
            }, card)
        
            -- links: quiet outline buttons, no fill on hover, border colour shift only
            local function linkButton(pos, size, labelText, name)
                local b = make("TextButton", {
                    Name = name,
                    Size = size,
                    Position = pos,
                    BackgroundColor3 = C.input,
                    BackgroundTransparency = 1,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 4,
                }, card)
                corner(b, 4)
                local s = border(b, C.edge, 1, 1)
                local l = text(b, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), labelText, FONT_DATA, 10.5, C.dim)
                l.TextXAlignment = Enum.TextXAlignment.Center
                l.TextTransparency = 1
                l.ZIndex = 5
                return b, s, l
            end
        
            local discordBtn, discordBorder, discordLabel =
                linkButton(UDim2.fromOffset(24, 186), UDim2.fromOffset(126, 28), "discord", "Discord")
            local premiumBtn, premiumBorder, premiumLabel =
                linkButton(UDim2.fromOffset(162, 186), UDim2.fromOffset(126, 28), "premium key", "Premium")
        
            local footer = text(card, UDim2.fromOffset(264, 12), UDim2.fromOffset(24, 238),
                cfg.footer, FONT_DATA, 9.5, C.dim)
            footer.TextTransparency = 1
        
            -- ============================================== right: key entry
            local vline = make("Frame", {
                Size = UDim2.fromOffset(1, 224),
                Position = UDim2.fromOffset(304, 24),
                BackgroundColor3 = C.hairline,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 3,
            }, card)
        
            local inputBox = make("Frame", {
                Name = "Slot",
                Size = UDim2.fromOffset(368, 46),
                Position = UDim2.fromOffset(328, 40),
                BackgroundColor3 = C.input,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 3,
            }, card)
            corner(inputBox, 3)
            local slotBorder = border(inputBox, C.hairline, 1, 1)
        
            local input = make("TextBox", {
                Name = "Key",
                Size = UDim2.new(1, -28, 1, 0),
                Position = UDim2.fromOffset(14, 0),
                BackgroundTransparency = 1,
                Text = cfg.savedKey or "",
                PlaceholderText = "paste the key",
                PlaceholderColor3 = Color3.fromRGB(104, 110, 122),
                ClearTextOnFocus = false,
                Font = FONT_DATA,
                TextSize = 14,
                TextColor3 = C.ink,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 4,
            }, inputBox)
        
            -- progress hairline under the slot, 0-wide until a check runs
            local progress = make("Frame", {
                Name = "Progress",
                Size = UDim2.new(0, 0, 0, 1),
                Position = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = accent,
                BorderSizePixel = 0,
                ZIndex = 5,
            }, inputBox)
        
            hook(input.Focused, function()
                tween(slotBorder, 0.1, { Color = accent, Transparency = 0.15 })
            end)
            hook(input.FocusLost, function()
                tween(slotBorder, 0.12, { Color = C.hairline, Transparency = 0 })
            end)
        
            -- ---- buttons: hover is a colour change, never a fade
            local getBtn = make("TextButton", {
                Name = "GetKey",
                Size = UDim2.fromOffset(132, 40),
                Position = UDim2.fromOffset(328, 100),
                BackgroundColor3 = C.input,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 4,
            }, card)
            corner(getBtn, 4)
            local getBorder = border(getBtn, C.edge, 1, 1)
            local getLabel = text(getBtn, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "get key", FONT_DATA, 11.5, C.ink)
            getLabel.TextXAlignment = Enum.TextXAlignment.Center
            getLabel.TextTransparency = 1
            getLabel.ZIndex = 5
        
            -- the one bright element on the screen
            local applyBtn = make("TextButton", {
                Name = "Apply",
                Size = UDim2.fromOffset(224, 40),
                Position = UDim2.fromOffset(472, 100),
                BackgroundColor3 = accent,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 4,
            }, card)
            corner(applyBtn, 4)
            local applyLabel = text(applyBtn, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "Apply key", FONT_DISPLAY, 15, C.onAccent)
            applyLabel.TextXAlignment = Enum.TextXAlignment.Center
            applyLabel.TextTransparency = 1
            applyLabel.ZIndex = 5
        
            local status = text(card, UDim2.fromOffset(368, 14), UDim2.fromOffset(328, 150), "", FONT_DATA, 10.5, C.dim)
            status.TextTransparency = 1
        
            -- steps: plain instructions, no "unlock" wording
            local stepLines = {
                "1  get key, finish the ad",
                "2  copy the key it shows",
                "3  paste it above, press apply key",
            }
            local steps = {}
            for i = 1, 3 do
                steps[i] = text(card, UDim2.fromOffset(368, 14), UDim2.fromOffset(328, 182 + (i - 1) * 18),
                    stepLines[i], FONT_DATA, 10, Color3.fromRGB(130, 136, 148))
                steps[i].TextTransparency = 1
            end
        
            local function setStatus(value, color)
                status.Text = value or ""
                status.TextColor3 = color or C.dim
                tween(status, 0.15, { TextTransparency = 0 })
            end
        
            -- ---- validation flow
            local busy = false
            local sweepTween = nil
            local function killSweep()
                if sweepTween then
                    pcall(function()
                        sweepTween:Cancel()
                    end)
                    sweepTween = nil
                end
            end
            local function beginProgress()
                killSweep()
                progress.BackgroundColor3 = accent
                progress.Size = UDim2.new(0, 0, 0, 1)
                sweepTween = tween(progress, 0.8, { Size = UDim2.new(1, 0, 0, 1) }, Enum.EasingStyle.Linear)
            end
            local function completeProgress(color)
                killSweep()
                progress.BackgroundColor3 = color or C.accept
                tween(progress, 0.1, { Size = UDim2.new(1, 0, 0, 1) })
            end
            local function clearProgress(color)
                killSweep()
                progress.BackgroundColor3 = color or accent
                tween(progress, 0.14, { Size = UDim2.new(0, 0, 0, 1) })
            end
        
            local function reject(msg)
                clearProgress(C.reject)
                setStatus("rejected: " .. tostring(msg or "key not accepted"), C.reject)
                tween(slotBorder, 0.1, { Color = C.reject })
                task.spawn(function()
                    for _, dx in ipairs({ -3, 3, -2, 2, 0 }) do
                        if dead then
                            return
                        end
                        tween(card, 0.04, { Position = UDim2.new(0.5, dx, 0.5, 0) }, Enum.EasingStyle.Linear)
                        task.wait(0.04)
                    end
                end)
                task.delay(1.2, function()
                    if not dead then
                        tween(slotBorder, 0.2, { Color = C.hairline })
                    end
                end)
            end
        
            local function accept()
                completeProgress(C.accept)
                setStatus("key accepted", C.accept)
                applyLabel.Text = "ACCEPTED"
                tween(applyBtn, 0.15, { BackgroundColor3 = C.accept })
                tween(applyLabel, 0.15, { TextColor3 = Color3.fromRGB(12, 24, 16) })
                task.delay(0.35, function()
                    if dead then
                        return
                    end
                    tween(overlay, 0.15, { BackgroundTransparency = 1 })
                    tween(card, 0.15, { BackgroundTransparency = 1 })
                    task.wait(0.16)
                    destroy()
                    if cfg.onSuccess then
                        task.spawn(cfg.onSuccess)
                    end
                end)
            end
        
            local function attempt(key, quiet)
                if dead or busy then
                    return
                end
                key = string.gsub(tostring(key or ""), "%s+", "")
                if #key == 0 then
                    setStatus("paste a key first", C.reject)
                    return
                end
                busy = true
                setStatus("checking", C.dim)
                beginProgress()
                tween(applyBtn, 0.1, { BackgroundTransparency = 0.25 })
                local okCall, ok, msg = pcall(function()
                    return cfg.validate(key)
                end)
                busy = false
                if dead then
                    return
                end
                tween(applyBtn, 0.12, { BackgroundTransparency = 0 })
                if not okCall then
                    reject("validation error")
                    return
                end
                if ok then
                    if cfg.storeKey then
                        pcall(cfg.storeKey, key)
                    end
                    accept()
                else
                    if quiet then
                        clearProgress(C.dim)
                        if msg and #msg > 0 then
                            setStatus(msg, C.dim)
                        end
                    else
                        reject(msg)
                    end
                end
            end
        
            -- ---- interactions
            local function copyLink(url, what)
                if type(url) ~= "string" or #url == 0 then
                    setStatus("no link set", C.reject)
                    return
                end
                if type(setclipboard) == "function" then
                    pcall(setclipboard, url)
                    setStatus(what .. " link copied", accent)
                else
                    setStatus(url, C.dim)
                end
            end
        
            local function linkHover(btn, st, on)
                tween(st, 0.08, { Color = on and accent or C.edge }, Enum.EasingStyle.Linear)
                tween(btn, 0.08, { BackgroundTransparency = on and 0.82 or 1 }, Enum.EasingStyle.Linear)
            end
        
            -- press feedback: the button drops 1px under the cursor and comes back
            local function pressFx(btn)
                local bx, by = btn.Position.X, btn.Position.Y
                local function up()
                    btn.Position = UDim2.new(bx.Scale, bx.Offset, by.Scale, by.Offset)
                end
                hook(btn.MouseButton1Down, function()
                    btn.Position = UDim2.new(bx.Scale, bx.Offset, by.Scale, by.Offset + 1)
                end)
                hook(btn.MouseButton1Up, up)
                hook(btn.MouseLeave, up)
            end
        
            pressFx(discordBtn)
            pressFx(premiumBtn)
            pressFx(getBtn)
            pressFx(applyBtn)
        
            hook(discordBtn.MouseEnter, function()
                linkHover(discordBtn, discordBorder, true)
            end)
            hook(discordBtn.MouseLeave, function()
                linkHover(discordBtn, discordBorder, false)
            end)
            hook(discordBtn.MouseButton1Click, function()
                copyLink(cfg.discord, "discord")
            end)
        
            hook(premiumBtn.MouseEnter, function()
                linkHover(premiumBtn, premiumBorder, true)
            end)
            hook(premiumBtn.MouseLeave, function()
                linkHover(premiumBtn, premiumBorder, false)
            end)
            hook(premiumBtn.MouseButton1Click, function()
                copyLink(cfg.premium, "premium key")
            end)
        
            hook(getBtn.MouseEnter, function()
                tween(getBorder, 0.08, { Color = accent }, Enum.EasingStyle.Linear)
                tween(getBtn, 0.08, { BackgroundTransparency = 0.82 }, Enum.EasingStyle.Linear)
            end)
            hook(getBtn.MouseLeave, function()
                tween(getBorder, 0.08, { Color = C.edge }, Enum.EasingStyle.Linear)
                tween(getBtn, 0.08, { BackgroundTransparency = 1 }, Enum.EasingStyle.Linear)
            end)
            hook(getBtn.MouseButton1Click, function()
                local url = nil
                if cfg.getKeyUrl then
                    local ok, v = pcall(cfg.getKeyUrl)
                    if ok and type(v) == "string" and #v > 0 then
                        url = v
                    end
                end
                if url then
                    copyLink(url, "key")
                else
                    setStatus("no key link yet, try again", C.reject)
                end
            end)
        
            hook(applyBtn.MouseEnter, function()
                tween(applyBtn, 0.08, { BackgroundColor3 = C.accentHot }, Enum.EasingStyle.Linear)
            end)
            hook(applyBtn.MouseLeave, function()
                tween(applyBtn, 0.08, { BackgroundColor3 = accent }, Enum.EasingStyle.Linear)
            end)
            hook(applyBtn.MouseButton1Click, function()
                attempt(input.Text, false)
            end)
            hook(input.FocusLost, function(enterPressed)
                if enterPressed then
                    attempt(input.Text, false)
                end
            end)
        
            -- ---- entrance: the panel rises 14px, then the content assembles in
            --      reading order. Staggered so the gate reads as "built", not "pasted".
            card.Position = UDim2.new(0.5, 0, 0.5, 14)
            tween(overlay, 0.2, { BackgroundTransparency = 0.32 })
            tween(card, 0.26, { BackgroundTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })
            tween(cardBorder, 0.28, { Transparency = 0 })
        
            local stages = {
                { 0.05, brand, { TextTransparency = 0 } },
                { 0.08, title, { TextTransparency = 0 } },
                { 0.12, subtitle, { TextTransparency = 0 } },
                { 0.16, hairTop, { BackgroundTransparency = 0 } },
                { 0.18, avatar, { ImageTransparency = 0, BackgroundTransparency = 0 } },
                { 0.20, avatarRing, { Transparency = 0.55 } },
                { 0.21, who, { TextTransparency = 0 } },
                { 0.24, execLine, { TextTransparency = 0 } },
                { 0.26, gameLine, { TextTransparency = 0 } },
                { 0.30, discordBorder, { Transparency = 0.4 } },
                { 0.31, discordLabel, { TextTransparency = 0 } },
                { 0.34, premiumBorder, { Transparency = 0.4 } },
                { 0.35, premiumLabel, { TextTransparency = 0 } },
                { 0.38, footer, { TextTransparency = 0 } },
                { 0.10, vline, { BackgroundTransparency = 0 } },
                { 0.12, inputBox, { BackgroundTransparency = 0 } },
                { 0.15, slotBorder, { Transparency = 0 } },
                { 0.19, getBorder, { Transparency = 0 } },
                { 0.20, getLabel, { TextTransparency = 0 } },
                { 0.24, applyBtn, { BackgroundTransparency = 0 } },
                { 0.25, applyLabel, { TextTransparency = 0 } },
                { 0.44, steps[1], { TextTransparency = 0 } },
                { 0.48, steps[2], { TextTransparency = 0 } },
                { 0.52, steps[3], { TextTransparency = 0 } },
            }
            for _, s in ipairs(stages) do
                local delay, obj, props = s[1], s[2], s[3]
                task.delay(delay, function()
                    if not dead and obj and obj.Parent then
                        tween(obj, 0.22, props)
                    end
                end)
            end
        
            -- ---- fit to small viewports
            local function fit()
                if dead then
                    return
                end
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                local s = math.min(vp.X / (W + 80), vp.Y / (H + 70))
                scale.Scale = math.clamp(s, 0.55, 1)
            end
            fit()
            local cam = workspace.CurrentCamera
            if cam then
                hook(cam:GetPropertyChangedSignal("ViewportSize"), fit)
            end
        
            if cfg.savedKey and #cfg.savedKey > 0 then
                task.delay(0.4, function()
                    if not dead then
                        attempt(cfg.savedKey, true)
                    end
                end)
            end
        
            return {
                instance = sc,
                destroy = destroy,
                submit = function()
                    attempt(input.Text, false)
                end,
            }
        end
        
        return KeyGate
        end)()
        -- <<< EXLUMIAA KEY GATE <<<
        local handle = Gate.open({
            title = "Exlumiaa Hub",
            brand = "SNIPE FOR ANIMALS",
            guiName = "SnipeForAnimalsKeyGate",
            savedKey = ksReadStore(),
            validate = ksValidate,
            getKeyUrl = ksGetKeyLink,
            storeKey = ksWriteStore,
            onSuccess = onSuccess,
        })
        if not handle then
            return nil
        end
        return {
            Parent = handle.instance and handle.instance.Parent,
            Destroy = function()
                handle.destroy()
            end,
        }
    end

    do
        local storeKey = ksReadStore()
        local unlocked = false
        if storeKey then
            local okVal = ksValidate(storeKey)
            if okVal then
                unlocked = true
                _G._hubKeyValidated = true
            end
        end
        if not unlocked then
            local gateDone = false
            local gui = ksShowGate(function() gateDone = true end)

            while not gateDone do
                if stale() then
                    pcall(function() gui:Destroy() end)
                    return
                end
                if not gui or not gui.Parent then
                    gui = ksShowGate(function() gateDone = true end)
                end
                task.wait(0.1)
            end
            if gui and gui.Parent then
                pcall(function() gui:Destroy() end)
            end
        end
    end
end

local Config = {
    autoSnipe = false,
    autoLine = true,
    priority = "Best tier",
    maxDistance = 1500,
    delay = 0.32,
    esp = false,
    espNames = true,
    rarity = {},
    autoTrain = false,
    autoBoost = true,
    autoAfkUpgrade = false,
    autoFarmUpgrade = false,
    upgradeReserve = 100000,
    autoGun = false,
    gunReserve = 0,
    autoEquip = true,
    autoSellAll = false,
    autoSellUnequipped = false,
    autoChest = false,
    autoOffline = false,
    antiAfk = true,
}

local TIER_RANK = {
    Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5,
    Mystery = 6, Cosmic = 7, Divine = 8, Ethereal = 9, Infinite = 10, Ancient = 11,
}
local TIER_LIST = {
    "Common", "Uncommon", "Rare", "Epic", "Legendary",
    "Mystery", "Cosmic", "Divine", "Ethereal", "Infinite", "Ancient",
}
local TIER_COLOR = {
    Common = Color3.fromRGB(190, 190, 190),
    Uncommon = Color3.fromRGB(120, 210, 130),
    Rare = Color3.fromRGB(90, 160, 255),
    Epic = Color3.fromRGB(180, 100, 255),
    Legendary = Color3.fromRGB(255, 170, 60),
    Mystery = Color3.fromRGB(255, 105, 180),
    Cosmic = Color3.fromRGB(80, 220, 220),
    Divine = Color3.fromRGB(255, 215, 0),
    Ethereal = Color3.fromRGB(160, 255, 220),
    Infinite = Color3.fromRGB(255, 255, 255),
    Ancient = Color3.fromRGB(210, 140, 80),
}
for _, tier in ipairs(TIER_LIST) do Config.rarity[tier] = false end

local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local Remotes = RS:WaitForChild("Remotes")
local HerdShoot = Remotes:WaitForChild("HerdShoot")
local AfkUpgrade = Remotes:FindFirstChild("AfkUpgrade")
local AfkBoost = Remotes:FindFirstChild("AfkBoost")
local FarmUpgrade = Remotes:FindFirstChild("FarmUpgrade")
local GunShopBuy = Remotes:FindFirstChild("GunShopBuy")
local GunShopEquip = Remotes:FindFirstChild("GunShopEquip")
local EggAction = Remotes:FindFirstChild("EggAction")
local EggState = Remotes:FindFirstChild("EggState")
local FreeChestClaim = Remotes:FindFirstChild("FreeChestClaim")
local OfflineEarnings = Remotes:FindFirstChild("OfflineEarnings")

local inventoryState
if EggState then
    EggState.OnClientEvent:Connect(function(state)
        if type(state) == "table" then inventoryState = state end
    end)
end
if EggAction then pcall(function() EggAction:FireServer("Sync") end) end

local Shared = RS:FindFirstChild("Shared")
local Creatures, Herd, ScopeReach, GunShop
pcall(function() Creatures = require(Shared:WaitForChild("Creatures")) end)
pcall(function() Herd = require(Shared:WaitForChild("Herd")) end)
pcall(function() ScopeReach = require(Shared:WaitForChild("ScopeReach")) end)
pcall(function() GunShop = require(Shared:WaitForChild("GunShop")) end)

local ANIMALS = {}
if Creatures and type(Creatures.index) == "function" then
    local ok, list = pcall(Creatures.index)
    if ok and type(list) == "table" then
        for _, a in ipairs(list) do
            if type(a) == "table" and a.name then
                ANIMALS[a.name] = { tier = a.tier or "Common", shown = a.shown or a.name, stage = a.stage }
            end
        end
    end
end

local function tierOf(name)
    local a = ANIMALS[name]
    return a and a.tier or "Common"
end

local function lineCFrame()
    if not (ScopeReach and type(ScopeReach.lines) == "function") then return nil end
    local line = ScopeReach.lines()[1]
    if not line then return nil end
    local pos, facing = ScopeReach.lineOf(line)
    local p = Vector3.new(pos.X, pos.Y + 3, pos.Z)
    return CFrame.lookAt(p, Vector3.new(p.X + facing.X, p.Y, p.Z + facing.Z))
end

local function getTargets()
    local w = WS:FindFirstChild("HerdView")
    local h = hrp()
    if not (w and h) then return {} end
    local out = {}
    for _, m in ipairs(w:GetChildren()) do
        local hit = m:FindFirstChild("Hitbox")
        local id = m:GetAttribute("HerdId")
        if hit and hit:IsA("BasePart") and id then
            local tier = tierOf(m.Name)
            local dist = (hit.Position - h.Position).Magnitude
            local reachable = true
            if ScopeReach and type(ScopeReach.canShoot) == "function" then
                local ok, can = pcall(ScopeReach.canShoot, LP, hit.Position.Z)
                reachable = ok and can
            end
            local maxZ
            if ScopeReach and type(ScopeReach.zoomOf) == "function" and type(ScopeReach.edge) == "function" then
                local ok, z = pcall(function() return ScopeReach.edge(ScopeReach.zoomOf(LP)) end)
                if ok and type(z) == "number" then maxZ = z end
            end
            if reachable and (not maxZ or hit.Position.Z < maxZ - 1)
                and dist <= Config.maxDistance and Config.rarity[tier] ~= false then
                out[#out + 1] = {
                    model = m, id = id, name = m.Name, tier = tier,
                    hit = hit, dist = dist, rank = TIER_RANK[tier] or 1,
                }
            end
        end
    end
    return out
end

local function pickTarget()
    local list = getTargets()
    local best
    for _, t in ipairs(list) do
        if not best then
            best = t
        elseif Config.priority == "Nearest" then
            if t.dist < best.dist then best = t end
        else
            if t.rank > best.rank or (t.rank == best.rank and t.dist < best.dist) then
                best = t
            end
        end
    end
    return best
end

local function fire()
    local target = pickTarget()
    if not target then return false end
    local h = hrp()
    if not h then return false end

    if Config.autoLine then
        local lc = lineCFrame()
        if lc and (h.Position - lc.Position).Magnitude > 0.5 then
            h.CFrame = lc
            task.wait(0.25)
        end
    end

    local pos = target.hit.Position
    h.CFrame = CFrame.lookAt(h.Position, Vector3.new(pos.X, h.Position.Y, pos.Z))
    HerdShoot:FireServer(target.id)
    return true
end

-- ESP
local espPool = {}
local function drawAt(i)
    local e = espPool[i]
    if e then return e end
    local ok, box = pcall(function() return Drawing.new("Square") end)
    if not ok or not box then return nil end
    local name = Drawing.new("Text")
    box.Thickness = 1
    box.Filled = false
    box.Visible = false
    name.Size = 13
    name.Center = true
    name.Outline = true
    name.Visible = false
    e = { box = box, name = name }
    espPool[i] = e
    return e
end

local function hideEsp()
    for _, e in pairs(espPool) do
        if e.box then e.box.Visible = false end
        if e.name then e.name.Visible = false end
    end
end

local function updateEsp()
    if not Config.esp then hideEsp() return end
    local cam = WS.CurrentCamera
    if not cam then return end
    local list = getTargets()
    table.sort(list, function(a, b) return a.dist < b.dist end)
    local n = math.min(#list, 40)
    for i = 1, n do
        local t = list[i]
        local e = drawAt(i)
        if e then
            local top = cam:WorldToViewportPoint(t.hit.Position + Vector3.new(0, t.hit.Size.Y * 0.5, 0))
            local bot = cam:WorldToViewportPoint(t.hit.Position - Vector3.new(0, t.hit.Size.Y * 0.5, 0))
            if top.Z > 0 and bot.Z > 0 then
                local hpx = math.abs(bot.Y - top.Y)
                if hpx >= 5 and hpx < 2500 then
                    local wpx = math.max(5, hpx * 0.55)
                    local x = (top.X + bot.X) * 0.5 - wpx * 0.5
                    local color = TIER_COLOR[t.tier] or Color3.new(1, 1, 1)
                    e.box.Visible = true
                    e.box.Color = color
                    e.box.Position = Vector2.new(x, top.Y)
                    e.box.Size = Vector2.new(wpx, hpx)
                    if Config.espNames then
                        e.name.Visible = true
                        e.name.Text = t.name .. " [" .. t.tier .. "] " .. math.floor(t.dist) .. "m"
                        e.name.Color = color
                        e.name.Position = Vector2.new(x + wpx * 0.5, top.Y - 16)
                    else
                        e.name.Visible = false
                    end
                else
                    e.box.Visible = false
                    e.name.Visible = false
                end
            else
                e.box.Visible = false
                e.name.Visible = false
            end
        end
    end
    for i = n + 1, #espPool do
        local e = espPool[i]
        if e.box then e.box.Visible = false end
        if e.name then e.name.Visible = false end
    end
end

-- AFK / training
local function afkPart()
    local stations = WS:FindFirstChild("AfkStations")
    local mine = stations and stations:FindFirstChild(tostring(LP.UserId))
    if not mine then return nil end
    local zone = mine:FindFirstChild("Zone")
    return (zone and zone:FindFirstChildWhichIsA("BasePart", true))
        or mine:FindFirstChildWhichIsA("BasePart", true)
end

local function goAfk()
    local part = afkPart()
    local h = hrp()
    if part and h then
        h.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 0))
    end
end

-- Shop
local function buyBestGun()
    if not (GunShop and GunShop.best) then return end
    local ok, best = pcall(GunShop.best, LP)
    if not ok or type(best) ~= "table" or not best.Id then return end
    local owned = GunShop.owned and GunShop.owned(LP) or {}
    local money = tonumber(LP:GetAttribute("Money")) or 0
    if owned[best.Id] then
        if tostring(LP:GetAttribute("GunId")) ~= tostring(best.Id) then
            pcall(function() GunShopEquip:FireServer(best.Id) end)
        end
    else
        local price = GunShop.price and GunShop.price(LP, best) or math.huge
        if money >= price + Config.gunReserve then
            pcall(function() GunShopBuy:FireServer(best.Id) end)
        end
    end
end

local function petId(v)
    if type(v) == "table" then return v.id or v.Id or v[1] end
    return v
end

local function sellUnequipped()
    if not (EggAction and inventoryState) then return 0 end
    local equipped = {}
    local eq = inventoryState.Equipped
    if type(eq) == "table" then
        if #eq > 0 then
            for _, e in ipairs(eq) do
                local id = petId(e)
                if id then equipped[tostring(id)] = true end
            end
        else
            for k in pairs(eq) do equipped[tostring(k)] = true end
        end
    end
    if next(equipped) == nil then
        local attr = LP:GetAttribute("EquippedPets")
        if type(attr) == "string" then
            for id in string.gmatch(attr, "([^,|]+)|") do equipped[id] = true end
        end
    end
    local pets = inventoryState.Pets
    if type(pets) ~= "table" then return 0 end
    local sold = 0
    local function sell(p, key)
        local id = petId(p) or key
        if id and not equipped[tostring(id)] then
            pcall(function() EggAction:FireServer("Sell", id) end)
            sold += 1
            task.wait(0.08)
        end
    end
    if #pets > 0 then
        for _, p in ipairs(pets) do sell(p) end
    else
        for key, p in pairs(pets) do sell(p, key) end
    end
    return sold
end

-- UI
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/exlumiaa/exlumiaa-hub/main/Oxidelib.lua"))()
Library.ConfigFolder = "exlumiaa/snipe-for-animals"

local Window = Library:CreateWindow({
    Name = "Exlumiaa Hub",
    BrandSubtitle = "Snipe For Animals",
    Title = "Exlumiaa Hub",
    Logo = 72522294315389,
    Folder = "exlumiaa",
    ToggleKey = Enum.KeyCode.RightShift,
    AllowMultiple = false,
    LoadingText = "Exlumiaa Hub",
    LoadingSubtitle = "Snipe For Animals",
    LoadingFooter = "by Exlumiaa Hub",
    StatusText = "Exlumiaa Hub ready",
    GuiName = "ExlumiaaHub",
    Parent = LP:WaitForChild("PlayerGui"),
})

local notify
notify = function(title, content, typ)
    pcall(function() Window:Notify({ Title = title, Content = content, Type = typ or "info", Duration = 3 }) end)
end

local HuntTab = Window:AddTab({ Name = "Hunt", Icon = "zap" })
local VisualTab = Window:AddTab({ Name = "Visuals", Icon = "eye" })
local TrainTab = Window:AddTab({ Name = "Train", Icon = "home" })
local ShopTab = Window:AddTab({ Name = "Shop", Icon = "person" })
local PetsTab = Window:AddTab({ Name = "Pets", Icon = "home" })
local SettingsTab = Window:AddTab({ Name = "Settings", Icon = "settings" })

local HuntSub = HuntTab:AddSubTab("Snipe")
local VisualSub = VisualTab:AddSubTab("ESP")
local TrainSub = TrainTab:AddSubTab("Training")
local ShopSub = ShopTab:AddSubTab("Shop")
local PetsSub = PetsTab:AddSubTab("Pets")
local SettingsSub = SettingsTab:AddSubTab("Settings")

HuntSub:AddSection("Auto Snipe")
HuntSub:AddToggle({ Name = "Auto Snipe", Flag = "sfa_snipe", Default = false,
    Callback = function(v) Config.autoSnipe = v end })
HuntSub:AddToggle({ Name = "Auto Stand On Line", Flag = "sfa_line", Default = true,
    Callback = function(v) Config.autoLine = v end })
HuntSub:AddDropdown({ Name = "Priority", Options = { "Best tier", "Nearest" }, Default = "Best tier",
    Flag = "sfa_priority", Callback = function(v) Config.priority = v end })
HuntSub:AddSlider({ Name = "Max Distance", Min = 50, Max = 4000, Default = 1500, Rounding = 0, Suffix = " studs",
    Flag = "sfa_dist", Callback = function(v) Config.maxDistance = v end })
HuntSub:AddButton({ Name = "Test Shot", Primary = true,
    Callback = function()
        local ok = fire()
        notify("Hunt", ok and "Shot sent" or "No target", ok and "success" or "warning")
    end })

HuntSub:AddSection("Rarity Filter")
local rarityToggles = {}
for _, tier in ipairs(TIER_LIST) do
    local toggle = HuntSub:AddToggle({ Name = tier, Flag = "sfa_r_" .. string.lower(tier), Default = false,
        Callback = function(v) Config.rarity[tier] = v end })
    rarityToggles[tier] = toggle
end
HuntSub:AddButton({ Name = "All Rarities ON", Primary = true,
    Callback = function()
        for tier in pairs(Config.rarity) do Config.rarity[tier] = true end
        for _, el in pairs(rarityToggles) do
            if el and type(el.Set) == "function" then pcall(function() el:Set(true) end) end
        end
        notify("Hunt", "All rarity filters enabled", "success")
    end })

VisualSub:AddSection("Animal ESP")
VisualSub:AddToggle({ Name = "ESP", Flag = "sfa_esp", Default = false,
    Callback = function(v) Config.esp = v end })
VisualSub:AddToggle({ Name = "Names", Flag = "sfa_names", Default = true,
    Callback = function(v) Config.espNames = v end })

TrainSub:AddSection("Training")
TrainSub:AddToggle({ Name = "Auto Train", Flag = "sfa_train", Default = false,
    Callback = function(v) Config.autoTrain = v end })
TrainSub:AddToggle({ Name = "Auto x2 Boost", Flag = "sfa_boost", Default = true,
    Callback = function(v) Config.autoBoost = v end })

TrainSub:AddToggle({ Name = "Auto Upgrade AFK", Flag = "sfa_afkup", Default = false,
    Callback = function(v) Config.autoAfkUpgrade = v end })
TrainSub:AddToggle({ Name = "Auto Upgrade Farm", Flag = "sfa_farmup", Default = false,
    Callback = function(v) Config.autoFarmUpgrade = v end })
TrainSub:AddSlider({ Name = "Upgrade Reserve", Min = 0, Max = 5000000, Default = 100000, Rounding = 0, Suffix = " $",
    Flag = "sfa_reserve", Callback = function(v) Config.upgradeReserve = v end })

ShopSub:AddSection("Guns")
ShopSub:AddToggle({ Name = "Auto Buy Best Gun", Flag = "sfa_gun", Default = false,
    Callback = function(v) Config.autoGun = v end })
ShopSub:AddSlider({ Name = "Gun Reserve", Min = 0, Max = 5000000, Default = 0, Rounding = 0, Suffix = " $",
    Flag = "sfa_gunreserve", Callback = function(v) Config.gunReserve = v end })
ShopSub:AddButton({ Name = "Buy + Equip Best Now", Primary = true,
    Callback = function() buyBestGun() notify("Shop", "Best gun check sent", "info") end })

PetsSub:AddSection("Pets")
PetsSub:AddToggle({ Name = "Auto Equip Best", Flag = "sfa_equip", Default = true,
    Callback = function(v) Config.autoEquip = v end })
PetsSub:AddButton({ Name = "Equip Best Now", Primary = true,
    Callback = function()
        if EggAction then EggAction:FireServer("EquipBest") end
        notify("Pets", "Equip Best sent", "info")
    end })
PetsSub:AddToggle({ Name = "Auto Sell All", Flag = "sfa_sellall", Default = false,
    Callback = function(v) Config.autoSellAll = v end })
PetsSub:AddParagraph({
    Title = "Sell All warning",
    Content = "This sells every pet. There are no keep rules. Leave it off unless you mean it.",
})
PetsSub:AddButton({ Name = "Sell All Now",
    Callback = function()
        if EggAction then EggAction:FireServer("SellAll") end
        notify("Pets", "Sell All sent", "warning")
    end })
PetsSub:AddToggle({ Name = "Auto Sell Unequipped", Flag = "sfa_sellunequipped", Default = false,
    Callback = function(v) Config.autoSellUnequipped = v end })
PetsSub:AddParagraph({
    Title = "Keeps equipped pets",
    Content = "Sells only pets that are not currently equipped.",
})
PetsSub:AddButton({ Name = "Sell Unequipped Now", Primary = true,
    Callback = function()
        if EggAction and not inventoryState then
            EggAction:FireServer("Sync")
            task.wait(0.5)
        end
        local n = sellUnequipped()
        notify("Pets", "Sell Unequipped: " .. tostring(n) .. " pet(s)", "info")
    end })

PetsSub:AddSection("Rewards")
PetsSub:AddToggle({ Name = "Auto Free Chest", Flag = "sfa_chest", Default = false,
    Callback = function(v) Config.autoChest = v end })
PetsSub:AddToggle({ Name = "Auto Offline Earnings", Flag = "sfa_offline", Default = false,
    Callback = function(v) Config.autoOffline = v end })
PetsSub:AddButton({ Name = "Claim Free Chest + Offline",
    Callback = function()
        if FreeChestClaim then FreeChestClaim:FireServer() end
        if OfflineEarnings then OfflineEarnings:FireServer() end
        notify("Rewards", "Claim sent", "info")
    end })

SettingsSub:AddSection("Session")
SettingsSub:AddToggle({ Name = "Anti-AFK", Flag = "sfa_afk", Default = true,
    Callback = function(v) Config.antiAfk = v end })
SettingsSub:AddButton({ Name = "Panic - Disable All", Primary = true,
    Callback = function()
        Config.autoSnipe = false
        Config.esp = false
        Config.autoTrain = false
        Config.autoGun = false
        Config.autoAfkUpgrade = false
        Config.autoFarmUpgrade = false
        Config.autoEquip = false
        Config.autoSellAll = false
        Config.autoSellUnequipped = false
        Config.autoChest = false
        Config.autoOffline = false
        hideEsp()
        notify("Panic", "All automation disabled", "info")
    end })
SettingsSub:AddButton({ Name = "Unload Script", Callback = function()
    alive = false
    hideEsp()
    for _, e in pairs(espPool) do
        if e.box then pcall(function() e.box:Remove() end) end
        if e.name then pcall(function() e.name:Remove() end) end
    end
    pcall(function() Library:DestroyAll() end)
    local gui = game:GetService("CoreGui"):FindFirstChild("ExlumiaaHub")
    if gui then gui:Destroy() end
    local pg = LP:FindFirstChild("PlayerGui")
    local g2 = pg and pg:FindFirstChild("ExlumiaaHub")
    if g2 then g2:Destroy() end
    print("[ExlumiaaHub] Snipe For Animals unloaded")
end })

-- Loops
task.spawn(function()
    while alive do
        if Config.autoSnipe then
            local ok, sent = pcall(fire)
            local waitTime = (Herd and Herd.ShotCooldown or 0.3) + 0.08
            task.wait(ok and sent and waitTime or 0.4)
        else
            task.wait(0.25)
        end
    end
end)

task.spawn(function()
    while alive do
        if Config.autoTrain then
            local h = hrp()
            local part = afkPart()
            if h and part and not LP:GetAttribute("AfkTraining") then
                h.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 0))
            end
        end
        if Config.autoBoost and LP:GetAttribute("AfkTraining") and AfkBoost
            and os.clock() - lastBoost > 2.6 then
            lastBoost = os.clock()
            pcall(function() AfkBoost:FireServer() end)
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while alive do
        if Config.autoGun then
            pcall(buyBestGun)
        end
        task.wait(2)
    end
end)

task.spawn(function()
    while alive do
        if Config.autoEquip and EggAction then
            pcall(function() EggAction:FireServer("EquipBest") end)
        end
        if Config.autoSellAll and EggAction then
            pcall(function() EggAction:FireServer("SellAll") end)
        end
        if Config.autoSellUnequipped and EggAction then
            task.wait(0.2)
            pcall(sellUnequipped)
        end
        if Config.autoChest and FreeChestClaim then
            pcall(function() FreeChestClaim:FireServer() end)
        end
        if Config.autoOffline and OfflineEarnings then
            pcall(function() OfflineEarnings:FireServer() end)
        end
        task.wait(5)
    end
end)

task.spawn(function()
    while alive do
        local money = tonumber(LP:GetAttribute("Money")) or 0
        if money > Config.upgradeReserve then
            if Config.autoAfkUpgrade and AfkUpgrade then pcall(function() AfkUpgrade:FireServer() end) end
            if Config.autoFarmUpgrade and FarmUpgrade then pcall(function() FarmUpgrade:FireServer() end) end
        end
        task.wait(4)
    end
end)

RunService.RenderStepped:Connect(function()
    if not alive then return end
    if not pcall(updateEsp) then hideEsp() end
end)

LP.Idled:Connect(function()
    if not alive or not Config.antiAfk then return end
    pcall(function()
        VIM:CaptureController()
        VIM:ClickButton2(Vector2.new())
    end)
end)

getgenv().__sfa = {
    Config = Config,
    pickTarget = function()
        local t = pickTarget()
        return t and (t.name .. " | " .. t.tier .. " | " .. math.floor(t.dist) .. "m") or nil
    end,
    fire = fire,
    line = function() local c = lineCFrame(); return c and tostring(c.Position) or nil end,
    targets = function() return #getTargets() end,
    afk = afkPart,
    buyBestGun = buyBestGun,
}

notify("Snipe For Animals", "Loaded. Hunt -> Auto Snipe. Test Shot first.", "success")
