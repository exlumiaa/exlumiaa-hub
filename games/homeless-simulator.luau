-- Homeless Simulator - Exlumiaa Hub
-- universe 10773205357 / place 118697556586883
--
-- Client-side only. Auto scrap (teleport + prompt + sell), auto shoeshine
-- (scrub / polish / buff), auto busking (start job + song + rhythm notes).
-- No server exploit; everything drives the normal prompts and remotes.
-- Key gate: Panda Auth. The hub loader validates once and sets _G._hubKeyValidated.

if tostring(game.GameId) ~= "10773205357" then return end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local Workspace = workspace

local Remotes = RS:FindFirstChild("Remotes")
local Kerja = Remotes and Remotes:FindFirstChild("Kerja")
local Minta = Remotes and Remotes:FindFirstChild("Minta")
local Upgrade = Remotes and Remotes:FindFirstChild("Upgrade")
local UpgradeData
pcall(function() UpgradeData = require(RS:WaitForChild("UpgradeData", 5)) end)

local GEN = (tonumber(getgenv().__hsGen) or 0) + 1
getgenv().__hsGen = GEN
local function stale() return (tonumber(getgenv().__hsGen) or 0) ~= GEN end

-- ================================================================
-- KEY SYSTEM (Panda Auth) - same pattern as the other Exlumia Hub games
-- ================================================================
if not _G._hubKeyValidated then
    local PUSL_SERVICE_ID = "exlumiaa"
    local PUSL_LIB_URL = "https://secure.pandauth.com/pv4/lib"
    local KEYSYSTEM_STORE_PATH = "ExlumiaHub/panda_key_homelesssimulator.txt"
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
            brand = "HOMELESS SIMULATOR",
            guiName = "HomelessSimulatorKeyGate",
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

-- ================================================================
-- CONFIG
-- ================================================================
local notify

local Config = {
    autoScrap = false,
    avoidPlayers = true,
    avoidRadius = 50,
    autoShoeshine = false,
    autoShoeshineStart = false,
    autoBusking = false,
    visualClicks = true,
    autoBeg = false,
    autoClaim = false,
    autoUpgrade = false,
    upgradeReserve = 0,
    job = "Pengemis",
    antiAfk = false,
    songId = nil,
    songLabel = nil,
}

-- ================================================================
-- HELPERS
-- ================================================================
local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function hum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function tpTo(part, offset)
    local h = hrp()
    if not h or not part then return false end
    h.CFrame = part.CFrame + (offset or Vector3.new(0, 3, 0))
    return true
end

local function firePrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then return false end
    prompt.HoldDuration = 0
    prompt.RequiresLineOfSight = false
    -- fireproximityprompt is ignored by this game's prompts; the hold input is what the client listens for
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.12)
        prompt:InputHoldEnd()
    end)
end

local function clickButton(btn)
    if not btn or not btn:IsA("GuiButton") or not btn.Visible or not btn.Active then return false end
    if btn.AbsoluteSize.X <= 0 or btn.AbsoluteSize.Y <= 0 then return false end
    local fired = false
    pcall(function()
        if firesignal then
            firesignal(btn.MouseButton1Down)
            firesignal(btn.MouseButton1Click)
            firesignal(btn.Activated)
            fired = true
        end
    end)
    pcall(function()
        if btn.Activate then
            btn:Activate()
            fired = true
        end
    end)
    if not fired then
        pcall(function()
            local x = btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5
            local y = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.08)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
            fired = true
        end)
    end
    return fired
end

local function guiVisible(node)
    while node do
        if node:IsA("GuiObject") then
            if not node.Visible then return false end
        elseif node:IsA("ScreenGui") then
            return node.Enabled
        elseif not node:IsA("GuiBase2d") then
            break
        end
        node = node.Parent
    end
    return true
end

local function playerNear(pos, radius)
    if not Config.avoidPlayers then return false end
    radius = radius or Config.avoidRadius
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local c = p.Character
            local h = c and c:FindFirstChild("HumanoidRootPart")
            local hu = c and c:FindFirstChildOfClass("Humanoid")
            if h and hu and hu.Health > 0 and (h.Position - pos).Magnitude <= radius then
                return true
            end
        end
    end
    return false
end

-- ================================================================
-- CAREER (beg / rewards / upgrades)
-- ================================================================
local JOB_LIST = { "Pengemis", "Pengamen", "Semir", "Badut" }
local MAX_CAREER = 20

local function money()
    local ls = LP:FindFirstChild("leaderstats")
    return (ls and ls:FindFirstChild("Uang") and ls.Uang.Value) or 0
end

local function currentJob()
    return LP:GetAttribute("KerjaPilih")
end

local function jobLevel(job)
    return tonumber(LP:GetAttribute("KerjaLv_" .. job)) or 1
end

local function claimedLevels(job)
    local set = {}
    for n in string.gmatch(LP:GetAttribute("KerjaKlaim_" .. job) or "", "%d+") do
        set[tonumber(n)] = true
    end
    return set
end

local function switchJob(job)
    if Kerja and job and currentJob() ~= job then
        Kerja:FireServer("pilih", job)
    end
end

local function desiredJob()
    local wants = {}
    if Config.autoBeg then wants[#wants + 1] = "Pengemis" end
    if Config.autoBusking then wants[#wants + 1] = "Pengamen" end
    if Config.autoShoeshine then wants[#wants + 1] = "Semir" end
    if #wants == 1 then return wants[1] end
end

local function jobStep()
    local want = desiredJob()
    if want and currentJob() ~= want then switchJob(want) end
end

local function begStep()
    if not Config.autoBeg then return end
    local char = LP.Character
    if not (char and Minta) then return end
    if currentJob() ~= "Pengemis" then return end
    if char:GetAttribute("Mengemis") ~= true then
        Minta:FireServer(true)
    end
end

local function stopBeg()
    local char = LP.Character
    if char and char:GetAttribute("Mengemis") == true and Minta then
        Minta:FireServer(false)
    end
end

local function claimAll()
    if not Kerja then return 0 end
    local fired = 0
    for _, job in ipairs(JOB_LIST) do
        local claimed = claimedLevels(job)
        for level = 2, math.min(jobLevel(job), MAX_CAREER) do
            if not claimed[level] then
                Kerja:FireServer("klaim", job, level)
                fired = fired + 1
                task.wait(0.2)
            end
        end
    end
    return fired
end

local lastClaim = 0

local function claimStep()
    if not Config.autoClaim then return end
    if os.clock() - lastClaim < 10 then return end
    lastClaim = os.clock()
    claimAll()
end

local function buyNextUpgrade()
    if not (UpgradeData and Upgrade) then return nil end
    local ok, owned = pcall(UpgradeData.dariTeks, LP:GetAttribute("Upgrade"))
    if not ok or type(owned) ~= "table" then return nil end
    local budget = money() - Config.upgradeReserve
    if budget <= 0 then return nil end
    local best, bestPrice
    for id, node in pairs(UpgradeData.NODE) do
        local price = tonumber(node.harga)
        if price and price <= budget
            and not UpgradeData.punya(owned, id)
            and UpgradeData.terbuka(owned, id)
            and (not bestPrice or price < bestPrice) then
            best, bestPrice = id, price
        end
    end
    if best then
        pcall(function() Upgrade:InvokeServer("beli", best) end)
    end
    return best
end

local function upgradeStep()
    if Config.autoUpgrade then buyNextUpgrade() end
end

-- ================================================================
-- SCRAP
-- ================================================================
local function sack()
    local cur = tonumber(LP:GetAttribute("Karung")) or 0
    local max = 10 + (tonumber(LP:GetAttribute("BonusKarung")) or 0)
    return cur, max
end

local function sackFull()
    local cur, max = sack()
    return cur ~= nil and max ~= nil and max > 0 and cur >= max
end

local function hideFullToast()
    local toast = PG:FindFirstChild("RongsokToast")
    if not toast then return end
    for _, d in ipairs(toast:GetDescendants()) do
        if d:IsA("TextLabel") and string.find(string.upper(d.Text), "KARUNG PENUH") then
            d.Visible = false
            d.Text = ""
        end
    end
end

local function promptPart(prompt)
    local node = prompt.Parent
    if not node then return nil end
    if node:IsA("BasePart") then return node end
    if node:IsA("Attachment") then
        return node.Parent and node.Parent:IsA("BasePart") and node.Parent or nil
    end
    if node:IsA("Model") then
        return node.PrimaryPart or node:FindFirstChildWhichIsA("BasePart", true)
    end
    return node:FindFirstChildWhichIsA("BasePart", true)
end

local function tokoUI()
    return PG:FindFirstChild("TokoUI")
end

local function tokoVisible()
    local ui = tokoUI()
    if not ui then return false end
    if ui:IsA("ScreenGui") and not ui.Enabled then return false end
    local image = ui:FindFirstChild("ImageLabel")
    return image and image:IsA("GuiObject") and image.Visible or false
end

local function depositButton()
    local ui = tokoUI()
    if not ui then return nil end
    local image = ui:FindFirstChild("ImageLabel")
    local frame = image and image:FindFirstChild("Frame")
    local inner = frame and frame:FindFirstChild("ImageLabel")
    local direct = inner and inner:FindFirstChild("ImageButton")
    if direct and direct:IsA("GuiButton") and direct.Visible then return direct end
    local label = inner and inner:FindFirstChild("TextLabel")
    if label and label:IsA("TextLabel") and label.Visible then
        local node = label.Parent
        for _ = 1, 4 do
            if not node then break end
            if node:IsA("GuiButton") then return node end
            local btn = node:FindFirstChildWhichIsA("GuiButton", true)
            if btn then return btn end
            node = node.Parent
        end
    end
    for _, d in ipairs(ui:GetDescendants()) do
        if d:IsA("GuiButton") and d.Visible then
            local l = d:FindFirstChildWhichIsA("TextLabel", true)
            if l and string.find(string.lower(tostring(l.Text)), "setor") then return d end
        end
    end
    return nil
end

local function closeToko()
    local ui = tokoUI()
    local image = ui and ui:FindFirstChild("ImageLabel")
    local btn = image and image:FindFirstChild("ImageButton")
    if btn and btn:IsA("GuiButton") then clickButton(btn) end
end

local function sellScrap()
    local h = hrp()
    if not h then return end
    local best, bestDist
    for _, prompt in ipairs(Workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled
            and tostring(prompt.ActionText) == "Setor Rongsok" then
            local part = promptPart(prompt)
            if part then
                local dist = (part.Position - h.Position).Magnitude
                if not bestDist or dist < bestDist then best, bestDist = prompt, dist end
            end
        end
    end
    if not best then return end
    local part = promptPart(best)
    if not part then return end
    h.CFrame = part.CFrame + Vector3.new(0, 3, 0)
    task.wait(0.5)
    firePrompt(best)
    local t0 = os.clock()
    while not tokoVisible() and os.clock() - t0 < 3 do task.wait(0.2) end
    if tokoVisible() then
        task.wait(0.5)
        local btn = depositButton()
        if btn then clickButton(btn) end
        task.wait(0.8)
        closeToko()
        task.wait(0.3)
    end
    hideFullToast()
end

local function scrapStep()
    if not Config.autoScrap then return end
    if sackFull() then
        sellScrap()
        return
    end
    local root = Workspace:FindFirstChild("Rongsok")
    local h = hrp()
    if not (root and h) then return end
    local best, bestDist
    for _, prompt in ipairs(root:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
            local part = promptPart(prompt)
            if part and not playerNear(part.Position) then
                local dist = (part.Position - h.Position).Magnitude
                if not bestDist or dist < bestDist then best, bestDist = prompt, dist end
            end
        end
    end
    if not best then return end
    local part = promptPart(best)
    if not part then return end
    h.CFrame = part.CFrame + Vector3.new(0, 3, 0)
    task.wait(0.15)
    firePrompt(best)
    task.wait(0.8)
    if sackFull() then sellScrap() end
end

-- ================================================================
-- SHOESHINE
-- ================================================================
local KEY = { A = Enum.KeyCode.A, D = Enum.KeyCode.D, SPACE = Enum.KeyCode.Space }

local function sendKey(down, key)
    pcall(function() VIM:SendKeyEvent(down, key, false, game) end)
end

local function tapKey(key)
    sendKey(true, key)
    task.wait(0.02)
    sendKey(false, key)
end

local function shoeshinePanel()
    local gui = PG:FindFirstChild("SemirGui")
    local wadah = gui and gui:FindFirstChild("Wadah")
    return wadah and wadah:FindFirstChild("PanelGosok")
end

local function shoeshineParts(panel)
    local image = panel:FindFirstChild("ImageLabel")
    return {
        panel = panel,
        bar = image and image:FindFirstChild("Frame"),
        green = image and image:FindFirstChild("ZonaHijau"),
        needle = image and image:FindFirstChild("Jarum"),
        left = panel:FindFirstChild("TombolKiriN"),
        hold = panel:FindFirstChild("TombolTahanN"),
        rub = panel:FindFirstChild("TombolGosokN"),
    }
end

local function barDone(bar)
    return bar and bar.Size.X.Offset >= 261
end

local function scrubStep(p)
    if not (p.left and guiVisible(p.left)) then return false end
    for i = 1, 12 do
        if not Config.autoShoeshine or not guiVisible(p.left) then break end
        tapKey(i % 2 == 1 and KEY.A or KEY.D)
        task.wait(0.03)
    end
    return true
end

local function polishStep(p)
    if not (p.hold and guiVisible(p.hold)) then return false end
    sendKey(true, KEY.SPACE)
    local t0 = os.clock()
    while Config.autoShoeshine and p.hold and guiVisible(p.hold) and os.clock() - t0 < 1.05 do
        RunService.Heartbeat:Wait()
    end
    sendKey(false, KEY.SPACE)
    task.wait(0.45)
    return true
end

local function buffStep(p)
    if not (p.rub and guiVisible(p.rub)) then return false end
    -- the needle follows taps in the last second; ~5.5 taps/s sits inside the 3.2-7.5 zone
    local t0 = os.clock()
    while Config.autoShoeshine and p.rub and guiVisible(p.rub) and os.clock() - t0 < 6 do
        tapKey(KEY.SPACE)
        task.wait(0.16)
    end
    return true
end

local function startShoeshine()
    local gui = PG:FindFirstChild("SemirGui")
    local wadah = gui and gui:FindFirstChild("Wadah")
    local btn = wadah and wadah:FindFirstChild("SemirBesarN", true)
    if btn and btn.Visible then return clickButton(btn) end
    return false
end

local function shoeshineStep()
    local panel = shoeshinePanel()
    if not panel or not guiVisible(panel) then return end
    local p = shoeshineParts(panel)
    if p.left and guiVisible(p.left) then
        scrubStep(p)
    elseif p.hold and p.green and guiVisible(p.hold) then
        polishStep(p)
    elseif p.rub and p.green and p.needle and guiVisible(p.rub) then
        buffStep(p)
    end
end

-- ================================================================
-- BUSKING
-- ================================================================
local BuskingData
pcall(function()
    local module = RS:WaitForChild("NgamenOsuData", 5)
    if module then BuskingData = require(module) end
end)

local Songs, SongIds = {}, {}

local function songLabel(song, names)
    return string.format("%s (%s)%s",
        tostring(song.judul),
        tostring(names[song.tingkat] or song.tingkat),
        song.boombox and " [Boombox]" or "")
end

local function buildSongs()
    table.clear(Songs)
    table.clear(SongIds)
    if BuskingData and type(BuskingData.LAGU) == "table" then
        local names = BuskingData.NAMA_TINGKAT or {}
        for _, song in ipairs(BuskingData.LAGU) do
            local label = songLabel(song, names)
            Songs[#Songs + 1] = label
            SongIds[label] = song.id
        end
    end
    if #Songs == 0 then Songs[1] = "(Busking unavailable)" end
end

local function pickDefaultSong()
    if not (BuskingData and type(BuskingData.LAGU) == "table") then return end
    local names = BuskingData.NAMA_TINGKAT or {}
    for _, song in ipairs(BuskingData.LAGU) do
        if not song.boombox or LP:GetAttribute("Boombox") == true then
            Config.songLabel = songLabel(song, names)
            Config.songId = song.id
            return
        end
    end
end

buildSongs()
pickDefaultSong()
if not Config.songLabel then Config.songLabel = Songs[1] end

local function buskingRemote()
    local remotes = RS:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("Ngamen")
end

local rhythm = { chart = nil, key = nil, idx = 1, heads = {}, songId = nil, level = 1, mel = 0.22, bpm = 120 }
local refire = {}

local function songTime()
    local gui = PG:FindFirstChild("NgamenOsuGui")
    local sound = gui and gui:FindFirstChild("LaguOsu", true)
    if sound and sound:IsA("Sound") and sound.IsPlaying and sound.TimePosition > 0 then
        return sound.TimePosition
    end
    local char = LP.Character
    local startedAt = char and char:GetAttribute("NgamenMulai")
    if type(startedAt) == "number" then
        return Workspace:GetServerTimeNow() - startedAt
    end
    return nil
end

local function loadChart()
    if not (BuskingData and type(BuskingData.daftar) == "function") then return false end
    local char = LP.Character
    if not char then return false end
    local id = char:GetAttribute("NgamenLagu")
    local startedAt = char:GetAttribute("NgamenMulai")
    local level = math.clamp(math.floor(tonumber(char:GetAttribute("NgamenTingkat")) or 1), 0, 3)
    local key = tostring(id) .. ":" .. tostring(level) .. ":" .. tostring(startedAt)
    if key == rhythm.key and rhythm.chart then return true end

    local ok, notes = pcall(BuskingData.daftar, id, level)
    if not ok or type(notes) ~= "table" or #notes == 0 then return false end
    local song = BuskingData.lagu and BuskingData.lagu(id)
    local mel = 0.22
    pcall(function()
        local _, _, value = BuskingData.jendela(level)
        if tonumber(value) then mel = tonumber(value) end
    end)

    rhythm.chart, rhythm.key = notes, key
    rhythm.songId, rhythm.level = id, level
    rhythm.mel = mel
    rhythm.bpm = song and tonumber(song.bpm) or 120
    rhythm.idx = 1
    rhythm.heads = {}
    refire = {}

    local now = songTime()
    if now then
        while rhythm.idx <= #notes and (notes[rhythm.idx].t + rhythm.mel) < now do
            rhythm.idx = rhythm.idx + 1
        end
    end
    return true
end

local function fireNote(note, i)
    local remote = buskingRemote()
    if not remote then return end
    local jenis = note.jenis or 0
    pcall(function()
        if jenis == 0 then
            local err = (math.random() * 2 - 1) * 0.012
            remote:FireServer("ketukOsu", i, 2, err)
        elseif jenis == 1 then
            local parts = BuskingData.bagianSlider(note, rhythm.bpm)
            if type(parts) == "table" and #parts > 0 then
                local value = 2
                if BuskingData.nilaiBagian then
                    local okValue, v = pcall(BuskingData.nilaiBagian, #parts, #parts)
                    if okValue and tonumber(v) then value = tonumber(v) end
                end
                remote:FireServer("ketukOsu", i, value, string.rep("1", #parts))
            end
        elseif jenis == 2 then
            local spins = BuskingData.putaranPerlu(note, rhythm.level)
            local ok, maks = pcall(BuskingData.putaranMaks, note)
            if ok and type(maks) == "number" and maks > (spins or 0) then
                spins = math.floor(maks)
            end
            local value = 2
            if BuskingData.nilaiSpinner then
                local okValue, v = pcall(BuskingData.nilaiSpinner, spins, spins)
                if okValue and tonumber(v) then value = tonumber(v) end
            end
            remote:FireServer("ketukOsu", i, value, spins)
        end
    end)
end

local function rhythmStep()
    local char = LP.Character
    if not char then return end
    if char:GetAttribute("NgamenLagu") == nil or char:GetAttribute("NgamenMulai") == nil then return end
    if not loadChart() then return end
    local now = songTime()
    if not now then return end

    for i = #refire, 1, -1 do
        local r = refire[i]
        if now >= r.at then
            fireNote(r.note, r.i)
            table.remove(refire, i)
        end
    end

    local function deadline(note)
        if (note.jenis or 0) == 0 then return note.t + rhythm.mel end
        return note.t + (note.dur or 0) + 0.25
    end
    while rhythm.idx <= #rhythm.chart and deadline(rhythm.chart[rhythm.idx]) < now do
        rhythm.idx = rhythm.idx + 1
    end

    local note = rhythm.chart[rhythm.idx]
    if not note then return end
    local jenis = note.jenis or 0
    -- sliders and spinners are scored at the end of their window
    local fireAt = jenis == 0 and note.t or (note.t + (note.dur or 0) + 0.02)
    if now >= fireAt then
        fireNote(note, rhythm.idx)
        local base = note.t + (jenis == 0 and rhythm.mel or (note.dur or 0))
        table.insert(refire, { at = base + 0.25, note = note, i = rhythm.idx })
        rhythm.idx = rhythm.idx + 1
    end
end

local lastRequest, lastWarn = 0, 0

local function warnBusking(text)
    if os.clock() - lastWarn < 10 then return end
    lastWarn = os.clock()
    if notify then notify("Busking", text, "warning") end
end

local function buskingStep()
    if not (Config.autoBusking and BuskingData) then return end
    local char = LP.Character
    local remote = buskingRemote()
    if not (char and remote) then return end

    local startedAt = char:GetAttribute("NgamenMulai")
    if type(startedAt) == "number" then
        local songId = char:GetAttribute("NgamenLagu")
        local song = BuskingData.lagu and BuskingData.lagu(songId)
        local dur = song and tonumber(song.dur)
        if not dur or Workspace:GetServerTimeNow() - startedAt <= dur + 3 then return end
    end

    if os.clock() - lastRequest < 4 then return end

    if LP:GetAttribute("NgamenKenal") ~= true then
        warnBusking("Busking job is locked. Unlock it first.")
        lastRequest = os.clock()
        return
    end
    if LP:GetAttribute("KerjaPilih") ~= nil and LP:GetAttribute("KerjaPilih") ~= "Pengamen" then
        warnBusking("Switch to the Busking job first.")
        lastRequest = os.clock()
        return
    end
    if char:GetAttribute("Mengemis") == true then return end
    local instrument = LP:GetAttribute("NgamenPakai")
    if type(instrument) ~= "string" or instrument == "" then
        warnBusking("Equip a busking instrument first.")
        lastRequest = os.clock()
        return
    end

    remote:FireServer("mulai")
    lastRequest = os.clock()
end

local lastLaunch = 0

local function songTitle()
    local label = Config.songLabel
    if type(label) ~= "string" then return nil end
    return label:match("^(.-)%s*%(") or label
end

local function launchSong()
    if not Config.autoBusking then return end
    local char = LP.Character
    if not char then return end
    if os.clock() - lastLaunch < 3 then return end
    local gui = PG:FindFirstChild("NgamenOsuGui")
    if not (gui and gui.Enabled) then return end
    local main = gui:FindFirstChild("TombolMain", true)
    if not (main and main:IsA("GuiButton") and guiVisible(main)) then
        local again = gui:FindFirstChild("HasilHijau", true)
        if again and again:IsA("GuiButton") and guiVisible(again) then
            lastLaunch = os.clock()
            clickButton(again)
        end
        return
    end
    lastLaunch = os.clock()

    local want = songTitle()
    if want then
        for _, card in ipairs(gui:GetDescendants()) do
            if card:IsA("GuiButton") and string.match(card.Name, "^Kartu") then
                local label = card:FindFirstChildWhichIsA("TextLabel", true)
                if label and label.Text == want then
                    clickButton(card)
                    task.wait(0.2)
                    break
                end
            end
        end
    end
    clickButton(main)
end

local noteClicks = setmetatable({}, { __mode = "k" })

local function visualTick()
    if not (Config.autoBusking and Config.visualClicks) then return end
    local gui = PG:FindFirstChild("NgamenOsuGui")
    local field = gui and gui:FindFirstChild("Bidang", true)
    local layer = field and field:FindFirstChild("Not", true)
    if not layer then return end

    local best, bestRatio
    for _, frame in ipairs(layer:GetChildren()) do
        local img = frame:FindFirstChild("NotIsi", true)
        local ring = frame:FindFirstChild("CincinPendekat", true)
        if img and ring and img.Visible and ring.Visible then
            local ratio = ring.AbsoluteSize.X / math.max(1, img.AbsoluteSize.X)
            if ratio >= 0.9 and ratio <= 1.03 and (not bestRatio or ratio < bestRatio) then
                best, bestRatio = frame, ratio
            end
        end
    end

    if best and not noteClicks[best] then
        noteClicks[best] = true
        local img = best:FindFirstChild("NotIsi", true)
        local pos = img.AbsolutePosition
        local size = img.AbsoluteSize
        VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, true, game, 1)
        task.wait(0.02)
        VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, false, game, 1)
    end
end

-- ================================================================
-- UI
-- ================================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/exlumiaa/exlumiaa-hub/main/Oxidelib.lua"))()
Library.ConfigFolder = "exlumiaa/homeless"

local saveQueued = false
local function queueSave()
    if saveQueued then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        pcall(function() Library:SaveConfig("default") end)
    end)
end

local function autosaveWrap(sub)
    if type(sub) ~= "table" then return end
    for _, method in ipairs({ "AddToggle", "AddSlider", "AddDropdown", "AddMultiDropdown", "AddInput" }) do
        local raw = sub[method]
        if type(raw) == "function" then
            sub[method] = function(self, opts)
                if type(opts) == "table" and type(opts.Callback) == "function" then
                    local cb = opts.Callback
                    opts.Callback = function(...)
                        local r = cb(...)
                        queueSave()
                        return r
                    end
                end
                return raw(self, opts)
            end
        end
    end
end

local viewport = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(860, 600)
local winW = math.clamp(viewport.X - 60, 520, 860)
local winH = math.clamp(viewport.Y - 60, 340, 600)

local Window = Library:CreateWindow({
    Name = "Exlumiaa Hub",
    BrandSubtitle = "Homeless Simulator",
    Title = "Exlumiaa Hub",
    Logo = 72522294315389,
    Folder = "exlumiaa",
    ToggleKey = Enum.KeyCode.RightShift,
    AllowMultiple = false,
    LoadingText = "Exlumiaa Hub",
    LoadingSubtitle = "Homeless Simulator",
    LoadingFooter = "by Exlumiaa Hub",
    StatusText = "Exlumiaa Hub ready",
    GuiName = "ExlumiaaHub",
    Size = UDim2.fromOffset(winW, winH),
})

notify = function(title, content, ntype)
    pcall(function()
        Window:Notify({ Title = title, Content = content, Type = ntype or "info", Duration = 4 })
    end)
end

local renderConn

local function unloadHub()
    getgenv().__hsGen = (tonumber(getgenv().__hsGen) or 0) + 1
    if renderConn then pcall(function() renderConn:Disconnect() end) end
    pcall(stopBeg)
    pcall(function() Window:Destroy() end)
    pcall(function() Library:Destroy() end)
end

local MainTab = Window:AddTab({ Name = "Main", Icon = "home", Subtitle = "Homeless Simulator" })
local ScrapSub = MainTab:AddSubTab("Scrap")
local ShoeSub = MainTab:AddSubTab("Shoeshine")
local BuskSub = MainTab:AddSubTab("Busking")
local CareerSub = MainTab:AddSubTab("Career")
for _, sub in ipairs({ ScrapSub, ShoeSub, BuskSub, CareerSub }) do autosaveWrap(sub) end

ScrapSub:AddSection("Auto Scrap")
ScrapSub:AddToggle({
    Name = "Auto Scrap",
    Default = false,
    Flag = "hs_scrap",
    Callback = function(v) Config.autoScrap = v end,
})
ScrapSub:AddToggle({
    Name = "Avoid Players",
    Default = true,
    Flag = "hs_avoid",
    Callback = function(v) Config.avoidPlayers = v end,
})
ScrapSub:AddSlider({
    Name = "Avoid Radius",
    Min = 5,
    Max = 100,
    Default = 50,
    Rounding = 0,
    Suffix = " studs",
    Flag = "hs_avoidradius",
    Callback = function(v) Config.avoidRadius = v end,
})
ScrapSub:AddButton({
    Name = "Sell Scrap Now",
    Primary = true,
    Callback = function() task.spawn(sellScrap) end,
})

ShoeSub:AddSection("Auto Shoeshine")
ShoeSub:AddToggle({
    Name = "Auto Shoeshine",
    Default = false,
    Flag = "hs_shoeshine",
    Callback = function(v) Config.autoShoeshine = v end,
})
ShoeSub:AddToggle({
    Name = "Auto Start",
    Default = false,
    Flag = "hs_shoeshine_start",
    Callback = function(v) Config.autoShoeshineStart = v end,
})
ShoeSub:AddButton({
    Name = "Start Shoeshine Now",
    Primary = true,
    Callback = function() task.spawn(startShoeshine) end,
})
ShoeSub:AddSection("How to use")
ShoeSub:AddParagraph({
    Title = "Sit at the shoeshine stall first",
    Content = "Auto Shoeshine plays scrub, polish and buff. Auto Start clicks the stall button when you are near it. A customer must walk up and start the minigame.",
})

BuskSub:AddSection("Auto Busking")
BuskSub:AddDropdown({
    Name = "Song",
    Options = Songs,
    Default = Config.songLabel,
    Flag = "hs_song",
    Callback = function(v)
        Config.songLabel = v
        Config.songId = SongIds[v]
    end,
})
BuskSub:AddToggle({
    Name = "Auto Busking",
    Default = false,
    Flag = "hs_busking",
    Callback = function(v)
        Config.autoBusking = v
        if v and not BuskingData then
            notify("Busking", "NgamenOsuData not found. Rejoin the game.", "warning")
        elseif v and not Config.songId then
            pickDefaultSong()
        end
    end,
})
BuskSub:AddToggle({
    Name = "Visual Note Clicks",
    Default = true,
    Flag = "hs_visual",
    Callback = function(v) Config.visualClicks = v end,
})
BuskSub:AddSection("How to use")
BuskSub:AddParagraph({
    Title = "Stand at the busking spot",
    Content = "Auto Busking starts the job, picks the song and plays the rhythm notes. Equip an instrument first.",
})

CareerSub:AddSection("Job")
CareerSub:AddDropdown({
    Name = "Job",
    Options = JOB_LIST,
    Default = "Pengemis",
    Flag = "hs_job",
    Callback = function(v) Config.job = v end,
})
CareerSub:AddButton({
    Name = "Switch Job",
    Primary = true,
    Callback = function()
        switchJob(Config.job)
        notify("Career", "Switching to " .. tostring(Config.job), "info")
    end,
})
CareerSub:AddToggle({
    Name = "Auto Begging",
    Default = false,
    Flag = "hs_beg",
    Callback = function(v)
        Config.autoBeg = v
        if not v then stopBeg() end
    end,
})
CareerSub:AddSection("Rewards")
CareerSub:AddToggle({
    Name = "Auto Claim Rewards",
    Default = false,
    Flag = "hs_claim",
    Callback = function(v) Config.autoClaim = v end,
})
CareerSub:AddButton({
    Name = "Claim Rewards Now",
    Callback = function()
        task.spawn(function()
            local n = claimAll()
            notify("Career", "Claim sent: " .. tostring(n) .. " reward(s)", "info")
        end)
    end,
})
CareerSub:AddSection("Upgrades")
CareerSub:AddToggle({
    Name = "Auto Upgrade",
    Default = false,
    Flag = "hs_upgrade",
    Callback = function(v) Config.autoUpgrade = v end,
})
CareerSub:AddSlider({
    Name = "Upgrade Reserve",
    Min = 0,
    Max = 1000000,
    Default = 0,
    Rounding = 0,
    Suffix = " $",
    Flag = "hs_upgrade_reserve",
    Callback = function(v) Config.upgradeReserve = v end,
})
CareerSub:AddButton({
    Name = "Buy Next Upgrade",
    Primary = true,
    Callback = function()
        task.spawn(function()
            local id = buyNextUpgrade()
            notify("Career", id and ("Bought " .. id) or "No upgrade available", id and "success" or "info")
        end)
    end,
})

local SettingsTab = Window:AddTab({ Name = "Settings", Icon = "settings", Subtitle = "Config" })
local ConfigSub = SettingsTab:AddSubTab("Config")

local selectedConfig = "default"
local configDropdown

local function refreshConfigList()
    local list = Library:ListConfigs()
    if configDropdown then
        configDropdown:SetOptions(list)
        configDropdown:Refresh()
    end
end

ConfigSub:AddSection("Config")
local configInput = ConfigSub:AddInput({
    Name = "Config Name",
    Default = "default",
    Placeholder = "Config name",
    Flag = "hs_config_name",
})
configDropdown = ConfigSub:AddDropdown({
    Name = "Saved Configs",
    Options = Library:ListConfigs(),
    Default = "default",
    Flag = "hs_config_selected",
    Callback = function(v) selectedConfig = v end,
})
ConfigSub:AddButton({
    Name = "Save Config",
    Primary = true,
    Callback = function()
        local name = tostring(configInput:Get() or ""):match("^%s*(.-)%s*$")
        if name == "" then notify("Config", "Enter a name first.", "warning") return end
        if Library:SaveConfig(name) then
            refreshConfigList()
            notify("Config", "Saved: " .. name, "success")
        else
            notify("Config", "Save failed.", "error")
        end
    end,
})
ConfigSub:AddButton({
    Name = "Load Config",
    Callback = function()
        if selectedConfig == "" then notify("Config", "Pick a config first.", "warning") return end
        if Library:LoadConfig(selectedConfig) then
            notify("Config", "Loaded: " .. selectedConfig, "success")
        else
            notify("Config", "Load failed.", "error")
        end
    end,
})
ConfigSub:AddButton({
    Name = "Delete Config",
    Callback = function()
        if selectedConfig == "" then notify("Config", "Pick a config first.", "warning") return end
        if Library:DeleteConfig(selectedConfig) then
            local old = selectedConfig
            selectedConfig = ""
            refreshConfigList()
            notify("Config", "Deleted: " .. old, "info")
        else
            notify("Config", "Delete failed.", "error")
        end
    end,
})

ConfigSub:AddSection("Rewards")
local codeInput = ConfigSub:AddInput({
    Name = "Redeem Code",
    Default = "",
    Placeholder = "Enter code",
    Flag = "hs_redeem_code",
})
ConfigSub:AddButton({
    Name = "Redeem Code",
    Callback = function()
        local code = tostring(codeInput:Get() or ""):match("^%s*(.-)%s*$")
        if code == "" then notify("Code", "Enter a code first.", "warning") return end
        local remote = Remotes and Remotes:FindFirstChild("KodeRedeem")
        if not remote then notify("Code", "Redeem is not available.", "error") return end
        task.spawn(function()
            local ok, success, msg = pcall(function() return remote:InvokeServer(code) end)
            if not ok then
                notify("Code", "Request failed.", "error")
            elseif success then
                notify("Code", "Code accepted.", "success")
            else
                notify("Code", tostring(msg or "Invalid code."), "warning")
            end
        end)
    end,
})

ConfigSub:AddSection("Session")
ConfigSub:AddToggle({
    Name = "Anti-AFK",
    Default = false,
    Flag = "hs_antiafk",
    Callback = function(v) Config.antiAfk = v end,
})
ConfigSub:AddButton({
    Name = "Unload Script",
    Primary = true,
    Callback = function() unloadHub() end,
})

-- ================================================================
-- LOOPS
-- ================================================================
task.spawn(function()
    while not stale() do
        if Config.autoScrap then
            local ok, err = pcall(scrapStep)
            if not ok then warn("[Homeless] scrap: " .. tostring(err)) end
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    while not stale() do
        if Config.autoShoeshine then
            if Config.autoShoeshineStart then
                local panel = shoeshinePanel()
                if not (panel and guiVisible(panel)) then startShoeshine() end
            end
            local ok, err = pcall(shoeshineStep)
            if not ok then warn("[Homeless] shoeshine: " .. tostring(err)) end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while not stale() do
        if Config.autoBusking then
            pcall(launchSong)
            local ok, err = pcall(buskingStep)
            if not ok then warn("[Homeless] busking: " .. tostring(err)) end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while not stale() do
        pcall(jobStep)
        if Config.autoBeg then
            local ok, err = pcall(begStep)
            if not ok then warn("[Homeless] beg: " .. tostring(err)) end
        end
        if Config.autoClaim then
            local ok, err = pcall(claimStep)
            if not ok then warn("[Homeless] claim: " .. tostring(err)) end
        end
        if Config.autoUpgrade then
            local ok, err = pcall(upgradeStep)
            if not ok then warn("[Homeless] upgrade: " .. tostring(err)) end
        end
        task.wait(2)
    end
end)

renderConn = RunService.RenderStepped:Connect(function()
    if stale() or not Config.autoBusking then return end
    local ok, err = pcall(rhythmStep)
    if not ok then warn("[Homeless] rhythm: " .. tostring(err)) end
end)

task.spawn(function()
    while not stale() do
        if Config.autoBusking and Config.visualClicks then
            local ok, err = pcall(visualTick)
            if not ok then warn("[Homeless] visual: " .. tostring(err)) end
        end
        task.wait(0.03)
    end
end)

task.spawn(function()
    while not stale() do
        if Config.antiAfk then
            pcall(function()
                VIM:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
                task.wait(0.05)
                VIM:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
            end)
        end
        task.wait(55)
    end
end)

pcall(function() Library:LoadConfig("default") end)
pcall(refreshConfigList)

notify("Homeless Simulator", "Loaded. Scrap, shoeshine, busking and career are in the Main tab.", "success")
