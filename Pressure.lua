if _G.PressureESP and _G.PressureESP.Stop then
    pcall(_G.PressureESP.Stop)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local wrap = newcclosure or function(f) return f end
local WHITE = Color3.new(1, 1, 1)

--------------------------------------------------------------------------------
-- State & entity data
--------------------------------------------------------------------------------

local STATE = {
    espDistance = 0, -- studs; 0 = each ESP's default range
    esp = false,
    notifier = false,
    stealth = false,
    removeLights = false,
    eyeBlock = false,
    lockerEsp = false,
    monsterLockerEsp = false,
    lootEsp = false,
    generatorEsp = false,
    doorEsp = false,
    antiAbomination = false,
    blockAllDamage = false,
    antiPandemonium = false,
    antiCandles = false,
    antiMines = false,
    infiniteOxygen = false,
    autoQte = false,
    walkBoost = false,
    walkSpeed = 24,
    swimBoost = false,
    swimSpeed = 50,
    tripwireEsp = false,
    antiFirewall = false,
    antiTurret = false,
    sound = false,
    panelVisible = false,
    tricksterRoom = false,
}

-- Per-ESP customization: opacity (0..1), optional color override (nil = default
-- per-kind color), and label visibility. Editable from each toggle's gear button.
local ESP_KEYS = {
    esp = "ENTITY ESP",
    lockerEsp = "LOCKER ESP",
    monsterLockerEsp = "MONSTER LOCKER ESP",
    lootEsp = "LOOT / KEYCARD ESP",
    generatorEsp = "GENERATOR ESP",
    doorEsp = "DOOR ESP",
    tricksterRoom = "FAKE DOOR",
}
local ESP_SETTINGS = {
    esp           = { opacity = 0.45, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.45, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(255, 92, 92) },
    lockerEsp     = { opacity = 0.28, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.28, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(86, 206, 255) },
    monsterLockerEsp = { opacity = 0.32, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.32, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(168, 84, 255) },
    lootEsp       = { opacity = 0.50, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.50, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(255, 214, 64) },
    generatorEsp  = { opacity = 0.28, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.28, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(120, 255, 170) },
    doorEsp       = { opacity = 0.28, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.28, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(96, 204, 255) },
    tricksterRoom = { opacity = 0.20, outlineOpacity = 1, textOpacity = 1, color = nil, showName = true, showStuds = true,
                      defaultOpacity = 0.20, defaultOutlineOpacity = 1, defaultTextOpacity = 1, defaultColor = Color3.fromRGB(255, 205, 64) },
}

local featureTables, featureRefreshers  -- populated once all trackers exist
local applySettingsToFeature, showCustomizeCard, scanDoorFolder, refreshDoorScan  -- forward declarations
local applyAntiAbominationNow, applyAntiFirewallNow, applyAntiTurretNow  -- forward declarations
local Anti = {}

local function customColorOf(key, fallback)
    local c = ESP_SETTINGS[key] and ESP_SETTINGS[key].color
    return c or fallback
end

local function customFillTransparency(key)
    local s = ESP_SETTINGS[key]
    return s and (1 - s.opacity) or 0.5
end

local PRIMARY_KEYS = { angler = true, blitz = true, chainsmoker = true, froger = true, pinkie = true }

local ENTITY_NAMES = {
    angler = "Angler", blitz = "Blitz", chainsmoker = "Chainsmoker", froger = "Froger", pinkie = "Pinkie",
    a60 = "A-60", a200 = "A-200", a087 = "A-087", pipsqueak = "Pipsqueak", pandemonium = "Pandemonium",
    mirage = "Mirage", bleach = "Bleach", dozer = "Dozer", harbinger = "Harbinger", abomination = "Abomination",
    candlebearer = "Candlebearer", candlebearers = "Candlebearers",
    coagulate = "Coagulate", couagulant = "Coagulate", coagulant = "Coagulate",
    eyefestation = "Eyefestation", goodpeople = "Good People", goodperson = "Good People",
    puddlesofvoidmass = "Puddles of Void-Mass", puddleofvoidmass = "Puddles of Void-Mass",
    voidmass = "Puddles of Void-Mass", puddles = "Puddles of Void-Mass", puddle = "Puddles of Void-Mass",
    redeemer = "Redeemer", squiddles = "Squiddles", squiddle = "Squiddles",
    walldweller = "Wall Dweller", walldwellers = "Wall Dwellers", dweller = "Wall Dweller",
    rottenwalldweller = "Rotten Wall Dweller", meatwalldweller = "Meat Wall Dweller",
    skinlesscorpse = "Skinless Corpse", skinlesscorpseignore = "Skinless Corpse",
}

local MAIN_MONSTER_KEYS = {
    candlebearer = true, candlebearers = true, coagulate = true, couagulant = true, coagulant = true,
    eyefestation = true, goodpeople = true, goodperson = true, pandemonium = true,
    puddlesofvoidmass = true, puddleofvoidmass = true, voidmass = true, puddles = true, puddle = true,
    redeemer = true, squiddles = true, squiddle = true, walldweller = true, walldwellers = true,
    dweller = true, rottenwalldweller = true, meatwalldweller = true,
    skinlesscorpse = true, skinlesscorpseignore = true,
}

local EXCLUDED_KEYS = {
    monsterlocker = true, void = true, hitbox = true, searchlight = true, searchlights = true,
    chainsmokerarea = true, entitynodes = true, node = true, monster = true,
}

local NODE_COLORS = {
    angler = Color3.fromRGB(255, 72, 72),
    blitz = Color3.fromRGB(86, 170, 255),
    chainsmoker = Color3.fromRGB(132, 224, 96),
    froger = Color3.fromRGB(255, 148, 58),
    pinkie = Color3.fromRGB(255, 112, 190),
}

local MAIN_COLORS = {
    eyefestation = Color3.fromRGB(64, 220, 204),
    pandemonium = Color3.fromRGB(194, 112, 255),
    walldweller = Color3.fromRGB(190, 190, 104),
    walldwellers = Color3.fromRGB(190, 190, 104),
    dweller = Color3.fromRGB(190, 190, 104),
    squiddles = Color3.fromRGB(96, 190, 255),
    squiddle = Color3.fromRGB(96, 190, 255),
    redeemer = Color3.fromRGB(255, 224, 112),
    goodpeople = Color3.fromRGB(180, 236, 160),
    goodperson = Color3.fromRGB(180, 236, 160),
    candlebearer = Color3.fromRGB(255, 176, 96),
    candlebearers = Color3.fromRGB(255, 176, 96),
}

local DEFAULT_NODE_COLOR = Color3.fromRGB(255, 92, 92)
local DEFAULT_MAIN_COLOR = Color3.fromRGB(190, 124, 255)

local function norm(s)
    return (tostring(s or ""):lower():gsub("[^%w]", ""))
end

local function colorFor(name, isNode)
    local k = norm(name)
    if PRIMARY_KEYS[k] and NODE_COLORS[k] then return NODE_COLORS[k] end
    if NODE_COLORS[k] then return NODE_COLORS[k] end
    if MAIN_COLORS[k] then return MAIN_COLORS[k] end
    return isNode and DEFAULT_NODE_COLOR or DEFAULT_MAIN_COLOR
end

local function brighten(c)
    return c:Lerp(WHITE, 0.42)
end

local function cleanName(s)
    s = tostring(s or "")
    if s == "" or s == "Model" or s == "Part" or s == "MeshPart" then return "实体" end
    return s
end

--------------------------------------------------------------------------------
-- Per-tick cache: player / camera position, resolved once per housekeeping
-- tick instead of once per tracked object (keeps the 5 Hz loop cheap)
--------------------------------------------------------------------------------

local tickId = 0
local cachedTick, cachedPlayerPos, cachedCamPos

local function invalidatePositionCache()
    tickId = tickId + 1
end

local function playerPos()
    if cachedTick == tickId then return cachedPlayerPos end
    local char = LocalPlayer.Character
    local rp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    cachedPlayerPos = rp and rp.Position or nil
    local cam = workspace.CurrentCamera
    cachedCamPos = cam and cam.CFrame.Position or nil
    cachedTick = tickId
    return cachedPlayerPos
end

local function cameraPos()
    if cachedTick ~= tickId then playerPos() end
    return cachedCamPos
end

-- Returns (and caches) the brightened accent color for a tracked record
local function accentOf(rec)
    local base = rec.hlColor or rec.color
    if rec.brightColor ~= base then
        rec.brightColor = base
        rec.bright = brighten(base)
    end
    return rec.bright
end

-- Apply per-feature opacity + color to a Highlight with guarded writes.
-- Returns the brightened accent color for the matching tag.
local function applyHighlightStyle(rec, hl, key, fallbackColor)
    local color = customColorOf(key, fallbackColor)
    local trans = customFillTransparency(key)
    local s = ESP_SETTINGS[key]
    local oTrans = 1 - (s and s.outlineOpacity or 1)
    if hl.FillColor ~= color then hl.FillColor = color end
    local outline = brighten(color)
    if hl.OutlineColor ~= outline then hl.OutlineColor = outline end
    if hl.FillTransparency ~= trans then hl.FillTransparency = trans end
    if hl.OutlineTransparency ~= oTrans then hl.OutlineTransparency = oTrans end
    rec.hlColor = color
    return accentOf(rec)
end

-- Apply per-feature name/studs label visibility with guarded writes.
local function applyLabelState(rec, key, bright)
    local s = ESP_SETTINGS[key]
    if not s then return end
    local textTrans = 1 - (s.textOpacity or 1)

    local limit = STATE.espDistance
    local inRange = true
    if limit > 0 then
        local part = rec.part or (rec.bb and rec.bb.Adornee)
        local rp = playerPos()
        if part and part:IsA("BasePart") and rp then
            inRange = (part.Position - rp).Magnitude <= limit
        end
    end
    if rec.hl then
        -- rec.hlOn is the feature's own highlight range (loot / doors)
        local on = inRange and rec.hlOn ~= false
        if rec.hl.Enabled ~= on then rec.hl.Enabled = on end
    end

    if rec.bb then
        if rec.bbSeen ~= rec.bb then
            rec.bbSeen, rec.bbMax = rec.bb, rec.bb.MaxDistance
        end
        -- with a custom limit, don't let the tag's built-in cap cut it off first
        local maxDist = limit > 0 and 100000 or rec.bbMax
        if rec.bb.MaxDistance ~= maxDist then rec.bb.MaxDistance = maxDist end
        local enabled = (s.showName or s.showStuds) and inRange
        if rec.bb.Enabled ~= enabled then rec.bb.Enabled = enabled end
    end
    if rec.nameLbl then
        if rec.nameLbl.Visible ~= s.showName then rec.nameLbl.Visible = s.showName end
        if bright and rec.nameLbl.TextColor3 ~= bright then rec.nameLbl.TextColor3 = bright end
        if rec.nameLbl.TextTransparency ~= textTrans then rec.nameLbl.TextTransparency = textTrans end
    end
    if rec.distLbl then
        if rec.distLbl.Visible ~= s.showStuds then rec.distLbl.Visible = s.showStuds end
        if rec.distLbl.TextTransparency ~= textTrans then rec.distLbl.TextTransparency = textTrans end
    end
end


--==== 界面库：Obsidian（与 YZbloxstrike 同款外观）====--
-- Pressure 原界面用的是 Starlight；这里换成 YZbloxstrike 使用的 Obsidian 库，
-- 首次运行下载到 zaml/obsidian/Library.lua，之后直接读缓存。
local ObsidianLibrary

do
	if setthreadidentity then
		pcall(setthreadidentity, 8)
	end

	local DIR = 'zaml/obsidian'
	local PATH = DIR .. '/Library.lua'
	local URLS = {
		'https://gitlab.com/aristooey/Obsidian/-/raw/main/Library.lua',
		'https://raw.githubusercontent.com/aristooey/Obsidian/refs/heads/main/Library.lua',
		'https://cdn.jsdelivr.net/gh/aristooey/Obsidian@main/Library.lua',
		'https://fastly.jsdelivr.net/gh/aristooey/Obsidian@main/Library.lua',
	}

	-- 本地兜底：如果 YZbloxstrike 脚本跑过一次，Obsidian 已经缓存过，可以直接复用
	local PATHS = {
		PATH,
		'Revenant/obsidian/Library.lua',
		'Obsidian/Library.lua',
	}

	local source

	pcall(function()
		if isfolder and makefolder then
			if not isfolder'zaml' then
				makefolder'zaml'
			end
			if not isfolder(DIR) then
				makefolder(DIR)
			end
		end
	end)

	if isfile then
		for _, path in ipairs(PATHS) do
			if not source and isfile(path) then
				local ok, body = pcall(readfile, path)

				if ok and type(body) == 'string' and #body > 10000 then
					source = body

					if path ~= PATH then
						pcall(writefile, PATH, body)
					end
				end
			end
		end
	end

	if not source then
		for _, url in ipairs(URLS) do
			local ok, body = pcall(function()
				return game:HttpGet(url)
			end)

			if ok and type(body) == 'string' and #body > 10000 then
				source = body
				pcall(writefile, PATH, body)

				break
			end
		end
	end

	if not source then
		error'[Pressure] 未能加载 Obsidian 界面库：请检查网络，或把 Library.lua 放到 zaml/obsidian/'
	end

	-- Obsidian 自带的英文界面文案（搜索框 / 手机悬浮按钮 / 颜色菜单等）
	-- 在载入前统一替换成中文，不改缓存文件，避免影响共用同一份库的其他脚本。
	local function LocalizeLibrary(text)
		local replacements = {
			{'PlaceholderText = "Search...",', 'PlaceholderText = "搜索...",'},
			{'PlaceholderText = "Search",', 'PlaceholderText = "搜索",'},
			{'PlaceholderText = "Key",', 'PlaceholderText = "按键",'},
			{'Text = Mode,', 'Text = ({ Always = "始终", Toggle = "开关", Hold = "按住", Press = "按下" })[Mode] or Mode,'},
			{'Library:AddDraggableButton("Toggle", function()', 'Library:AddDraggableButton("开关", function()'},
			{'Library:AddDraggableButton("Lock", function(self)', 'Library:AddDraggableButton("锁定", function(self)'},
			{'self:SetText(Library.CantDragForced and "Unlock" or "Lock")', 'self:SetText(Library.CantDragForced and "解锁" or "锁定")'},
			{'CreateButton("Copy color", function()', 'CreateButton("复制颜色", function()'},
			{'CreateButton("Paste color", function()', 'CreateButton("粘贴颜色", function()'},
			{'CreateButton("Copy Hex", function()', 'CreateButton("复制 HEX", function()'},
			{'CreateButton("Copy RGB", function()', 'CreateButton("复制 RGB", function()'},
			{'Button.Base.Text = "Are you sure?"', 'Button.Base.Text = "确定吗？"'},
			{'Library:AddDraggableMenu("Keybinds")', 'Library:AddDraggableMenu("按键绑定")'},
			{'Text = "Execute",', 'Text = "执行",'},
			{'Text = "Error Message",', 'Text = "错误信息",'},
			{'Text = "Error",', 'Text = "错误",'},
		}
		local missing = {}

		for _, pair in ipairs(replacements) do
			local pattern = pair[1]:gsub('([^%w])', '%%%1')
			local count

			text, count = text:gsub(pattern, function()
				return pair[2]
			end)

			if count == 0 then
				missing[#missing + 1] = pair[1]
			end
		end

		if #missing > 0 and warn then
			warn('[Pressure] Obsidian 文未匹配：' .. table.concat(missing, ' | '))
		end

		return text
	end

	source = LocalizeLibrary(source)

	local chunk, loadError = loadstring(source, '=obsidian')

	if not chunk then
		error('[Pressure] Obsidian 解析失败：' .. tostring(loadError))
	end

	local ok, library = pcall(chunk)

	if not (ok and type(library) == 'table') then
		error('[Pressure] Obsidian 初始化失败：' .. tostring(library))
	end

	ObsidianLibrary = library
end

--==== 界面：Obsidian（YZbloxstrike 同款外观）====--
-- 窗口 / 标签页 / 左右分组 / 控件全部由 Obsidian 渲染，
-- 保留原来的调用写法（Tab / Toggle / Slider / Dropdown / Label ...），
-- 设置键（Flag）、回调、配置读写一律沿用 Pressure 原有逻辑。
local Engine
local ObsidianUI = {}

do
	local Lib = ObsidianLibrary
	local HttpService = game:GetService'HttpService'

	local Folder = 'zaml/pressure'
	local ConfigFolder = Folder .. '/config'

	------------------------------------------------------------------
	-- 通用工具
	------------------------------------------------------------------
	local function EnsureFolder(path)
		if not (isfolder and makefolder) then
			return false
		end

		return (pcall(function()
			local built = ''

			for part in tostring(path):gmatch('[^/]+') do
				built = (built == '' and part) or (built .. ('/' .. part))

				if not isfolder(built) then
					makefolder(built)
				end
			end
		end))
	end

	local function ToColor(hex, fallback)
		if type(hex) ~= 'string' then
			return fallback
		end

		local ok, color = pcall(Color3.fromHex, hex)

		return (ok and typeof(color) == 'Color3') and color or fallback
	end

	local function DecimalsOf(value)
		local text = (string.format('%.4f', tonumber(value) or 0):gsub('0+$', ''))
		local decimals = text:match('%.(%d+)$')

		return decimals and #decimals or 0
	end

	local UniqueIndex = 0

	local function NextIndex(prefix)
		UniqueIndex = UniqueIndex + 1

		return tostring(prefix or 'WX') .. '_' .. UniqueIndex
	end

	------------------------------------------------------------------
	-- 主题：WindUI 风格调色板 → Obsidian Scheme
	------------------------------------------------------------------
	local DefaultPalette = {
		name = '默认',
		bg = {'#0F0F0F', '#0F0F0F'},
		panel = {'#191919', '#191919'},
		accent = {'#7D55FF', '#7D55FF'},
		text = '#FFFFFF',
		muted = '#A3A3A3',
		icon = '#FFFFFF',
		element = '#282828',
		hover = '#1F1F1F',
	}

	local PaletteList = {
        {
            name = 'Pink',
            bg = {
                '#1A0A14',
                '#2B0D22',
            },
            panel = {
                '#1F0C19',
                '#2A1024',
            },
            accent = {
                '#F472B6',
                '#DB2777',
            },
            text = '#FFEAF5',
            muted = '#C98BAE',
            icon = '#F9A8D4',
            element = '#2A1222',
            hover = '#3A1830',
        },
        {
            name = 'Yellow',
            bg = {
                '#15120A',
                '#221A06',
            },
            panel = {
                '#1A160B',
                '#241D0A',
            },
            accent = {
                '#FACC15',
                '#CA8A04',
            },
            text = '#FFF9E0',
            muted = '#C9B77A',
            icon = '#FDE68A',
            element = '#262011',
            hover = '#332B16',
        },
        {
            name = 'White',
            bg = {
                '#FAFAFA',
                '#E9E9EE',
            },
            panel = {
                '#FFFFFF',
                '#F4F4F5',
            },
            accent = {
                '#27272A',
                '#71717A',
            },
            text = '#09090B',
            muted = '#71717A',
            icon = '#3F3F46',
            element = '#FFFFFF',
            hover = '#F1F1F3',
            light = true,
        },
        {
            name = 'Black',
            bg = {
                '#000000',
                '#0A0A0A',
            },
            panel = {
                '#050505',
                '#0D0D0D',
            },
            accent = {
                '#FFFFFF',
                '#71717A',
            },
            text = '#FFFFFF',
            muted = '#8A8A8A',
            icon = '#D4D4D8',
            element = '#111111',
            hover = '#1C1C1C',
        },
        {
            name = 'Orange',
            bg = {
                '#170C05',
                '#261206',
            },
            panel = {
                '#1C0F07',
                '#26150A',
            },
            accent = {
                '#FB923C',
                '#EA580C',
            },
            text = '#FFF1E6',
            muted = '#C9977A',
            icon = '#FDBA74',
            element = '#28170C',
            hover = '#361F11',
        },
        {
            name = 'Lime',
            bg = {
                '#0A1306',
                '#122008',
            },
            panel = {
                '#0D1709',
                '#13210B',
            },
            accent = {
                '#A3E635',
                '#16A34A',
            },
            text = '#F1FFE6',
            muted = '#9DBB82',
            icon = '#BEF264',
            element = '#16220F',
            hover = '#1F2E15',
        },
        {
            name = 'Cyan',
            bg = {
                '#051317',
                '#072029',
            },
            panel = {
                '#07171C',
                '#0A2029',
            },
            accent = {
                '#22D3EE',
                '#0891B2',
            },
            text = '#E6FCFF',
            muted = '#7FB3BF',
            icon = '#67E8F9',
            element = '#0E222A',
            hover = '#142E38',
        },
        {
            name = 'Ocean',
            bg = {
                '#050B1A',
                '#0A1733',
            },
            panel = {
                '#08101F',
                '#0C1730',
            },
            accent = {
                '#60A5FA',
                '#2563EB',
            },
            text = '#E8F0FF',
            muted = '#8497C9',
            icon = '#93C5FD',
            element = '#101B33',
            hover = '#172545',
        },
        {
            name = 'Grape',
            bg = {
                '#0F0719',
                '#1C0D33',
            },
            panel = {
                '#130A1F',
                '#1B0F2E',
            },
            accent = {
                '#C084FC',
                '#7C3AED',
            },
            text = '#F5EDFF',
            muted = '#A68CC9',
            icon = '#D8B4FE',
            element = '#1D1230',
            hover = '#281A42',
        },
        {
            name = 'Mint',
            bg = {
                '#06130E',
                '#0A2019',
            },
            panel = {
                '#081711',
                '#0B2018',
            },
            accent = {
                '#6EE7B7',
                '#10B981',
            },
            text = '#E9FFF6',
            muted = '#86BFA8',
            icon = '#A7F3D0',
            element = '#0F2219',
            hover = '#152E23',
        },
        {
            name = 'Lavender',
            bg = {
                '#0F0C1A',
                '#1A1530',
            },
            panel = {
                '#131020',
                '#1A162D',
            },
            accent = {
                '#DDD6FE',
                '#A78BFA',
            },
            text = '#F4F1FF',
            muted = '#A59CC9',
            icon = '#C4B5FD',
            element = '#1C1830',
            hover = '#262040',
        },
        {
            name = 'Sunset',
            bg = {
                '#170812',
                '#260A14',
            },
            panel = {
                '#1B0B14',
                '#240D18',
            },
            accent = {
                '#FB923C',
                '#EC4899',
            },
            text = '#FFEFEA',
            muted = '#C98E9A',
            icon = '#FDA4AF',
            element = '#2A1220',
            hover = '#38182A',
        },
        {
            name = 'Synthwave',
            bg = {
                '#12061F',
                '#07142A',
            },
            panel = {
                '#150A24',
                '#0B1530',
            },
            accent = {
                '#FF2BD6',
                '#22D3EE',
            },
            text = '#F9EDFF',
            muted = '#A38CC9',
            icon = '#F0ABFC',
            element = '#1E1233',
            hover = '#2A1A45',
        },
        {
            name = 'Ice',
            bg = {
                '#08111A',
                '#0E1B29',
            },
            panel = {
                '#0B141F',
                '#101C2A',
            },
            accent = {
                '#E0F2FE',
                '#38BDF8',
            },
            text = '#F0F9FF',
            muted = '#8FB0C9',
            icon = '#BAE6FD',
            element = '#13202E',
            hover = '#1B2C3D',
        },
	}

	local ThemeData, ThemeOrder = {}, {}
	local CurrentTheme = '默认'

	local function ApplyTheme(name)
		local palette = ThemeData[name]

		if not palette then
			return false
		end

		Lib.Scheme.BackgroundColor = ToColor(palette.bg and palette.bg[1], Lib.Scheme.BackgroundColor)
		Lib.Scheme.MainColor = ToColor(palette.panel and palette.panel[1], Lib.Scheme.MainColor)
		Lib.Scheme.AccentColor = ToColor(palette.accent and palette.accent[1], Lib.Scheme.AccentColor)
		Lib.Scheme.OutlineColor = ToColor(palette.element, Lib.Scheme.OutlineColor)
		Lib.Scheme.FontColor = ToColor(palette.text, Lib.Scheme.FontColor)
		Lib.IsLightTheme = palette.light == true

		if Lib.UpdateColorsUsingRegistry then
			pcall(function()
				Lib:UpdateColorsUsingRegistry()
			end)
		end

		CurrentTheme = name

		return true
	end

	do
		for _, palette in ipairs(PaletteList) do
			if type(palette) == 'table' and type(palette.name) == 'string' then
				if not ThemeData[palette.name] then
					ThemeOrder[#ThemeOrder + 1] = palette.name
				end

				ThemeData[palette.name] = palette
			end
		end

		if not ThemeData[DefaultPalette.name] then
			table.insert(ThemeOrder, 1, DefaultPalette.name)
		end

		ThemeData[DefaultPalette.name] = DefaultPalette
	end

	------------------------------------------------------------------
	-- 设置键注册表（供配置读写 / 配置字符串使用）
	------------------------------------------------------------------
	local SharedFlags = {}

	local function RegisterFlag(flag, element)
		if type(flag) ~= 'string' or flag == '' then
			return
		end

		SharedFlags[flag] = element
	end

	------------------------------------------------------------------
	-- 配置读写：JSON 结构（__elements / __custom）
	--   { __version = 1, __elements = { 键 = { __type = 'Toggle', value = ... } }, __custom = { ... } }
	------------------------------------------------------------------
	local Parser = {}

	Parser.Toggle = {
		Save = function(element)
			return {__type = 'Toggle', value = element.Value == true}
		end,
		Load = function(element, data)
			element:Set(data.value == true)
		end,
	}

	Parser.Slider = {
		Save = function(element)
			return {__type = 'Slider', value = tonumber(element.Value and element.Value.Default) or 0}
		end,
		Load = function(element, data)
			local value = tonumber(data.value)

			if value then
				element:Set(value)
			end
		end,
	}

	Parser.Dropdown = {
		Save = function(element)
			return {__type = 'Dropdown', value = element.Value}
		end,
		Load = function(element, data)
			if data.value ~= nil then
				element:Set(data.value)
			end
		end,
	}

	Parser.Colorpicker = {
		Save = function(element)
			local color = element.Default

			return {
				__type = 'Colorpicker',
				value = typeof(color) == 'Color3' and (color:ToHex()) or 'FFFFFF',
				transparency = tonumber(element.Transparency) or 0,
			}
		end,
		Load = function(element, data)
			element:Set(data.value, data.transparency)
		end,
	}

	Parser.Input = {
		Save = function(element)
			return {__type = 'Input', value = tostring(element.Value or '')}
		end,
		Load = function(element, data)
			element:Set(data.value)
		end,
	}

	Parser.Keybind = {
		Save = function(element)
			return {__type = 'Keybind', value = tostring(element.Value or 'None')}
		end,
		Load = function(element, data)
			element:Set(data.value)
		end,
	}

	local Configs = {}
	local CurrentConfig

	local Config = {}
	Config.__index = Config

	function Config:Set(key, value)
		if type(key) ~= 'string' then
			return
		end

		self.CustomData[key] = value
	end

	function Config:Get(key)
		if type(key) ~= 'string' then
			return nil
		end

		return self.CustomData[key]
	end

	function Config:Register(flag, element)
		RegisterFlag(flag, element)
	end

	function Config:SetAsCurrent()
		CurrentConfig = self
	end

	function Config:Save()
		if not (writefile and HttpService) then
			return false
		end

		local data = {
			__version = 1,
			__elements = {},
			__custom = self.CustomData,
		}

		for flag, element in pairs(SharedFlags) do
			local parser = Parser[element.__type]

			if parser then
				local ok, saved = pcall(parser.Save, element)

				if ok and type(saved) == 'table' then
					data.__elements[flag] = saved
				end
			end
		end

		local ok, body = pcall(function()
			return HttpService:JSONEncode(data)
		end)

		if not ok or type(body) ~= 'string' then
			return false
		end

		EnsureFolder(ConfigFolder)

		return (pcall(writefile, self.Path, body))
	end

	function Config:Delete()
		if delfile then
			pcall(delfile, self.Path)
		elseif os and os.remove then
			pcall(os.remove, self.Path)
		end

		Configs[self.Name] = nil

		return true
	end

	local function OpenConfig(name)
		name = tostring(name or 'Pressure'):gsub('^%s+', ''):gsub('%s+$', '')

		if name == '' then
			name = 'Pressure'
		end
		if Configs[name] then
			return Configs[name]
		end

		local config = setmetatable({
			Name = name,
			Path = ConfigFolder .. '/' .. name .. '.json',
			Elements = SharedFlags,
			CustomData = {},
		}, Config)

		Configs[name] = config

		if isfile and isfile(config.Path) then
			local ok, body = pcall(readfile, config.Path)

			if ok and type(body) == 'string' then
				local decoded, data = pcall(function()
					return HttpService:JSONDecode(body)
				end)

				if decoded and type(data) == 'table' and type(data.__custom) == 'table' then
					config.CustomData = data.__custom
				end
			end
		end

		return config
	end

	local ConfigManager = {
		Parser = Parser,
	}

	function ConfigManager:CreateConfig(name)
		return OpenConfig(name)
	end

	function ConfigManager:GetConfig(name)
		if type(name) ~= 'string' or name == '' then
			return nil
		end

		return Configs[name]
	end

	function ConfigManager:AllConfigs()
		local list = {}

		if listfiles and isfolder and isfolder(ConfigFolder) then
			local ok, files = pcall(listfiles, ConfigFolder)

			if ok and type(files) == 'table' then
				for _, file in ipairs(files) do
					local name = tostring(file):match'([^/\\]+)%.json$'

					if name and name ~= '' then
						list[#list + 1] = name
					end
				end
			end
		end

		if #list == 0 then
			for name in pairs(Configs) do
				list[#list + 1] = name
			end
		end

		return list
	end

	------------------------------------------------------------------
	-- 控件公共逻辑
	------------------------------------------------------------------
	local function Snapshot(container)
		local map = {}

		for _, child in ipairs(container:GetChildren()) do
			map[child] = true
		end

		return map
	end

	local function FindNewFrame(container, before)
		for _, child in ipairs(container:GetChildren()) do
			if not before[child] and child:IsA'GuiObject' then
				return child
			end
		end

		return nil
	end

	local function ProxyFrame()
		local frame = Instance.new'Frame'

		frame.Name = 'WXProxy'
		frame.Size = UDim2.fromOffset(1, 1)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Visible = false

		if Lib.ScreenGui then
			pcall(function()
				frame.Parent = Lib.ScreenGui
			end)
		end

		return frame
	end

	local ElementWeights = {
		Toggle = 1,
		Button = 1,
		Colorpicker = 1,
		Keybind = 1.2,
		Input = 1.4,
		Dropdown = 1.2,
		Slider = 1.4,
	}

	local function Finish(element, tab, layerInfo)
		if not (typeof(element.ElementFrame) == 'Instance') then
			element.ElementFrame = ProxyFrame()
		end

		if typeof(element.Default) ~= 'Color3' and element.__type == 'Colorpicker' then
			element.Default = Color3.new(1, 1, 1)
		end

		RegisterFlag(element.Flag, element)

		if tab then
			tab:Weigh(ElementWeights[element.__type] or 1)
		end

		if layerInfo then
			element.Layer = layerInfo
		end

		return element
	end

	------------------------------------------------------------------
	-- 各类控件
	------------------------------------------------------------------
	local function AddToggle(box, info, tab)
		local callback = info.Callback
		local element = {
			__type = 'Toggle',
			Title = info.Title,
			Flag = info.Flag,
			Value = info.Value == true,
		}

		local before = Snapshot(box.Container)
		local object
		local ok, err = pcall(function()
			object = box:AddToggle(NextIndex(info.Flag or 'Tog'), {
				Text = tostring(info.Title or '开关'),
				Default = element.Value,
				Tooltip = info.Desc,
				Callback = function(state)
					element.Value = state == true

					if callback then
						callback(element.Value)
					end
				end,
			})
		end)

		if not ok or not object then
			warn('[Pressure] 开关创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = object
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, value)
				element.Value = value == true

				pcall(function()
					object:SetValue(element.Value)
				end)
			end
			element.Get = function()
				return element.Value
			end
			element.Destroy = function()
				pcall(function()
					object:Destroy()
				end)
			end
		end

		return Finish(element, tab)
	end

	local function AddSlider(box, info, tab)
		local callback = info.Callback
		local value = type(info.Value) == 'table' and info.Value or {}
		local min = tonumber(value.Min or info.Min) or 0
		local max = tonumber(value.Max or info.Max) or 100
		local default = tonumber(value.Default or info.Default) or min
		local step = tonumber(info.Step)
		local rounding = step and DecimalsOf(step) or math.max(DecimalsOf(min), DecimalsOf(default))

		if rounding > 4 then
			rounding = 4
		end

		local element = {
			__type = 'Slider',
			Title = info.Title,
			Flag = info.Flag,
			Value = {
				Min = min,
				Max = max,
				Default = default,
			},
		}

		local before = Snapshot(box.Container)
		local object
		local ok, err = pcall(function()
			object = box:AddSlider(NextIndex(info.Flag or 'Sld'), {
				Text = tostring(info.Title or '滑块'),
				Default = default,
				Min = min,
				Max = max,
				Rounding = rounding,
				Prefix = info.Prefix or '',
				Suffix = info.Suffix or '',
				Tooltip = info.Desc,
				Callback = function(newValue)
					newValue = tonumber(newValue) or default

					element.Value.Default = newValue

					if callback then
						callback(newValue)
					end
				end,
			})
		end)

		if not ok or not object then
			warn('[Pressure] 滑块创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = object
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, newValue)
				newValue = tonumber(newValue) or default

				element.Value.Default = newValue

				pcall(function()
					object:SetValue(newValue)
				end)
			end
			element.Get = function()
				return element.Value.Default
			end
			element.Destroy = function()
				pcall(function()
					object:Destroy()
				end)
			end
		end

		return Finish(element, tab)
	end

	-- 下拉框显示文本：内部值保持英文（回调 / 配置仍按原值判断），
	-- 只在界面上显示中文，避免出现「Head / Body / Toggle」这类没翻译的选项。
	local DropdownText = {
		['瞄准部位'] = {
			['Head'] = '头部',
			['HumanoidRootPart'] = '躯干',
			['Closest to Crosshair'] = '准星最近',
			['Random'] = '随机',
		},
		['命中框'] = {
			['Head'] = '头部',
			['Body'] = '身体',
			['Multipoint'] = '多点',
			['Full Body'] = '全身',
		},
		['目标选择'] = {
			['Distance'] = '距离',
			['Crosshair'] = '准星',
			['Lowest HP'] = '最低血量',
		},
		['偏航基准'] = {
			['View'] = '视角',
			['At Targets'] = '目标位置',
		},
		['偏航'] = {
			['Backwards'] = '后仰',
			['Sideways'] = '侧偏',
			['Spin'] = '旋转',
			['Jitter'] = '抖动',
		},
		['俯仰'] = {
			['None'] = '无',
			['Down'] = '下',
			['Up'] = '上',
			['Jitter'] = '抖动',
		},
		['颜色模式'] = {
			['Enemy / Teammate'] = '敌我区分',
			['Team Side'] = '阵营',
			['Player Color'] = '玩家颜色',
		},
		['透视模式'] = {
			['Glow'] = '发光',
			['Outline'] = '描边',
			['Solid'] = '实心',
			['Pulse'] = '脉冲',
			['Rainbow'] = '彩虹',
			['Health'] = '血量',
		},
		['方框样式'] = {
			['Corner'] = '四角',
			['Full'] = '完整',
		},
		['吸附线起点'] = {
			['Bottom'] = '底部',
			['Center'] = '中部',
			['Top'] = '顶部',
		},
		['身体朝向跟随'] = {
			['Camera'] = '相机',
			['Sent Angles'] = '发送角度',
		},
		['开镜准线'] = {
			['Line'] = '线框',
			['Gradient'] = '渐变',
		},
		['透视材质'] = {
			['ForceField'] = '力场',
			['Neon'] = '霓虹',
			['Glass'] = '玻璃',
			['Flat'] = '平面',
		},
		['替换对象'] = {
			['Self'] = '自己',
			['Enemies'] = '敌人',
			['Teammates'] = '队友',
			['Everyone'] = '所有人',
		},
		['角色模型'] = {
			['Anarchist'] = '无政府主义者',
			['IDF'] = '以军',
			['Roblox Avatar'] = 'Roblox 头像',
			['Custom Model'] = '自定义模型',
		},
		['命中标记位置'] = {
			['Crosshair'] = '准星',
			['Where It Landed'] = '命中位置',
			['Both'] = '两者',
		},
		['命中标记动画'] = {
			['Fade'] = '淡出',
			['Expand'] = '扩散',
			['Shrink'] = '收缩',
			['Spin'] = '旋转',
		},
		['命中标记形状'] = {
			['X'] = '叉形',
			['Plus'] = '十字',
			['Square'] = '方形',
			['Circle'] = '圆形',
		},
		['轨迹样式'] = {
			['Line'] = '直线',
			['Beam'] = '光束',
			['Lightning'] = '闪电',
			['Laser'] = '激光柱',
		},
		['轨迹起点'] = {
			['Gun'] = '枪口',
			['Eye'] = '眼睛',
		},
		['侧移模式'] = {
			['Rage'] = 'rage',
			['Legit'] = '低调',
		},
		['天空盒类型'] = {
			['Galaxy'] = '银河',
			['Pink Sky'] = '粉色天空',
			['Sunset'] = '日落',
			['Night'] = '夜晚',
			['Evening'] = '黄昏',
			['Custom'] = '自定义',
		},
		['雾'] = {
			['Default'] = '默认',
			['None'] = '无',
			['Custom'] = '自定义',
		},
		['天气'] = {
			['Off'] = '关闭',
			['Snow'] = '雪',
			['Rain'] = '雨',
		},
		['手套类型'] = {
			['Default'] = '默认',
			['CT Glove'] = 'CT 手套',
			['T Glove'] = 'T 手套',
			['Sports Gloves'] = '运动手套',
			['Operator Gloves'] = '特工手套',
			['Driver Gloves'] = '驾驶手套',
			['Hand Wraps'] = '手部缠带',
		},
		['手套皮肤'] = {
			['Stock'] = '原版',
		},
		['主题'] = {
			['Pink'] = '粉色',
			['Yellow'] = '黄色',
			['White'] = '白色',
			['Black'] = '黑色',
			['Orange'] = '橙色',
			['Lime'] = '青柠',
			['Cyan'] = '青色',
			['Ocean'] = '海洋',
			['Grape'] = '葡萄',
			['Mint'] = '薄荷',
			['Lavender'] = '薰衣草',
			['Sunset'] = '日落',
			['Synthwave'] = '合成波',
			['Ice'] = '冰蓝',
			['默认'] = '默认',
		},
	}

	local function DropdownDisplay(labels, value)
		if type(value) == 'table' then
			local list = {}

			for index, item in ipairs(value) do
				list[index] = labels and labels[item] or item
			end

			return list
		end

		return labels and labels[value] or value
	end

	local function DropdownCanonical(reverse, labels, value)
		if type(value) == 'table' then
			local list = {}

			for index, item in ipairs(value) do
				list[index] = DropdownCanonical(reverse, labels, item)
			end

			return list
		end

		local canonical = reverse[value]

		if canonical ~= nil then
			return canonical
		end
		if labels then
			for key, label in pairs(labels) do
				if label == value then
					return key
				end
			end
		end

		return value
	end

	local function LocalizeDropdown(values, title)
		local labels = DropdownText[title]
		local display, reverse = {}, {}

		for index, value in ipairs(values) do
			local label = labels and labels[value] or value

			display[index] = label

			if reverse[label] == nil then
				reverse[label] = value
			end
		end

		return display, reverse, labels
	end

	local function AddDropdown(box, info, tab)
		local callback = info.Callback
		local values = type(info.Values) == 'table' and info.Values or {}
		local multi = info.Multi == true
		local displayValues, reverse, labels = LocalizeDropdown(values, info.Title)
		local element = {
			__type = 'Dropdown',
			Title = info.Title,
			Flag = info.Flag,
			Value = info.Value,
		}

		local before = Snapshot(box.Container)
		local object
		local ok, err = pcall(function()
			object = box:AddDropdown(NextIndex(info.Flag or 'Drp'), {
				Text = tostring(info.Title or '下拉框'),
				Values = displayValues,
				Default = DropdownDisplay(labels, info.Value),
				Multi = multi,
				Tooltip = info.Desc,
				Callback = function(newValue)
					local canonical = DropdownCanonical(reverse, labels, newValue)

					element.Value = canonical

					if callback then
						callback(canonical)
					end
				end,
			})
		end)

		if not ok or not object then
			warn('[Pressure] 下拉框创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = object
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, newValue)
				element.Value = newValue

				pcall(function()
					object:SetValue(DropdownDisplay(labels, newValue))
				end)
			end
			element.Select = function(_, newValue)
				pcall(function()
					object:SetValue(DropdownDisplay(labels, newValue))
				end)
			end
			element.Refresh = function(_, newValues)
				if type(newValues) ~= 'table' then
					return
				end

				local refreshed, refreshedReverse = LocalizeDropdown(newValues, info.Title)

				reverse = refreshedReverse

				pcall(function()
					object:SetValues(refreshed)
				end)
			end
			element.Get = function()
				return element.Value
			end
			element.Destroy = function()
				pcall(function()
					object:Destroy()
				end)
			end
		end

		return Finish(element, tab)
	end

	local function AddButton(box, info, tab)
		local callback = info.Callback
		local element = {
			__type = 'Button',
			Title = info.Title,
			Flag = info.Flag,
		}

		local before = Snapshot(box.Container)
		local object
		local ok, err = pcall(function()
			object = box:AddButton({
				Text = tostring(info.Title or '按钮'),
				Tooltip = info.Desc,
				Func = function()
					if callback then
						callback(element)
					end
				end,
			})
		end)

		if not ok or not object then
			warn('[Pressure] 按钮创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = object
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function() end
			element.Destroy = function()
				pcall(function()
					object:Destroy()
				end)
			end
		end

		return Finish(element, tab)
	end

	local function AddInput(box, info, tab)
		local callback = info.Callback
		local element = {
			__type = 'Input',
			Title = info.Title,
			Flag = info.Flag,
			Value = tostring(info.Value or ''),
		}

		local before = Snapshot(box.Container)
		local object
		local ok, err = pcall(function()
			object = box:AddInput(NextIndex(info.Flag or 'Inp'), {
				Text = tostring(info.Title or '输入框'),
				Default = element.Value,
				Placeholder = tostring(info.Placeholder or ''),
				-- 默认边打字边回调（配置名需要用）；需要回车才提交时传 Finished = true
				Finished = info.Finished == true,
				ClearTextOnFocus = false,
				Tooltip = info.Desc,
				Callback = function(text)
					element.Value = tostring(text or '')

					if callback then
						callback(element.Value)
					end
				end,
			})
		end)

		if not ok or not object then
			warn('[Pressure] 输入框创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = object
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, text)
				element.Value = tostring(text or '')

				pcall(function()
					object:SetValue(element.Value)
				end)
			end
			element.Get = function()
				return element.Value
			end
			element.Destroy = function()
				pcall(function()
					object:Destroy()
				end)
			end
		end

		return Finish(element, tab)
	end

	local function AddColorpicker(box, info, tab)
		local callback = info.Callback
		local default = typeof(info.Default) == 'Color3' and info.Default or Color3.new(1, 1, 1)

		local element = {
			__type = 'Colorpicker',
			Title = info.Title,
			Flag = info.Flag,
			Default = default,
			Transparency = tonumber(info.Transparency) or 0,
		}

		local before = Snapshot(box.Container)
		local label, picker
		local ok, err = pcall(function()
			label = box:AddLabel({Text = tostring(info.Title or '颜色')})

			if label then
				picker = label:AddColorPicker(NextIndex(info.Flag or 'Clr'), {
					Default = default,
					Title = tostring(info.Title or '颜色'),
					Callback = function(color)
						element.Default = color
						element.Transparency = picker and tonumber(picker.Transparency) or 0

						if callback then
							callback(color)
						end
					end,
				})
			end
		end)

		if not ok or not picker then
			warn('[Pressure] 颜色选择器创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = picker
			element.Label = label
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, color, transparency)
				if type(color) == 'string' then
					color = ToColor(color, element.Default)
				end

				if typeof(color) ~= 'Color3' then
					return
				end

				element.Default = color
				element.Transparency = tonumber(transparency) or element.Transparency

				pcall(function()
					picker:SetValueRGB(color, element.Transparency)
				end)
			end
			element.Get = function()
				return element.Default
			end
			element.Destroy = function()
				pcall(function()
					if picker then
						picker:Destroy()
					end
					if label then
						label:Destroy()
					end
				end)
			end
		end

		return Finish(element, tab)
	end

	local function AddKeybind(box, info, tab)
		local callback = info.Callback
		local element = {
			__type = 'Keybind',
			Title = info.Title,
			Flag = info.Flag,
			Value = tostring(info.Value or 'None'),
		}

		local before = Snapshot(box.Container)
		local label, picker
		local ok, err = pcall(function()
			label = box:AddLabel({Text = tostring(info.Title or '按键')})

			if label then
				picker = label:AddKeyPicker(NextIndex(info.Flag or 'Key'), {
					Text = tostring(info.Title or '按键'),
					Default = element.Value,
					Mode = 'Press',
					Callback = function() end,
					ChangedCallback = function(keycode)
						local name = typeof(keycode) == 'EnumItem' and keycode.Name or tostring(keycode)

						element.Value = name

						if callback then
							callback(name)
						end
					end,
				})
			end
		end)

		if not ok or not picker then
			warn('[Pressure] 按键绑定创建失败：' .. tostring(info.Title) .. ' ' .. tostring(err))
		else
			element.Object = picker
			element.Label = label
			element.ElementFrame = FindNewFrame(box.Container, before)
			element.Set = function(_, key)
				element.Value = tostring(key or 'None')

				pcall(function()
					picker:SetValue({element.Value, 'Press', {}})
				end)
			end
			element.Get = function()
				return element.Value
			end
			element.Destroy = function()
				pcall(function()
					if picker then
						picker:Destroy()
					end
					if label then
						label:Destroy()
					end
				end)
			end
		end

		return Finish(element, tab)
	end

	------------------------------------------------------------------
	-- 分组图标（找不到图标名时 Obsidian 会自动忽略，不会报错）
	------------------------------------------------------------------
	local SectionIcons = {
		['通用'] = 'settings',
		['状态'] = 'info',
		['节点怪物透视'] = 'eye',
		['储物柜透视'] = 'lock',
		['怪物储物柜透视'] = 'ghost',
		['战利品 / 钥匙卡透视'] = 'key',
		['发电机透视'] = 'zap',
		['门透视'] = 'door-open',
		['欺诈房间'] = 'sparkles',
		['自动'] = 'crosshair',
		['移动'] = 'move',
		['防护'] = 'shield',
		['配置'] = 'save',
		['界面'] = 'app-window',
		['关于'] = 'info',
		['静默自瞄'] = 'crosshair',
		['枪械修改'] = 'wrench',
		['Rage'] = 'flame',
		['反自瞄'] = 'shield',
		['武器'] = 'gun',
		['透视（ESP）'] = 'eye',
		['透视 - 材质'] = 'layers',
		['透视 - 方框'] = 'square',
		['透视 - 信息'] = 'info',
		['透视 - 线条'] = 'spline',
		['透视 - 声音'] = 'volume-2',
		['第三人称'] = 'camera',
		['相机'] = 'focus',
		['视图模型透视'] = 'scan-eye',
		['角色替换'] = 'user-round',
		['命中效果'] = 'crosshair',
		['子弹轨迹'] = 'route',
		['命中音效'] = 'volume-1',
		['击杀音效'] = 'volume-2',
		['连跳'] = 'move-vertical',
		['自动侧移'] = 'move-horizontal',
		['光照'] = 'sun',
		['效果'] = 'sparkles',
		['天空盒'] = 'cloud',
		['皮肤更换器'] = 'palette',
		['手套'] = 'hand',
		['名称伪造'] = 'signature',
		['外观'] = 'brush',
		['配置'] = 'save',
		['窗口'] = 'app-window',
		['界面显示'] = 'layout-dashboard',
	}

	local TabDescriptions = {
		['透视'] = '实体 / 储物柜 / 战利品 / 发电机 / 门',
		['防护 / 自动'] = '自动交互 / 移速 / 各类防护',
		['设置'] = '配置 / 主题 / 关于',
		['战斗'] = '静默自瞄 / 武器修改',
		['rage'] = 'Ragebot / 反自瞄 / 换弹',
		['视觉'] = '透视 / 命中标记 / 轨迹',
		['移动'] = '连跳 / 自动侧移',
		['世界'] = '光照 / 天空盒 / 天气',
		['杂项'] = '名称伪造 / 配置 / 界面',
		['功能列表'] = '全部功能 / 按键绑定',
		['皮肤'] = '皮肤 / 手套 / 武器',
	}

	------------------------------------------------------------------
	-- 标签页 / 分组
	------------------------------------------------------------------
	local TabMeta = {}
	TabMeta.__index = TabMeta

	function TabMeta:Weigh(weight)
		self._weight[self._side] = (self._weight[self._side] or 0) + (tonumber(weight) or 1)
	end

	function TabMeta:Section(info)
		self._section = info or {}
		self._box = nil

		return self
	end

	-- 给需要自绘网格的页面（皮肤页）用：返回一个铺满标签页、可滚动的容器。
	-- Obsidian 的标签页没有 UIElements，所以这里单独创建。
	function TabMeta:GetGridPage()
		local raw = self.Raw

		if not raw then
			return nil
		end
		if self._gridPage and self._gridPage.Parent then
			return self._gridPage
		end
		local parent = raw.Container

		if not parent and raw.Sides then
			local side = raw.Sides[1]

			parent = side and side.Parent
		end
		if not parent then
			return nil
		end

		local page = Instance.new'ScrollingFrame'

		page.Name = 'WXGridPage'
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.Size = UDim2.fromScale(1, 1)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.fromScale(0, 0)
		page.ScrollBarThickness = 0
		page.ScrollBarImageTransparency = 1
		page.ZIndex = 5
		page.Parent = parent

		local padding = Instance.new'UIPadding'

		padding.PaddingTop = UDim.new(0, 7)
		padding.PaddingBottom = UDim.new(0, 7)
		padding.PaddingLeft = UDim.new(0, 7)
		padding.PaddingRight = UDim.new(0, 7)
		padding.Parent = page

		self._gridPage = page

		return page
	end

	function TabMeta:Box()
		if self._box and not self._box.Destroyed then
			return self._box
		end

		local section = self._section or {}
		local side = (self._weight[1] <= self._weight[2]) and 1 or 2
		local box = self.Raw:AddGroupbox({
			Name = tostring(section.Title or self.Title),
			IconName = section.Icon or SectionIcons[section.Title],
			Side = side,
		})

		self._side = side
		self._weight[side] = self._weight[side] + 2
		self._box = box

		return box
	end

	function TabMeta:Toggle(info)
		return AddToggle(self:Box(), info or {}, self)
	end

	function TabMeta:Checkbox(info)
		return AddToggle(self:Box(), info or {}, self)
	end

	function TabMeta:Slider(info)
		return AddSlider(self:Box(), info or {}, self)
	end

	function TabMeta:Dropdown(info)
		return AddDropdown(self:Box(), info or {}, self)
	end

	function TabMeta:Button(info)
		return AddButton(self:Box(), info or {}, self)
	end

	function TabMeta:Input(info)
		return AddInput(self:Box(), info or {}, self)
	end

	function TabMeta:Colorpicker(info)
		return AddColorpicker(self:Box(), info or {}, self)
	end

	function TabMeta:Keybind(info)
		return AddKeybind(self:Box(), info or {}, self)
	end

	function TabMeta:Paragraph(info)
		info = info or {}
		info.Title = info.Title or info.Content or ''

		return AddButton(self:Box(), info, self)
	end

	-- 只读文本行（状态显示 / 提示说明）：Obsidian 的 AddLabel 支持 SetText 实时刷新
	function TabMeta:Label(info)
		info = info or {}

		local box = self:Box()
		local text = tostring(info.Title or info.Text or '')
		local element = {
			__type = 'Label',
			Title = info.Title,
			Value = text,
		}

		local label
		local ok, err = pcall(function()
			label = box:AddLabel({
				Text = text,
				Size = tonumber(info.Size) or 14,
				DoesWrap = info.Wrap == true,
			})
		end)

		if not ok or not label then
			warn('[Pressure] 文本行创建失败：' .. text .. ' ' .. tostring(err))
		else
			element.Object = label
			element.Set = function(_, value)
				element.Value = tostring(value or '')

				pcall(function()
					label:SetText(element.Value)
				end)
			end
			element.Get = function()
				return element.Value
			end
			element.Destroy = function()
				pcall(function()
					label:Destroy()
				end)
			end
		end

		self:Weigh(1)

		return element
	end

	------------------------------------------------------------------
	-- 浮动面板（按键提示用）
	------------------------------------------------------------------
	local PanelMeta = {}
	PanelMeta.__index = PanelMeta

	function PanelMeta:SetVisible(visible)
		self.Frame.Visible = visible == true
	end

	function PanelMeta:Destroy()
		pcall(function()
			self.Frame:Destroy()
		end)
	end

	local function CreatePanel(info)
		info = info or {}

		local parent = Lib.ScreenGui

		if not parent then
			local ok, gui = pcall(function()
				return (gethui or function()
					return game:GetService'CoreGui'
				end)()
			end)

			parent = (ok and gui) or game:GetService'CoreGui'
		end

		local frame = Instance.new'Frame'

		frame.Name = info.Name or 'PressurePanel'
		frame.AnchorPoint = info.AnchorPoint or Vector2.new(0, 0)
		frame.Position = info.Position or UDim2.new(0, 16, 0.5, -80)
		frame.Size = info.Size or UDim2.fromOffset(160, 80)
		frame.BackgroundColor3 = Lib.Scheme.MainColor
		frame.BackgroundTransparency = 0.1
		frame.BorderSizePixel = 0
		frame.Visible = info.Visible == true
		frame.ZIndex = 60
		frame.Parent = parent

		local corner = Instance.new'UICorner'

		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame

		local stroke = Instance.new'UIStroke'

		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = Lib.Scheme.OutlineColor
		stroke.Thickness = 1
		stroke.Transparency = 1
		stroke.Parent = frame

		local title = Instance.new'TextLabel'

		title.Name = 'Title'
		title.BackgroundTransparency = 1
		title.Position = UDim2.fromOffset(10, 6)
		title.Size = UDim2.new(1, -20, 0, 18)
		title.Font = Enum.Font.GothamBold
		title.Text = tostring(info.Title or '')
		title.TextColor3 = ToColor(info.TitleColor and info.TitleColor:ToHex(), Lib.Scheme.FontColor)
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 61
		title.Parent = frame

		local content = Instance.new'Frame'

		content.Name = 'Content'
		content.BackgroundTransparency = 1
		content.Position = UDim2.fromOffset(6, 27)
		content.Size = UDim2.new(1, -12, 1, -33)
		content.ZIndex = 61
		content.Parent = frame

		local dragStart, startPosition, dragConnection

		title.Active = true

		title.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			dragStart = input.Position
			startPosition = frame.Position

			if dragConnection then
				dragConnection:Disconnect()
			end

			dragConnection = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragStart = nil

					if dragConnection then
						dragConnection:Disconnect()
						dragConnection = nil
					end
				elseif dragStart then
					local delta = input.Position - dragStart

					frame.Position = UDim2.new(
						startPosition.X.Scale,
						startPosition.X.Offset + delta.X,
						startPosition.Y.Scale,
						startPosition.Y.Offset + delta.Y
					)
				end
			end)
		end)

		return setmetatable({
			Frame = frame,
			Content = content,
			Title = title,
			Stroke = stroke,
		}, PanelMeta)
	end

	------------------------------------------------------------------
	-- 窗口
	------------------------------------------------------------------
	local WindowMeta = {}
	WindowMeta.__index = WindowMeta

	function WindowMeta:Tab(info)
		info = info or {}

		local title = tostring(info.Title or '标签页')
		local raw = self.Raw:AddTab(title, info.Icon, info.Description or TabDescriptions[title])

		local tab = setmetatable({
			Raw = raw,
			Title = title,
			Icon = info.Icon,
			SectionTitle = nil,
			_weight = {0, 0},
			_side = 1,
			_box = nil,
			_section = nil,
		}, TabMeta)

		self.Tabs[#self.Tabs + 1] = tab

		return tab
	end

	function WindowMeta:Section(info)
		info = info or {}

		-- 侧栏分组：一个分组下面挂多个标签页；
		-- Obsidian 没有分组，这里压平成独立标签页：第一页用分组名，
		-- 其余用「分组前两字·页面名」，既保留归属感也不会重名。
		local title = tostring(info.Title or '分组')
		local created = 0

		return {
			Title = title,
			Icon = info.Icon,
			Tab = function(_, tabInfo)
				created = created + 1

				local name = title
				local inner = tabInfo and tabInfo.Title

				if created > 1 and type(inner) == 'string' and inner ~= '' then
					local prefix = title

					if utf8 and utf8.offset then
						local stop = (utf8.offset(title, 3) or (#title + 1)) - 1

						prefix = title:sub(1, stop)
					end

					name = prefix .. '·' .. inner
				end

				return WindowMeta.Tab(self, {
					Title = name,
					Icon = info.Icon,
					Description = tabInfo and tabInfo.Description,
				})
			end,
		}
	end

	function WindowMeta:Dialog(info)
		info = info or {}

		local buttons = {}
		local list = info.Buttons or {}

		for index, button in ipairs(list) do
			local variant = button.Variant

			if variant == 'Secondary' then
				variant = 'Ghost'
			end

			buttons['WXButton' .. index] = {
				Title = tostring(button.Title or '确定'),
				Variant = variant or 'Primary',
				Order = index,
				Callback = button.Callback,
			}
		end

		local ok, dialog = pcall(function()
			return self.Raw:AddDialog(NextIndex('WXDialog'), {
				Title = tostring(info.Title or 'WX HUB'),
				Description = tostring(info.Content or ''),
				AutoDismiss = true,
				OutsideClickDismiss = true,
				FooterButtons = buttons,
			})
		end)

		if not ok then
			warn('[Pressure] 弹窗创建失败：' .. tostring(dialog))
		end

		return dialog
	end

	function WindowMeta:SetToggleKey(key)
		if typeof(key) == 'EnumItem' then
			Lib.ToggleKeybind = key
		end
	end

	-- 手动开 / 关窗口（K 键由 Obsidian 自己处理，这里给脚本内部用）
	function WindowMeta:Toggle(value)
		pcall(function()
			self.Raw:Toggle(value)
		end)
	end

	function WindowMeta:IsOpen()
		return Lib.Toggled == true
	end

	function WindowMeta:SetBackgroundImage(image)
		pcall(function()
			self.Raw:SetBackgroundImage(image)
		end)
	end

	function WindowMeta:SetBackgroundImageTransparency(transparency)
		pcall(function()
			self.Raw:SetBackgroundImageTransparency(transparency)
		end)
	end

	function WindowMeta:IsResizable() end

	function WindowMeta:SetPanelBackground() end

	function WindowMeta:OnDestroy(callback)
		if type(callback) == 'function' then
			Lib:OnUnload(callback)
		end
	end

	--------------------------------------------------------------
	-- 对外兼容层（Engine）
	--------------------------------------------------------------
	local Facade = setmetatable({}, {
		__index = Lib,
	})

	Facade.Creator = {
		Font = 'rbxasset://fonts/families/GothamSSm.json',
		GetThemeProperty = function(_, key)
			if key == 'Text' then
				return Lib.Scheme.FontColor
			elseif key == 'Placeholder' then
				return Lib.Scheme.FontColor:Lerp(Lib.Scheme.MainColor, 0.45)
			elseif key == 'Primary' or key == 'Accent' then
				return Lib.Scheme.AccentColor
			elseif key == 'ElementBackground' then
				return Lib.Scheme.MainColor
			elseif key == 'ElementBackgroundHover' then
				return Lib.Scheme.MainColor:Lerp(Lib.Scheme.AccentColor, 0.08)
			elseif key == 'Background' or key == 'Dialog' then
				return Lib.Scheme.BackgroundColor
			end

			return nil
		end,
	}

	function Facade:CreateWindow(info)
		info = info or {}

		local size = info.Size

		if typeof(size) ~= 'UDim2' then
			size = UDim2.fromOffset(900, 560)
		end

		local ok, raw = pcall(function()
			return Lib:CreateWindow({
				Title = tostring(info.Title or 'WX HUB'),
				Footer = tostring(info.Author or ''),
				Icon = info.Icon,
				IconSize = UDim2.fromOffset(30, 30),
				Size = size,
				CornerRadius = 10,
				AutoShow = true,
				Center = true,
				Resizable = true,
				ShowCustomCursor = false,
				NotifySide = 'Right',
				ToggleKeybind = info.ToggleKey or Enum.KeyCode.K,
				MinContainerWidth = 240,
				SidebarCompacted = false,
				EnableCompacting = true,
				EnableSidebarResize = false,
				Animations = {
					ToggleWindow = true,
					TabSwitch = true,
					Groupbox = true,
					Dropdown = true,
					KeyPicker = true,
				},
			})
		end)

		if not ok or not raw then
			error('[Pressure] Obsidian 窗口创建失败：' .. tostring(raw))
		end

		Lib.ForceCheckbox = true
		Lib:SetNotifySide('Right')

		local window = setmetatable({
			Raw = raw,
			Tabs = {},
			ConfigManager = ConfigManager,
			PendingFlags = nil,
			UIElements = nil,
			Closed = false,
			Destroyed = false,
			Size = size,
		}, WindowMeta)

		window.ConfigManager:CreateConfig('Pressure'):SetAsCurrent()

		Lib:OnUnload(function()
			window.Destroyed = true
		end)

		-- 同步「窗口是否关闭」，原来的按键弹窗/提示逻辑靠这个字段判断
		local runService = game:GetService'RunService'
		local syncConnection = runService.RenderStepped:Connect(function()
			window.Closed = not Lib.Toggled
		end)

		Lib:OnUnload(function()
			pcall(function()
				syncConnection:Disconnect()
			end)
		end)

		return window
	end

	function Facade:Unload()
		if Lib.Unloaded then
			return
		end

		Lib:Unload()
	end

	function Facade:Panel(info)
		return CreatePanel(info)
	end

	function Facade:GetThemes()
		local list = {}

		for _, name in ipairs(ThemeOrder) do
			list[name] = true
		end

		return list
	end

	function Facade:GetCurrentTheme()
		return CurrentTheme
	end

	function Facade:SetTheme(name)
		return ApplyTheme(name)
	end

	function Facade:AddTheme(info)
		if type(info) == 'table' and type(info.Name) == 'string' then
			if not ThemeData[info.Name] then
				ThemeOrder[#ThemeOrder + 1] = info.Name
			end

			ThemeData[info.Name] = ThemeData[info.Name] or {
				name = info.Name,
				bg = {'#0F0F0F', '#0F0F0F'},
				panel = {'#191919', '#191919'},
				accent = {'#7D55FF', '#7D55FF'},
				text = '#FFFFFF',
				muted = '#A3A3A3',
				icon = '#FFFFFF',
				element = '#282828',
				hover = '#1F1F1F',
			}
		end
	end

	function Facade:Notify(info, extra)
		if type(info) == 'table' then
			local ok, result = pcall(function()
				return Lib:Notify({
					Title = tostring(info.Title or info.title or 'HADAL BLACKSITE'),
					Description = tostring(info.Content or info.Description or info.description or ''),
					Time = tonumber(info.Duration or info.Time) or 4,
					Icon = info.Icon,
					TitleColor = info.TitleColor,
					DescriptionColor = info.DescriptionColor,
					IconColor = info.IconColor,
				})
			end)

			return ok and result or nil
		end

		local ok, result = pcall(function()
			return Lib:Notify(info, extra)
		end)

		return ok and result or nil
	end

	ObsidianUI.Library = Lib
	ObsidianUI.Window = Facade
	ObsidianUI.ConfigManager = ConfigManager
	ObsidianUI.Themes = ThemeData
	ObsidianUI.CreatePanel = CreatePanel

	Engine = Facade
end

--------------------------------------------------------------------------------
-- 界面：Obsidian（与 YZbloxstrike 同款外观）
--------------------------------------------------------------------------------
-- 窗口 / 标签页 / 左右分组 / 控件全部由 Obsidian 渲染，
-- 原来的 STATE / ESP_SETTINGS / 回调逻辑保持不变，只换了外壳。

local notified = setmetatable({}, { __mode = "k" })
local pushNotice      -- 弹出 Obsidian 通知
local refreshButtons  -- 把 STATE / ESP_SETTINGS 同步回界面
local syncStatusUI    -- 刷新「状态」区的三行文本
local gui             -- 卸载兼容

do
	local Win = Engine:CreateWindow{
		Title = "YZ HUB｜压力",
		IconSize = 38,
		Author = "y制作",
		Folder = "zaml/pressure",
		Size = UDim2.fromOffset(900, 600),
		MinSize = Vector2.new(420, 260),
		MaxSize = Vector2.new(8192, 8192),
		Theme = "默认",
		Transparent = true,
		Acrylic = true,
		OutlineTransparency = 0,
		OutlineThickness = 5,
		OutlineAnimated = true,
		OutlineSpeed = 90,
		SideBarWidth = 200,
		HideSearchBar = false,
		ScrollBarEnabled = true,
		ToggleKey = Enum.KeyCode.K,
		NewElements = false,
		OpenButton = {
			Title = "压力",
			Enabled = true,
			OnlyMobile = true,
			DragHandle = false,
			IconSize = 30,
			StrokeThickness = 5,
			OutlineAnimated = true,
			OutlineSpeed = 90,
		},
	}

	Win:SetPanelBackground(false)

	-- 想复刻 YZbloxstrike 那种壁纸背景：把图片直链填进来，留空就是纯色面板
	local WALLPAPER_URL = ""
	if WALLPAPER_URL ~= "" then
		pcall(function()
			Win:SetBackgroundImage(WALLPAPER_URL)
			Win:SetBackgroundImageTransparency(0.72)
		end)
	end

	local uiConns = {}
	local function track(conn)
		uiConns[#uiConns + 1] = conn
		return conn
	end

	-- 窗口显隐同步到 STATE.panelVisible（外部脚本会读这个字段）
	track(game:GetService("RunService").RenderStepped:Connect(function()
		STATE.panelVisible = Engine.Toggled == true
	end))

	pushNotice = function(title, content, color)
		pcall(function()
			Engine:Notify({
				Title = tostring(title or "HADAL BLACKSITE"),
				Content = tostring(content or ""),
				TitleColor = color,
				Time = 5,
			})
		end)
	end

	------------------------------------------------------------------
	-- 开关绑定：STATE[key] <-> 界面开关
	------------------------------------------------------------------
	local toggleRefs = {}
	local espWidgets = {}

	local function bindToggle(tab, key, label, desc)
		local ref = tab:Toggle{
			Title = label,
			Value = STATE[key] == true,
			Flag = "tg_" .. key,
			Desc = desc,
			Callback = function(v)
				STATE[key] = v == true
				if key == "removeLights" then
					if STATE.removeLights then
						if applyRemovalNow then applyRemovalNow() end
					else
						if restoreHiddenNow then restoreHiddenNow() end
					end
				elseif key == "doorEsp" and STATE[key] and refreshDoorScan then
					refreshDoorScan()
				elseif key == "antiAbomination" and STATE[key] and applyAntiAbominationNow then
					applyAntiAbominationNow()
				elseif key == "antiFirewall" and STATE[key] and applyAntiFirewallNow then
					applyAntiFirewallNow()
				elseif key == "antiTurret" and STATE[key] and applyAntiTurretNow then
					applyAntiTurretNow()
				end
			end,
		}
		toggleRefs[key] = ref
		return ref
	end

	refreshButtons = function()
		for key, ref in pairs(toggleRefs) do
			pcall(function()
				ref:Set(STATE[key] == true)
			end)
		end
		if STATE.espDistanceSlider then
			pcall(function()
				STATE.espDistanceSlider:Set(STATE.espDistance)
			end)
		end
		for key, w in pairs(espWidgets) do
			local s = ESP_SETTINGS[key]
			if s then
				pcall(function() w.fill:Set(math.floor((s.opacity or s.defaultOpacity or 0.5) * 100 + 0.5)) end)
				pcall(function() w.outline:Set(math.floor((s.outlineOpacity or s.defaultOutlineOpacity or 1) * 100 + 0.5)) end)
				pcall(function() w.text:Set(math.floor((s.textOpacity or s.defaultTextOpacity or 1) * 100 + 0.5)) end)
				pcall(function() w.name:Set(s.showName ~= false) end)
				pcall(function() w.studs:Set(s.showStuds ~= false) end)
				pcall(function() w.color:Set(s.color or s.defaultColor) end)
			end
		end
	end

	------------------------------------------------------------------
	-- 透视标签页
	------------------------------------------------------------------
	local espTab = Win:Tab{
		Title = "透视",
		Icon = "eye",
		Description = "实体 / 储物柜 / 战利品 / 发电机 / 门",
	}

	espTab:Section{ Title = "通用", Icon = "settings" }

	bindToggle(espTab, "notifier", "实体警报通知", "发现实体 / 假门 / 钥匙卡时弹出通知")
	STATE.espDistanceSlider = espTab:Slider{
		Title = "透视距离（0 = 默认）",
		Value = { Min = 0, Max = 3000, Default = STATE.espDistance },
		Suffix = " 格",
		Flag = "esp_distance",
		Desc = "超过这个距离就不再高亮 / 显示标签，0 表示按各自默认距离",
		Callback = function(v) STATE.espDistance = tonumber(v) or 0 end,
	}
	bindToggle(espTab, "stealth", "探照灯隐身", "拦截探照灯上报，让它发现不了你")
	bindToggle(espTab, "removeLights", "隐藏探照灯", "本地隐藏探照灯的模型和光效")
	bindToggle(espTab, "eyeBlock", "屏蔽 Eyefestation 凝视", "阻断 Eyefestation 的凝视射线与凝视伤害")
	bindToggle(espTab, "sound", "警报音效", "弹出警报通知时播放提示音")

	espTab:Section{ Title = "状态", Icon = "info" }

	local trickLabel = espTab:Label{ Title = "欺诈房间：无", Size = 14 }
	local monsterLabel = espTab:Label{ Title = "怪物储物柜：无", Size = 14 }
	local mainLabel = espTab:Label{ Title = "实体：0   探照灯：0   储物柜：0   战利品：0", Size = 14 }

	local function setText(element, text)
		if element and element:Get() ~= text then
			pcall(function() element:Set(text) end)
		end
	end

	syncStatusUI = function(entityCount, lightCount, lockerCount, fakeLockers, lootCount, tricksterActive)
		setText(mainLabel, string.format("实体：%d   探照灯：%d   储物柜：%d   战利品：%d",
			entityCount or 0, lightCount or 0, lockerCount or 0, lootCount or 0))
		setText(trickLabel, tricksterActive and "欺诈房间：检测到假房间" or "欺诈房间：无")
		setText(monsterLabel, (fakeLockers or 0) > 0 and "怪物储物柜：检测到" or "怪物储物柜：无")
	end

	------------------------------------------------------------------
	-- 各类透视的分组（开关 + 填充 / 描边 / 文字透明度 + 名称 / 距离 + 颜色）
	------------------------------------------------------------------
	local ESP_GROUPS = {
		{ key = "esp",              title = "节点怪物透视",       icon = "eye",       desc = "高亮并标注 A-60、Angler 这类节点怪物" },
		{ key = "lockerEsp",        title = "储物柜透视",         icon = "lock",      desc = "高亮可以躲藏的储物柜" },
		{ key = "monsterLockerEsp", title = "怪物储物柜透视",     icon = "ghost",     desc = "高亮伪装成普通储物柜的怪物储物柜" },
		{ key = "lootEsp",          title = "战利品 / 钥匙卡透视", icon = "key",      desc = "高亮钥匙卡、密码纸、电池和稀有物品" },
		{ key = "generatorEsp",     title = "发电机透视",         icon = "zap",       desc = "高亮还没修好的发电机" },
		{ key = "doorEsp",          title = "门透视",             icon = "door-open", desc = "高亮路线上的门，锁住的门单独标色" },
		{ key = "tricksterRoom",    title = "欺诈房间",           icon = "sparkles",  desc = "高亮欺诈者伪造的假房间（TricksterRoom）" },
	}

	for _, spec in ipairs(ESP_GROUPS) do
		local key = spec.key
		local s = ESP_SETTINGS[key]
		if s then
			espTab:Section{ Title = spec.title, Icon = spec.icon }

			bindToggle(espTab, key, "开启透视", spec.desc)

			local fill = espTab:Slider{
				Title = "填充不透明度",
				Value = { Min = 0, Max = 100, Default = math.floor((s.opacity or s.defaultOpacity or 0.5) * 100 + 0.5) },
				Suffix = "%",
				Flag = "fill_" .. key,
				Callback = function(v)
					local st = ESP_SETTINGS[key]
					if st then st.opacity = math.clamp(tonumber(v) or 50, 0, 100) / 100 end
				end,
			}
			local outline = espTab:Slider{
				Title = "描边不透明度",
				Value = { Min = 0, Max = 100, Default = math.floor((s.outlineOpacity or s.defaultOutlineOpacity or 1) * 100 + 0.5) },
				Suffix = "%",
				Flag = "out_" .. key,
				Callback = function(v)
					local st = ESP_SETTINGS[key]
					if st then st.outlineOpacity = math.clamp(tonumber(v) or 100, 0, 100) / 100 end
				end,
			}
			local textOp = espTab:Slider{
				Title = "文字不透明度",
				Value = { Min = 0, Max = 100, Default = math.floor((s.textOpacity or s.defaultTextOpacity or 1) * 100 + 0.5) },
				Suffix = "%",
				Flag = "lbl_" .. key,
				Callback = function(v)
					local st = ESP_SETTINGS[key]
					if st then st.textOpacity = math.clamp(tonumber(v) or 100, 0, 100) / 100 end
				end,
			}

			local nameToggle = espTab:Toggle{
				Title = "显示名称",
				Value = s.showName ~= false,
				Flag = "name_" .. key,
				Callback = function(v)
					local st = ESP_SETTINGS[key]
					if st then st.showName = v == true end
				end,
			}
			local studsToggle = espTab:Toggle{
				Title = "显示距离",
				Value = s.showStuds ~= false,
				Flag = "studs_" .. key,
				Callback = function(v)
					local st = ESP_SETTINGS[key]
					if st then st.showStuds = v == true end
				end,
			}

			local colorPicker = espTab:Colorpicker{
				Title = "颜色",
				Default = s.color or s.defaultColor or Color3.fromRGB(255, 255, 255),
				Flag = "color_" .. key,
				Callback = function(color)
					local st = ESP_SETTINGS[key]
					if st then st.color = color end
				end,
			}

			espTab:Button{
				Title = "恢复默认",
				Flag = "reset_" .. key,
				Desc = "把这一组的不透明度、颜色、名称 / 距离显示恢复成默认值",
				Callback = function()
					local st = ESP_SETTINGS[key]
					if not st then return end
					st.opacity = st.defaultOpacity
					st.outlineOpacity = st.defaultOutlineOpacity
					st.textOpacity = st.defaultTextOpacity
					st.color = nil
					st.showName = true
					st.showStuds = true
					pcall(function() fill:Set(math.floor((st.defaultOpacity or 0.5) * 100 + 0.5)) end)
					pcall(function() outline:Set(math.floor((st.defaultOutlineOpacity or 1) * 100 + 0.5)) end)
					pcall(function() textOp:Set(math.floor((st.defaultTextOpacity or 1) * 100 + 0.5)) end)
					pcall(function() nameToggle:Set(true) end)
					pcall(function() studsToggle:Set(true) end)
					pcall(function() colorPicker:Set(st.defaultColor) end)
				end,
			}

			espWidgets[key] = {
				fill = fill,
				outline = outline,
				text = textOp,
				name = nameToggle,
				studs = studsToggle,
				color = colorPicker,
			}
		end
	end

	------------------------------------------------------------------
	-- 防护 / 自动标签页
	------------------------------------------------------------------
	local antiTab = Win:Tab{
		Title = "防护 / 自动",
		Icon = "shield",
		Description = "自动交互 / 移速 / 各类防护",
	}

	antiTab:Section{ Title = "自动", Icon = "crosshair" }
	bindToggle(antiTab, "autoQte", "自动完成小游戏", "自动处理氧气、修理、钓鱼、数学、虚空储物柜等小游戏")

	antiTab:Section{ Title = "移动", Icon = "move" }
	bindToggle(antiTab, "walkBoost", "行走加速", "修改行走速度，关闭后恢复默认")
	antiTab:Slider{
		Title = "行走速度",
		Value = { Min = 16, Max = 50, Default = STATE.walkSpeed },
		Flag = "walk_speed",
		Callback = function(v) STATE.walkSpeed = tonumber(v) or 24 end,
	}
	bindToggle(antiTab, "swimBoost", "水下加速", "修改水下游泳速度")
	antiTab:Slider{
		Title = "水下游泳速度",
		Value = { Min = 18, Max = 120, Default = STATE.swimSpeed },
		Flag = "swim_speed",
		Callback = function(v) STATE.swimSpeed = tonumber(v) or 50 end,
	}

	antiTab:Section{ Title = "防护", Icon = "shield" }
	bindToggle(antiTab, "antiAbomination", "防 Abomination", "拦截 Abomination 的伤害，并移除场景里的 Abomination")
	bindToggle(antiTab, "blockAllDamage", "无敌模式", "拦截所有 LocalDamage 伤害并开启本地免伤")
	bindToggle(antiTab, "infiniteOxygen", "无限氧气", "氧气锁定为 100，不再消耗")
	bindToggle(antiTab, "tripwireEsp", "绊线透视", "高亮场景里的绊线（Tripwire）")
	bindToggle(antiTab, "antiFirewall", "防防火墙", "拦截防火墙伤害，并关闭场景里的防火墙")
	bindToggle(antiTab, "antiTurret", "防炮塔", "拦截炮塔伤害与「已被发现」的上报")
	bindToggle(antiTab, "antiPandemonium", "防 Pandemonium", "移除场景里的 Pandemonium 及其变体")
	bindToggle(antiTab, "antiCandles", "防蜡烛怪", "移除蜡烛怪（StatueRoot / BiggerStatue）")
	bindToggle(antiTab, "antiMines", "防地雷 / 绊线", "让地雷失效，并移除场景里的绊线")

	------------------------------------------------------------------
	-- 配置：沿用 pressure_esp_config_<名称>.json 存档格式
	------------------------------------------------------------------
	local DEFAULT_CONFIG_NAME = "default"
	local configName = DEFAULT_CONFIG_NAME
	local themeNames = {}
	local themeDropdown, cfgDropdown, cfgNameInput
	local suppressCfgLoad = false

	local function sanitizeConfigName(name)
		-- 只去掉文件名里不能出现的字符，中文配置名可以正常使用
		name = tostring(name or ""):gsub('[%c\\/:*?"<>|]', ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" then name = DEFAULT_CONFIG_NAME end
		return name
	end

	local function configPathFor(name)
		return "pressure_esp_config_" .. sanitizeConfigName(name) .. ".json"
	end

	local function colorToTable(c)
		if typeof(c) ~= "Color3" then return nil end
		return { r = math.floor(c.R * 255 + 0.5), g = math.floor(c.G * 255 + 0.5), b = math.floor(c.B * 255 + 0.5) }
	end

	local function tableToColor(t)
		if type(t) ~= "table" then return nil end
		local r, g, b = tonumber(t.r), tonumber(t.g), tonumber(t.b)
		if not r or not g or not b then return nil end
		return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
	end

	local function listConfigs()
		local out, seen = {}, {}
		local ok, files = pcall(function() return listfiles and listfiles("") end)
		if ok and type(files) == "table" then
			for _, f in ipairs(files) do
				local name = tostring(f):match("([^/\\]+)$") or tostring(f)
				local cfg = name:match("^pressure_esp_config_(.+)%.json$")
				if cfg then
					local clean = sanitizeConfigName(cfg)
					if clean ~= "" and not seen[clean] then seen[clean] = true out[#out + 1] = clean end
				end
			end
		end
		for _, name in ipairs({ configName, DEFAULT_CONFIG_NAME }) do
			local p = configPathFor(name)
			local ok2 = pcall(function() return readfile(p) end)
			local clean = sanitizeConfigName(name)
			if ok2 and not seen[clean] then seen[clean] = true out[#out + 1] = clean end
		end
		table.sort(out)
		return out
	end

	local function saveConfig(name)
		local finalName = sanitizeConfigName(name or configName)
		local path = configPathFor(finalName)
		local data = {
			name = finalName,
			state = {},
			esp = {},
			ui = { theme = Engine:GetCurrentTheme() },
		}
		for k, v in pairs(STATE) do
			if type(v) == "boolean" or k == "espDistance" then data.state[k] = v end
		end
		for k, s in pairs(ESP_SETTINGS) do
			if type(s) == "table" then
				data.esp[k] = {
					opacity = s.opacity,
					outlineOpacity = s.outlineOpacity,
					textOpacity = s.textOpacity,
					showName = s.showName,
					showStuds = s.showStuds,
					color = colorToTable(s.color),
				}
			end
		end
		local ok, encoded = pcall(function() return game:GetService("HttpService"):JSONEncode(data) end)
		if not ok then return false, "编码失败：" .. tostring(encoded) end
		local ok2, err = pcall(function() writefile(path, encoded) end)
		if not ok2 then return false, "写入失败：" .. tostring(err) end
		return true, finalName, path
	end

	local function loadConfig(name)
		local finalName = sanitizeConfigName(name or configName)
		local path = configPathFor(finalName)
		local ok, raw = pcall(function() return readfile(path) end)
		if not ok then
			ok, raw = pcall(function() return readfile("pressure_esp_config.json") end)
			path = "pressure_esp_config.json"
		end
		if not ok or type(raw) ~= "string" or raw == "" then return false, "找不到配置文件" end
		local ok2, data = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
		if not ok2 or type(data) ~= "table" then return false, "配置解析失败" end
		if type(data.state) == "table" then
			if type(data.state.espDistance) == "number" then
				STATE.espDistance = data.state.espDistance
				pcall(function() STATE.espDistanceSlider:Set(data.state.espDistance) end)
			end
			for k, v in pairs(data.state) do
				if type(STATE[k]) == "boolean" and type(v) == "boolean" then
					STATE[k] = v
				end
			end
		end
		if type(data.esp) == "table" then
			for k, s in pairs(data.esp) do
				local dst = ESP_SETTINGS[k]
				if type(dst) == "table" and type(s) == "table" then
					if type(s.opacity) == "number" then dst.opacity = math.clamp(s.opacity, 0, 1) end
					if type(s.outlineOpacity) == "number" then dst.outlineOpacity = math.clamp(s.outlineOpacity, 0, 1) end
					if type(s.textOpacity) == "number" then dst.textOpacity = math.clamp(s.textOpacity, 0, 1) end
					if type(s.showName) == "boolean" then dst.showName = s.showName end
					if type(s.showStuds) == "boolean" then dst.showStuds = s.showStuds end
					if s.color ~= nil then dst.color = tableToColor(s.color) else dst.color = nil end
				end
			end
		end
		if type(data.ui) == "table" and type(data.ui.theme) == "string" then
			pcall(function() Engine:SetTheme(data.ui.theme) end)
			if themeDropdown then
				pcall(function() themeDropdown:Refresh(themeNames) end)
				pcall(function() themeDropdown:Select(data.ui.theme) end)
			end
		end
		pcall(refreshButtons)
		if STATE.removeLights then
			pcall(function() if applyRemovalNow then applyRemovalNow() end end)
		else
			pcall(function() if restoreHiddenNow then restoreHiddenNow() end end)
		end
		pcall(function() if STATE.antiAbomination and applyAntiAbominationNow then applyAntiAbominationNow() end end)
		pcall(function() if STATE.antiFirewall and applyAntiFirewallNow then applyAntiFirewallNow() end end)
		pcall(function() if STATE.antiTurret and applyAntiTurretNow then applyAntiTurretNow() end end)
		return true, (type(data.name) == "string" and data.name ~= "" and data.name) or finalName, path
	end

	local function deleteConfig(name)
		local finalName = sanitizeConfigName(name or configName)
		local path = configPathFor(finalName)
		local ok, err = pcall(function()
			if delfile then delfile(path) else error("缺少 delfile") end
		end)
		if not ok then return false, "删除失败：" .. tostring(err) end
		return true, finalName, path
	end

	------------------------------------------------------------------
	-- 设置标签页
	------------------------------------------------------------------
	local setTab = Win:Tab{
		Title = "设置",
		Icon = "settings",
		Description = "配置 / 主题 / 关于",
	}

	setTab:Section{ Title = "配置", Icon = "save" }
	setTab:Label{ Title = "配置文件保存在脚本目录：pressure_esp_config_名字.json", Size = 13, Wrap = true }

	cfgNameInput = setTab:Input{
		Title = "配置名称",
		Value = configName,
		Placeholder = "输入配置名称（支持中文）",
		Flag = "cfg_name",
		Desc = "改完名称后点「保存配置」会另存为新配置",
		Callback = function(text)
			configName = sanitizeConfigName(text)
		end,
	}

	local function configNames()
		local list = listConfigs()
		local has = false
		for _, n in ipairs(list) do
			if n == configName then has = true break end
		end
		if not has then list[#list + 1] = configName end
		table.sort(list)
		return list
	end

	local function refreshConfigList()
		if not cfgDropdown then return end
		local list = configNames()
		suppressCfgLoad = true
		pcall(function() cfgDropdown:Refresh(list) end)
		pcall(function() cfgDropdown:Select(configName) end)
		suppressCfgLoad = false
	end

	cfgDropdown = setTab:Dropdown{
		Title = "配置列表",
		Values = configNames(),
		Value = configName,
		Flag = "cfg_list",
		Desc = "选中一条就读取该配置",
		Callback = function(v)
			if suppressCfgLoad then return end
			if type(v) == "table" then v = v[1] end
			if type(v) ~= "string" or v == "" then return end
			configName = sanitizeConfigName(v)
			pcall(function() cfgNameInput:Set(configName) end)
			local ok, finalName = loadConfig(configName)
			if ok then
				pushNotice("配置", "已读取：" .. tostring(finalName or configName))
			else
				pushNotice("配置", "读取失败：" .. tostring(finalName))
			end
			refreshConfigList()
		end,
	}

	setTab:Button{
		Title = "保存配置",
		Flag = "cfg_save",
		Desc = "把当前开关 / 滑条 / 颜色写入同名配置文件",
		Callback = function()
			configName = sanitizeConfigName(configName)
			local ok, finalName = saveConfig(configName)
			if ok then
				pushNotice("配置", "已保存：" .. tostring(finalName))
			else
				pushNotice("配置", "保存失败：" .. tostring(finalName))
			end
			refreshConfigList()
		end,
	}

	setTab:Button{
		Title = "读取配置",
		Flag = "cfg_load",
		Desc = "读取当前名称对应的配置文件",
		Callback = function()
			configName = sanitizeConfigName(configName)
			local ok, finalName = loadConfig(configName)
			if ok then
				pushNotice("配置", "已读取：" .. tostring(finalName or configName))
			else
				pushNotice("配置", "读取失败：" .. tostring(finalName))
			end
			refreshConfigList()
		end,
	}

	setTab:Button{
		Title = "删除配置",
		Flag = "cfg_delete",
		Desc = "删除当前名称对应的配置文件",
		Callback = function()
			configName = sanitizeConfigName(configName)
			local ok, finalName = deleteConfig(configName)
			if ok then
				pushNotice("配置", "已删除：" .. tostring(finalName))
			else
				pushNotice("配置", "删除失败：" .. tostring(finalName))
			end
			refreshConfigList()
		end,
	}

	setTab:Button{
		Title = "刷新配置列表",
		Flag = "cfg_refresh",
		Callback = function()
			refreshConfigList()
			pushNotice("配置", "配置列表已刷新")
		end,
	}

	setTab:Section{ Title = "界面", Icon = "app-window" }

	for name in pairs(Engine:GetThemes()) do
		themeNames[#themeNames + 1] = name
	end
	table.sort(themeNames)

	themeDropdown = setTab:Dropdown{
		Title = "主题",
		Values = themeNames,
		Value = Engine:GetCurrentTheme(),
		Flag = "theme",
		Desc = "切换整套界面配色",
		Callback = function(v)
			if type(v) == "table" then v = v[1] end
			if type(v) ~= "string" or v == Engine:GetCurrentTheme() then return end
			pcall(function() Engine:SetTheme(v) end)
		end,
	}

	setTab:Section{ Title = "关于", Icon = "info" }
	setTab:Label{ Title = "HADAL BLACKSITE（Pressure）· 界面：Obsidian（YZbloxstrike 同款）", Size = 13, Wrap = true }
	setTab:Label{ Title = "K 开关窗口　·　Alt 锁定 / 解锁鼠标　·　颜色块右键可复制 / 粘贴颜色", Size = 13, Wrap = true }

	setTab:Button{
		Title = "卸载脚本",
		Flag = "unload_script",
		Desc = "移除界面、高亮、通知，并还原所有本地修改",
		Callback = function()
			if _G.PressureESP and _G.PressureESP.Stop then
				pcall(function() _G.PressureESP.Stop() end)
			end
		end,
	}

	-- 快捷键：K 开关窗口（Obsidian 自带），Alt 切换鼠标锁定
	do
		local cursorLocked = false
		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt then
				cursorLocked = not cursorLocked
				if cursorLocked then
					UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
					UserInputService.MouseIconEnabled = false
				else
					UserInputService.MouseBehavior = Enum.MouseBehavior.Default
					UserInputService.MouseIconEnabled = true
				end
			end
		end))
	end

	gui = {
		Parent = true,
		Destroy = function()
			for _, c in ipairs(uiConns) do
				pcall(function() c:Disconnect() end)
			end
			pcall(function() Engine:Unload() end)
		end,
	}

	task.defer(function()
		refreshConfigList()
	end)
end


local function playAlert(name)
    if not STATE.sound then return end
    local pitches = { angler = 1.05, blitz = 1.35, chainsmoker = 0.8, froger = 0.95, pinkie = 1.55, monsterlocker = 0.82,
        keycard = 1.45, ridgekeycard = 1.55, innerkeycard = 1.6, passwordpaper = 1.25 }
    local snd = Instance.new("Sound")
    snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
    snd.Volume = 1.25
    snd.PlaybackSpeed = pitches[norm(name)] or 1.15
    pcall(function() SoundService:PlayLocalSound(snd) end)
    task.delay(2, function() pcall(function() snd:Destroy() end) end)
end

--------------------------------------------------------------------------------
-- 通知：交给 Obsidian 的 Notify（与 YZbloxstrike 同款提示条）
--------------------------------------------------------------------------------

local function showNotification(name, color, header)
    if not STATE.notifier then return end
    pushNotice(header or "节点实体", name, color)
    playAlert(name)
end

local function notifyNode(rec)
    if notified[rec.root] then return end
    notified[rec.root] = true
    showNotification(rec.name, rec.color)
end

-- Searchlights: client-side stealth + optional local visual removal
--------------------------------------------------------------------------------

local slRemotes = setmetatable({}, { __mode = "k" })
local slRoots = setmetatable({}, { __mode = "k" })
local hiddenOriginal = setmetatable({}, { __mode = "k" })
local hiddenTrees = setmetatable({}, { __mode = "k" })
local namecallHooked = false
local oldNamecall, ourNamecall, gameMeta

local function getRootFromRemote(remote)
    if not remote or remote.Name ~= "RemoteEvent" or not remote:IsA("RemoteEvent") then return nil end
    local p = remote.Parent
    if not p then return nil end
    if p:FindFirstChild("Eyes") then return p end
    if p:FindFirstChild("Kill") and p:FindFirstChild("RemoteEvent") == remote then return p end
    if tostring(p.Name):lower():find("searchlight", 1, true) then return p end
    return nil
end

local function registerSearchlightRemote(remote)
    local existing = slRemotes[remote]
    if existing then return existing end
    local root = getRootFromRemote(remote)
    if not root then return nil end
    slRemotes[remote] = root
    slRoots[root] = true
    return root
end

--------------------------------------------------------------------------------
-- Eyefestation Block: block gaze raycast + swallow Eyefestation LocalDamage
--------------------------------------------------------------------------------

local eyeRayBlockPart = nil

local function getEyeRayBlockPart()
    if eyeRayBlockPart then return eyeRayBlockPart end
    local ok, part = pcall(function()
        local p = Instance.new("Part")
        p.Name = "PressureESP_RayBlock"
        p.Size = Vector3.new(1, 1, 1)
        p.Anchored = true
        p.CanCollide = true
        p.Transparency = 0
        p.Parent = nil
        return p
    end)
    eyeRayBlockPart = ok and part or nil
    return eyeRayBlockPart
end

local function isEyefestationGazeIgnore(ignore)
    if type(ignore) ~= "table" then return false end
    for i = 1, 8 do
        local v = ignore[i]
        if v == nil then break end
        if typeof(v) == "Instance" and v:IsA("Model") then
            local n = v.Name
            if n == "Eyefestation" or (n:lower():find("eyefestation", 1, true) and v:FindFirstChild("Face")) then
                return true
            end
        end
    end
    return false
end

local function isEyefestationDamageArgs(a2, a4)
    local s2 = type(a2) == "string" and a2:lower() or ""
    local s4 = type(a4) == "string" and a4:lower() or ""
    return s2:find("eyefestation", 1, true) ~= nil or s4:find("eyefestation", 1, true) ~= nil
end

local function isAbominationDamageArgs(a2, a4)
    local s2 = type(a2) == "string" and a2:lower() or ""
    local s4 = type(a4) == "string" and a4:lower() or ""
    return s2:find("abomination", 1, true) ~= nil
        or s4:find("abomination", 1, true) ~= nil
end

local function isFirewallDamageArgs(a2, a4)
    local s2 = type(a2) == "string" and a2:lower() or ""
    local s4 = type(a4) == "string" and a4:lower() or ""
    return s2 == "jetsuittrack"
        or s2:find("firewall", 1, true) ~= nil
        or s4:find("firewall", 1, true) ~= nil
        or s2 == "sittingitout"
end

local function isTurretDamageArgs(a2, a4)
    local s2 = type(a2) == "string" and a2:lower() or ""
    local s4 = type(a4) == "string" and a4:lower() or ""
    return s2:find("turret", 1, true) ~= nil
        or s4:find("turret", 1, true) ~= nil
        or s2:find("internaldefense", 1, true) ~= nil
        or s4:find("internaldefense", 1, true) ~= nil
        or s2:find("defensesystem", 1, true) ~= nil
        or s4:find("defensesystem", 1, true) ~= nil
        or s2 == "ids"
end

do
    local function shouldBlockDamage(self, ...)
        if STATE.blockAllDamage and typeof(self) == "Instance" and self.Name == "Rag" and (...) == true then return true end
        if typeof(self) ~= "Instance" or self.Name ~= "LocalDamage" or not self:IsA("RemoteEvent") then return false end
        if STATE.blockAllDamage then return true end
        local a1, a2, a3, a4 = ...
        if STATE.eyeBlock and isEyefestationDamageArgs(a2, a4) then return true end
        if STATE.antiAbomination and isAbominationDamageArgs(a2, a4) then return true end
        if STATE.antiFirewall and isFirewallDamageArgs(a2, a4) then return true end
        if STATE.antiTurret and isTurretDamageArgs(a2, a4) then return true end
        return false
    end

    local function shouldBlockTurretRemote(self, ...)
        if not STATE.antiTurret or typeof(self) ~= "Instance" then return false end
        local n = self.Name
        if n == "DesiredLocation" then
            -- the "turret spotted me" report: (true) with no second argument
            local p = self.Parent
            local a1, a2 = ...
            return p ~= nil and p.Name == "TurretSpawn" and a1 == true and a2 == nil
        end
        if n == "CheckKill" and self:IsA("RemoteEvent") then
            local p = self.Parent
            return p and (p.Name:lower():find("turret", 1, true) ~= nil or p:FindFirstChild("TurretNeon") ~= nil or p:FindFirstChild("BaseJoint") ~= nil)
        end
        return false
    end

    local ok, mt = pcall(getrawmetatable, game)
    if ok and mt and mt.__namecall then
        gameMeta = mt
        oldNamecall = mt.__namecall
        ourNamecall = wrap(function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" and typeof(self) == "Instance" then
                if STATE.stealth and self.Name == "RemoteEvent" then
                    local root = slRemotes[self]
                    if root == nil then root = registerSearchlightRemote(self) end
                    if root then return nil end
                end
                if shouldBlockDamage(self, ...) then return nil end
                if shouldBlockTurretRemote(self, ...) then return nil end
            elseif method == "FindPartOnRayWithIgnoreList" and STATE.eyeBlock then
                if typeof(self) == "Instance" and self:IsA("WorldRoot") then
                    local ray, ignore = ...
                    if isEyefestationGazeIgnore(ignore) then
                        local blocker = getEyeRayBlockPart()
                        if blocker then return blocker end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
        pcall(function() setreadonly(mt, false) end)
        mt.__namecall = ourNamecall
        pcall(function() setreadonly(mt, true) end)
        namecallHooked = true
    end

    -- Backup: hook FireServer function directly in case namecall is bypassed/wrapped.
    pcall(function()
        if type(hookfunction) ~= "function" then return end
        local events = ReplicatedStorage:FindFirstChild("Events")
        local ld = events and events:FindFirstChild("LocalDamage")
        if not ld or not ld:IsA("RemoteEvent") then return end
        local oldFS
        oldFS = hookfunction(ld.FireServer, wrap(function(self, ...)
            if self == ld and shouldBlockDamage(self, ...) then return nil end
            return oldFS(self, ...)
        end))
    end)
end

local function isSearchlightModel(m)
    if not m:IsA("Model") then return false end
    local n = tostring(m.Name):lower()
    if n:find("searchlight", 1, true) then
        return m:FindFirstChild("Eyes") ~= nil or m:FindFirstChild("HRP") ~= nil or m:FindFirstChild("RemoteEvent") ~= nil
    end
    return m:FindFirstChild("Eyes") ~= nil and m:FindFirstChild("RemoteEvent") ~= nil
end

local function rememberAndHide(inst)
    if inst:IsA("BasePart") then
        if hiddenOriginal[inst] == nil then hiddenOriginal[inst] = { kind = "part", value = inst.Transparency } end
        pcall(function() inst.Transparency = 1 end)
    elseif inst:IsA("Light") or inst:IsA("Beam") or inst:IsA("ParticleEmitter") or inst:IsA("Trail") then
        if hiddenOriginal[inst] == nil then hiddenOriginal[inst] = { kind = "toggle", value = inst.Enabled } end
        pcall(function() inst.Enabled = false end)
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        if hiddenOriginal[inst] == nil then hiddenOriginal[inst] = { kind = "part", value = inst.Transparency } end
        pcall(function() inst.Transparency = 1 end)
    end
end

local function hideTree(obj)
    if not obj or hiddenTrees[obj] or not obj:IsDescendantOf(workspace) then return end
    hiddenTrees[obj] = true
    for _, d in ipairs(obj:GetDescendants()) do rememberAndHide(d) end
    rememberAndHide(obj)
end

local function hideSearchlightAround(root)
    if not root or not root:IsDescendantOf(workspace) then return end
    hideTree(root)
    local p = root.Parent
    if p then
        for _, sib in ipairs(p:GetChildren()) do
            if isSearchlightModel(sib) then hideTree(sib) end
        end
    end
end

applyRemovalNow = function()
    if not STATE.removeLights then return end
    for root in pairs(slRoots) do hideSearchlightAround(root) end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and isSearchlightModel(d) then hideTree(d) end
        if d:IsA("RemoteEvent") and d.Name == "RemoteEvent" then
            local root = registerSearchlightRemote(d)
            if root then hideSearchlightAround(root) end
        end
    end
end

restoreHiddenNow = function()
    for obj in pairs(hiddenTrees) do hiddenTrees[obj] = nil end
    for inst, orig in pairs(hiddenOriginal) do
        if inst and inst.Parent then
            if orig.kind == "part" then
                pcall(function() inst.Transparency = orig.value end)
            else
                pcall(function() inst.Enabled = orig.value end)
            end
        end
        hiddenOriginal[inst] = nil
    end
end

--------------------------------------------------------------------------------
-- Anti-Abomination / Anti-Firewall / Anti-Turret: neutralize threats locally
--------------------------------------------------------------------------------

do
    local neutralizedAbom = setmetatable({}, { __mode = "k" })
    local neutralizedFirewall = setmetatable({}, { __mode = "k" })
    local neutralizedTurrets = setmetatable({}, { __mode = "k" }) -- model -> connection
    local turretEffectPatched = false
    local lastAntiFullScan = 0

    function Anti.isAbominationModel(inst)
        if not inst or not inst:IsA("Model") then return false end
        if norm(inst.Name) ~= "abomination" then return false end
        return inst:FindFirstChild("BitePart") ~= nil
            or inst:FindFirstChild("Head") ~= nil
            or inst:FindFirstChild("NotAnimated") ~= nil
            or inst.Parent == workspace
    end

    function Anti.neutralizeAbomination(model)
        if not model or not model.Parent then return end
        neutralizedAbom[model] = true
        -- Leave it visible and audible: hiding it does not stop server-side hits.
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                pcall(function() d.CanTouch = false end)
            end
        end
    end

    local function scanAbominationFull()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") and Anti.isAbominationModel(d) then
                Anti.neutralizeAbomination(d)
            end
        end
    end

    local cachedMC
    function Anti.scanAbomination()
        if not STATE.antiAbomination then return end
        for model in pairs(neutralizedAbom) do
            if model and model.Parent then Anti.neutralizeAbomination(model) end
        end
        if not cachedMC then
            local ok, mc = pcall(function()
                local pg = LocalPlayer:FindFirstChild("PlayerGui")
                local main = pg and pg:FindFirstChild("Main")
                local cl = main and main:FindFirstChild("Client")
                local mcc = cl and cl:FindFirstChild("MainClient")
                return mcc and require(mcc)
            end)
            if ok and type(mc) == "table" then cachedMC = mc end
        end
        if cachedMC and type(cachedMC.ChaseLocal) == "table" then
            local m = cachedMC.ChaseLocal.Monster
            if typeof(m) == "Instance" and Anti.isAbominationModel(m) then
                Anti.neutralizeAbomination(m)
            end
        end
    end

    function Anti.maybeFullScan()
        local now = os.clock()
        if now - lastAntiFullScan < 20 then return end
        lastAntiFullScan = now
        if STATE.antiAbomination then scanAbominationFull() end
        local firewall, turret = STATE.antiFirewall, STATE.antiTurret
        if firewall or turret then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Model") then
                    if firewall and Anti.isFirewallModel(d) then Anti.neutralizeFirewallModel(d) end
                    if turret and Anti.isTurretModel(d) then Anti.neutralizeTurretModel(d) end
                end
            end
        end
        if firewall then
            local fw = workspace:FindFirstChild("FireWallMusic")
            if fw and fw:IsA("Sound") then pcall(function() fw:Stop() end) pcall(function() fw.Volume = 0 end) end
        end
    end

    function Anti.isFirewallModel(inst)
        if not inst or not inst:IsA("Model") then return false end
        if inst:FindFirstChild("FirePart") and inst:FindFirstChild("DamagePart") and inst:FindFirstChild("ServerPart") then
            return true
        end
        local n = norm(inst.Name)
        return n == "firewall" and inst:FindFirstChild("RemoteEvent") ~= nil
    end

    function Anti.neutralizeFirewallModel(model)
        if not model or not model.Parent then return end
        neutralizedFirewall[model] = true
        local dmg = model:FindFirstChild("DamagePart")
        if dmg and dmg:IsA("BasePart") then
            pcall(function() dmg:SetAttribute("Active", false) end)
            pcall(function() dmg.CanTouch = false end)
            pcall(function() dmg.CanQuery = false end)
            if hiddenOriginal[dmg] == nil then hiddenOriginal[dmg] = { kind = "part", value = dmg.Transparency } end
            pcall(function() dmg.Transparency = 1 end)
        end
        local back = model:FindFirstChild("BackWall")
        if back and back:IsA("BasePart") then
            pcall(function() back.CanCollide = false end)
            pcall(function() back.CanTouch = false end)
        end
        local serverPart = model:FindFirstChild("ServerPart")
        if serverPart and serverPart:IsA("BasePart") then
            pcall(function() serverPart.Anchored = true end)
        end
        local fire = model:FindFirstChild("FirePart")
        if fire then
            for _, d in ipairs(fire:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Fire") then
                    if hiddenOriginal[d] == nil then hiddenOriginal[d] = { kind = "toggle", value = d.Enabled } end
                    pcall(function() d.Enabled = false end)
                elseif d:IsA("Sound") then
                    pcall(function() d.Playing = false end)
                    pcall(function() d.Volume = 0 end)
                end
            end
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Sound") then
                pcall(function() d.Playing = false end)
                pcall(function() d.Volume = 0 end)
            end
        end
    end

    function Anti.scanFirewall()
        if not STATE.antiFirewall then return end
        for model in pairs(neutralizedFirewall) do
            if model and model.Parent then Anti.neutralizeFirewallModel(model) end
        end
        local fw = workspace:FindFirstChild("FireWallMusic")
        if fw and fw:IsA("Sound") then pcall(function() fw:Stop() end) pcall(function() fw.Volume = 0 end) end
    end

    function Anti.isTurretModel(inst)
        if not inst or not inst:IsA("Model") then return false end
        local n = norm(inst.Name)
        if n:find("turret", 1, true) then return true end
        if inst:FindFirstChild("TurretSeat") or inst:FindFirstChild("Gun") then
            if inst:FindFirstChild("Barrel") or inst:FindFirstChild("Head") then return true end
        end
        return false
    end

    -- Disable damaging parts once per object, then only handle new ones (no rescans)
    local function quietTurretObject(d)
        if not STATE.antiTurret then return end
        if d:IsA("BasePart") then
            local ln = d.Name:lower()
            if ln:find("bullet") or ln:find("laser") or ln:find("beam") or ln:find("hit") or ln:find("damage") then
                pcall(function() d.CanTouch = false end)
                pcall(function() d.CanQuery = false end)
            end
        elseif d:IsA("Sound") then
            local ln = d.Name:lower()
            if ln:find("shot") or ln:find("fire") or ln:find("bullet") or ln:find("alarm") then
                pcall(function() d.Volume = 0 end)
            end
        end
    end

    function Anti.neutralizeTurretModel(model)
        if not model or not model.Parent then return end
        if not neutralizedTurrets[model] then
            neutralizedTurrets[model] = model.DescendantAdded:Connect(quietTurretObject)
        end
        for _, d in ipairs(model:GetDescendants()) do quietTurretObject(d) end
    end

    function Anti.patchTurretEffects()
        if turretEffectPatched then return end
        pcall(function()
            for _, obj in ipairs(getgc(true)) do
                if type(obj) == "table" and type(obj.Effects) == "table" and type(obj.camShake) == "table" then
                    local eff = obj.Effects
                    if type(eff.TurretBullet) == "function" then
                        local orig = eff.TurretBullet
                        eff.TurretBullet = function(...)
                            if STATE.antiTurret then return end
                            return orig(...)
                        end
                        turretEffectPatched = true
                        break
                    end
                end
            end
        end)
    end

    applyAntiAbominationNow = function()
        if STATE.antiAbomination then
            scanAbominationFull()
            Anti.scanAbomination()
        end
    end

    applyAntiFirewallNow = function()
        if STATE.antiFirewall then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Model") and Anti.isFirewallModel(d) then Anti.neutralizeFirewallModel(d) end
            end
            Anti.scanFirewall()
        end
    end

    applyAntiTurretNow = function()
        if not STATE.antiTurret then return end
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") and Anti.isTurretModel(d) then Anti.neutralizeTurretModel(d) end
        end
        Anti.patchTurretEffects()
    end
end

--------------------------------------------------------------------------------
-- Entity tracking, Highlight ESP & name/distance tags
--------------------------------------------------------------------------------

local entities = {}
local conns = {}
local running = true

-- God mode extras, infinite oxygen, QTE solver, tripwire ESP
do
    local RunService = game:GetService("RunService")
    local CollectionService = game:GetService("CollectionService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local STEP = "PressureExtraQTE"
    local godOn, oxygenOn, oxygenHooked = false, false, false
    local lastQte, lastGen, lastScan = 0, 0, 0
    local boxes = {}

    local function mainClient()
        local ok, mc = pcall(function()
            return require(LocalPlayer.PlayerGui.Main.Client.MainClient)
        end)
        return ok and type(mc) == "table" and mc or nil
    end

    local function shown(mc, name)
        local ui = mc.UI and mc.UI:FindFirstChild(name)
        return ui and ui.Visible and ui or nil
    end

    local function clearBoxes()
        for part, box in pairs(boxes) do
            box:Destroy()
            boxes[part] = nil
        end
    end

    local function godAndOxygen(mc)
        if STATE.blockAllDamage ~= godOn then
            godOn = STATE.blockAllDamage
            if godOn then
                CollectionService:AddTag(LocalPlayer, "GodMode")
            else
                CollectionService:RemoveTag(LocalPlayer, "GodMode")
                if mc and mc.LocalDamage then mc.LocalDamage.DamageImunity = false end
            end
        end
        if not mc then return end
        if godOn and mc.LocalDamage then mc.LocalDamage.DamageImunity = true end

        local tank = mc.OxygenTank
        if not tank then return end
        if STATE.infiniteOxygen then
            if not oxygenHooked then
                local events = ReplicatedStorage:FindFirstChild("Events")
                local check = events and events:FindFirstChild("CheckOxygenLevel")
                if check then
                    oxygenHooked = true
                    check.OnClientInvoke = function()
                        if STATE.infiniteOxygen and running then return 100 end
                        local m = mainClient()
                        return m and m.OxygenTank.GetRemainingTime()
                    end
                end
            end
            tank.TankValue.Value = 100
            tank.RunOutTimer = 999999
            if not oxygenOn then
                oxygenOn = true
                pcall(tank.OutsideOfGas)
            end
        elseif oxygenOn then
            oxygenOn = false
            tank.RunOutTimer = 65
        end
    end

    -- Locker (Pandemonium/Harbinger) and Hanger QTEs must be held every frame
    local function holdQte()
        if not STATE.autoQte then return end
        local mc = mainClient()
        if not mc then return end
        local pande = shown(mc, "PandemoniumMiniGame")
        local frame = pande and pande:FindFirstChild("Background") and pande.Background:FindFirstChild("Frame")
        if frame then
            local circle, middle, bar = frame:FindFirstChild("circle"), frame:FindFirstChild("middle"), frame:FindFirstChild("Bar")
            if circle and middle then circle.Position = middle.Position end
            if bar then bar.Size = UDim2.new(0.4, 0, 0.062, 0) end
        end
        local aim = shown(mc, "HangerMinigame") and mc.Animations and mc.Animations.HangerGunAim
        if aim and aim.IsPlaying and aim.Speed == 0 then aim.TimePosition = -0.02 end
    end

    local function tagged(kind)
        local list = {}
        for _, inst in ipairs(CollectionService:GetTagged("Interact")) do
            if inst:GetAttribute("InteractionType") == kind then list[#list + 1] = inst end
        end
        return list
    end

    local function solveQtes(mc)
        local now = os.clock()
        local events = ReplicatedStorage:FindFirstChild("Events")

        -- Generator / wires
        local fix = mc.InMinigame and mc.FixMiniGame and mc.FixMiniGame.SavedModel
        if fix and now - lastGen > 0.42 then
            local pointer, zone = fix:FindFirstChild("Pointer"), fix:FindFirstChild("SuccessIndicator")
            local remote = fix:FindFirstChild("RemoteEvent")
            if pointer and pointer.PrimaryPart and zone and zone.PrimaryPart and remote
                and pointer.PrimaryPart.CFrame.UpVector:Dot(zone.PrimaryPart.CFrame.UpVector) > 0.94 then
                lastGen = now
                remote:FireServer(true)
                if fix:GetAttribute("InteractionType") == "RepairSystem" then
                    pcall(function() fix.SoundEvent:FireServer(fix.Model.ParticlesPart.GeneratorFix) end)
                end
                pcall(function() zone:PivotTo(zone:GetPivot() * CFrame.Angles(0, 0, math.rad(math.random(45, 315)))) end)
            end
        end

        -- Big Topper rings
        if mc.BigTopperLocal and mc.BigTopperLocal.Playing then
            for _, ring in ipairs(workspace:GetChildren()) do
                local target = ring.Name == "Ring" and ring:FindFirstChild("Target")
                if target and target:IsA("Model") and target.PrimaryPart then
                    target:PivotTo(CFrame.lookAlong(target.PrimaryPart.Position, workspace.CurrentCamera.CFrame.LookVector))
                end
            end
        end

        if (LocalPlayer:GetAttribute("ParasiteSwarm") or 0) > 0 and events and events:FindFirstChild("ParasiteShakeOff") then
            events.ParasiteShakeOff:FireServer()
            if mc.LocalParasites then pcall(mc.LocalParasites.ShakeOffScreen) end
        end

        if now - lastQte < 0.35 then return end
        lastQte = now

        local radio = mc.RadioMiniGame and mc.RadioMiniGame.InRadio and mc.RadioMiniGame.SavedModel
        if radio then
            local target = radio:GetAttribute("Chan_P")
            if typeof(target) == "Instance" and radio:FindFirstChild("Notch") and radio:FindFirstChild("RemoteEvent") then
                radio.Notch.CFrame = target.CFrame
                radio.RemoteEvent:FireServer(target.CFrame)
            end
        end

        if LocalPlayer.PlayerGui:FindFirstChild("NotebookUI") then
            for _, book in ipairs(tagged("Notebook")) do
                local answer, remote = book:GetAttribute("CorrectChoice"), book:FindFirstChild("ValidateMathProblem")
                if answer and remote then remote:FireServer(answer) end
            end
        end

        local fish = shown(mc, "BottomFeederMinigame")
        if fish then
            for _, snake in ipairs(tagged("FishSnake")) do
                snake:SetAttribute("Scared", false)
                snake:SetAttribute("Scared", true)
            end
            local bg = fish:FindFirstChild("Background")
            if bg and firesignal then
                for _, n in ipairs({ "LeftButton", "RightButton" }) do
                    if bg:FindFirstChild(n) then pcall(firesignal, bg[n].Activated) end
                end
            end
        end

        local void = shown(mc, "VoidLockerMinigame")
        if void then
            for _, locker in ipairs(tagged("MonsterLocker")) do
                local enter = locker:FindFirstChild("Folder") and locker.Folder:FindFirstChild("Enter")
                if enter then
                    task.spawn(function()
                        local ok, res = pcall(function() return enter:InvokeServer("self") end)
                        if ok and res == "selfrescue" then
                            void.Visible = false
                            if mc.CameraModule then mc.CameraModule.LockToggle(true) end
                        end
                    end)
                end
            end
        end

        if mc.UI and mc.UI:FindFirstChild("Popups") and #mc.UI.Popups:GetChildren() > 0 then
            pcall(function() mc.SpecialLocalEffects.Effects.CleanPainterPopup() end)
        end
    end

    -- Box adornments still show when the wire itself is invisible
    local function tripwireEsp()
        if not STATE.tripwireEsp then return clearBoxes() end
        if os.clock() - lastScan < 0.5 then return end
        lastScan = os.clock()
        for part, box in pairs(boxes) do
            if not part:IsDescendantOf(workspace) then
                box:Destroy()
                boxes[part] = nil
            end
        end
        for _, wire in ipairs(tagged("Tripwire")) do
            local parts = wire:GetDescendants()
            table.insert(parts, wire)
            for _, part in ipairs(parts) do
                if part:IsA("BasePart") and not boxes[part] then
                    local box = Instance.new("BoxHandleAdornment")
                    box.Adornee = part
                    box.Size = part.Size + Vector3.new(0.1, 0.1, 0.1)
                    box.Color3 = Color3.fromRGB(255, 60, 60)
                    box.Transparency = 0.3
                    box.AlwaysOnTop = true
                    box.ZIndex = 5
                    box.Parent = part
                    boxes[part] = box
                end
            end
        end
    end

    pcall(function() RunService:UnbindFromRenderStep(STEP) end)
    RunService:BindToRenderStep(STEP, 204, function() pcall(holdQte) end)

    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not running then
            conn:Disconnect()
            RunService:UnbindFromRenderStep(STEP)
            clearBoxes()
            if godOn then CollectionService:RemoveTag(LocalPlayer, "GodMode") end
            return
        end
        local mc = mainClient()
        local ok, err = pcall(function()
            godAndOxygen(mc)
            if mc and STATE.autoQte then solveQtes(mc) end
            tripwireEsp()
        end)
        if not ok then warn("[扩展功能] " .. tostring(err)) end
    end)
end

-- Movement boosts: apply while on, restore defaults once when turned off
do
    local walkOn, swimOn = false, false

    local function apply()
        local ok, mc = pcall(function()
            return require(LocalPlayer.PlayerGui.Main.Client.MainClient)
        end)
        if not ok or type(mc) ~= "table" then return end

        local walk = running and STATE.walkBoost
        if mc.CameraModule and (walk or walkOn) then
            local target = walk and STATE.walkSpeed or 16
            walkOn = walk
            if mc.CameraModule.WalkSpeed ~= target then
                mc.CameraModule.WalkSpeed = target
                if mc.StatusEffects then
                    pcall(function() mc.StatusEffects:RefreshSpeed(LocalPlayer) end)
                end
            end
        end

        local swim = running and STATE.swimBoost
        if mc.Swimming and (swim or swimOn) then
            local target = swim and STATE.swimSpeed or (mc.IsGhost and 24 or 18)
            swimOn = swim
            mc.Swimming.SwimmingSpeed = target
            if not mc.Swimming.GliderActive then
                mc.Swimming.CurrentSwimSpeed = target
            end
        end
    end

    local conn
    conn = game:GetService("RunService").Heartbeat:Connect(function()
        pcall(apply)
        if not running then conn:Disconnect() end
    end)
end

-- Extra anti features: one polling loop, stops when the script unloads
task.spawn(function()
    local pandemonium = {
        Pandemonium = true, Anglemonium = true, Frogermonium = true, Blitzemonium = true,
        Pandesmoker = true, Pinkimonium = true, RidgePandemonium = true,
    }
    local mineParts = setmetatable({}, { __mode = "k" }) -- original CanTouch values

    local function destroy(inst)
        if inst then pcall(function() inst:Destroy() end) end
    end

    local function disableTouch(inst)
        if inst:IsA("BasePart") then
            if mineParts[inst] == nil then mineParts[inst] = inst.CanTouch end
            inst.CanTouch = false
        end
    end

    -- Rooms are scanned once, then watched, instead of rescanned every tick
    local watchedRooms, roomsConn = nil, nil
    local minesWere, candlesWere = false, false

    local function handleRoomObject(d)
        if STATE.antiMines then
            if d.Name == "LandmineSpawn" or d:FindFirstAncestor("LandmineSpawn") then
                disableTouch(d)
            elseif d.Name == "Tripwire" then
                task.defer(destroy, d)
            end
        end
        if STATE.antiCandles and d.Name == "StatueRoot" then
            task.defer(destroy, d)
        end
    end

    local function watchRooms(rooms)
        local mines, candles = STATE.antiMines, STATE.antiCandles
        local wanted = (mines or candles) and rooms or nil
        local rescan = wanted ~= watchedRooms or (mines and not minesWere) or (candles and not candlesWere)
        if wanted ~= watchedRooms then
            if roomsConn then roomsConn:Disconnect() roomsConn = nil end
            watchedRooms = wanted
            if wanted then roomsConn = wanted.DescendantAdded:Connect(handleRoomObject) end
        end
        minesWere, candlesWere = mines, candles
        if rescan and wanted then
            for _, d in ipairs(wanted:GetDescendants()) do handleRoomObject(d) end
        end
    end

    local function step()
        local gameplay = workspace:FindFirstChild("GameplayFolder")
        local rooms = gameplay and gameplay:FindFirstChild("Rooms")

        if STATE.antiPandemonium then
            for _, child in ipairs(workspace:GetChildren()) do
                if pandemonium[child.Name] then destroy(child) end
            end
        end

        if STATE.antiAbomination then
            local abom = workspace:FindFirstChild("Abomination")
            if abom then
                destroy(abom)
            end
            local chaseEnd = rooms and rooms:FindFirstChild("ChaseEnd", true)
            if chaseEnd then
                destroy(chaseEnd:FindFirstChild("DamageParts", true))
                -- No auto-teleport to the exit door: it could drop you into the void
            end
        end

        if STATE.antiCandles then
            local monsters = workspace:FindFirstChild("Monsters") or workspace
            destroy(monsters:FindFirstChild("StatueRoot"))
            destroy(workspace:FindFirstChild("BiggerStatue"))
        end

        watchRooms(rooms)

        if STATE.antiMines then
            -- re-assert in case the game turns touch back on
            for part in pairs(mineParts) do
                if part.CanTouch then part.CanTouch = false end
            end
        else
            for part, original in pairs(mineParts) do
                pcall(function() part.CanTouch = original end)
                mineParts[part] = nil
            end
        end
    end

    while running do
        local ok, err = pcall(step)
        if not ok then warn("[防护功能] " .. tostring(err)) end
        task.wait(0.3)
    end
    if roomsConn then roomsConn:Disconnect() end
end)

local function hasMonsterTag(inst)
    return CollectionService:HasTag(inst, "NodeMonster")
        or CollectionService:HasTag(inst, "ClientNodeMonster")
        or CollectionService:HasTag(inst, "Monster")
        or CollectionService:HasTag(inst, "Squiddle")
end

local function getMonstersFolder()
    local gf = workspace:FindFirstChild("GameplayFolder")
    return gf and gf:FindFirstChild("Monsters")
end

local function inMonstersFolder(inst)
    local mf = getMonstersFolder()
    return mf ~= nil and inst ~= mf and inst:IsDescendantOf(mf)
end

local function isExcluded(inst)
    local key = norm(inst.Name)
    if EXCLUDED_KEYS[key] then return true end
    local char = LocalPlayer.Character
    if char and inst:IsDescendantOf(char) then return true end
    local gf = workspace:FindFirstChild("GameplayFolder")
    local chars = gf and gf:FindFirstChild("Characters")
    if chars and inst:IsDescendantOf(chars) then return true end
    return false
end

local function resolveRoot(inst)
    if not inst or not inst:IsDescendantOf(workspace) then return nil end
    if inst:IsA("BasePart") then
        local p = inst.Parent
        if p and p:IsA("Model") then
            if hasMonsterTag(p) or inMonstersFolder(p) or ENTITY_NAMES[norm(p.Name)] then
                return p
            end
        end
    end
    return inst
end

local function resolveInfo(root)
    local nodeTag = CollectionService:HasTag(root, "NodeMonster")
    local clientTag = CollectionService:HasTag(root, "ClientNodeMonster")
    local monsterTag = CollectionService:HasTag(root, "Monster")
    local key = norm(root.Name)
    local mapped = ENTITY_NAMES[key]
    if not mapped and CollectionService:HasTag(root, "Squiddle") then mapped = "Squiddles" end
    local inMon = inMonstersFolder(root)
    if not (mapped or nodeTag or clientTag or monsterTag or inMon) then return nil end
    if EXCLUDED_KEYS[key] then return nil end
    local isNode = nodeTag or (mapped ~= nil and PRIMARY_KEYS[key] == true)
    local name = mapped
    if not name then
        name = cleanName(root.Name)
        local ok, attrs = pcall(function() return root:GetAttributes() end)
        if ok and attrs then
            for _, k in ipairs({ "DisplayName", "EntityName", "MonsterType", "Entity", "Type" }) do
                local v = attrs[k]
                if type(v) == "string" and v ~= "" then name = v; break end
            end
        end
    end
    return name, isNode, colorFor(name, isNode)
end

local function getRootPart(root)
    if root:IsA("BasePart") then return root end
    if root:IsA("Model") then
        if root.PrimaryPart then return root.PrimaryPart end
        return root:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function tagOffset(root, part)
    if root == part then
        return math.clamp(part.Size.Y * 0.5 + 2, 2, 14)
    end
    local ok, ext = pcall(function() return root:GetExtentsSize() end)
    if ok and ext then return math.clamp(ext.Y * 0.5 + 2, 2, 16) end
    return 5
end

local function destroyVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        pcall(function() old:Destroy() end)
    end
    rec.appliedColor = nil
    rec.hlColor = nil
    rec.hlTrans = nil
    rec.brightColor = nil
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

local function refreshVisual(rec)
    if not STATE.esp then
        if rec.hl or rec.bb then destroyVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not root:IsDescendantOf(workspace) then
        destroyVisual(rec)
        return
    end
    rec.hlColor = customColorOf("esp", rec.color)
    local bright = accentOf(rec)
    local trans = customFillTransparency("esp")
    if not rec.hl or not rec.hl.Parent then
        local ok, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "PressureESP_Highlight"
            h.FillColor = rec.hlColor
            h.FillTransparency = trans
            h.OutlineColor = bright
            pcall(function() h.OutlineSize = 2 end)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = root
            h.Parent = root
            return h
        end)
        rec.hl = ok and hl or nil
        rec.hlTrans = ok and trans or nil
    end
    if rec.hl then bright = applyHighlightStyle(rec, rec.hl, "esp", rec.color) end
    local part = rec.part
    if not part or not part.Parent then
        part = getRootPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    if not part then return end
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        local offsetY = rec.offsetY
        if not offsetY then
            offsetY = tagOffset(root, part)
            rec.offsetY = offsetY
        end
        local ok2, bb, nameLbl, distLbl = pcall(function()
            local b = Instance.new("BillboardGui")
            b.Name = "PressureESP_Tag"
            b.Adornee = part
            b.AlwaysOnTop = true
            b.MaxDistance = 700
            b.LightInfluence = 0
            b.Size = UDim2.new(0, 190, 0, 34)
            b.StudsOffset = Vector3.new(0, offsetY, 0)
            b.ClipsDescendants = false
            local n = Instance.new("TextLabel")
            n.Name = "Name"
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1, 0, 0, 19)
            n.Font = Enum.Font.GothamBold
            n.TextSize = 15
            n.TextColor3 = bright
            n.TextStrokeColor3 = Color3.new(0, 0, 0)
            n.TextStrokeTransparency = 0.1
            n.Text = rec.name
            n.Parent = b
            local d = Instance.new("TextLabel")
            d.Name = "Distance"
            d.BackgroundTransparency = 1
            d.Position = UDim2.new(0, 0, 0, 19)
            d.Size = UDim2.new(1, 0, 0, 13)
            d.Font = Enum.Font.Gotham
            d.TextSize = 11
            d.TextColor3 = Color3.fromRGB(235, 235, 240)
            d.TextStrokeColor3 = Color3.new(0, 0, 0)
            d.TextStrokeTransparency = 0.25
            d.Text = ""
            d.Parent = b
            b.Parent = part
            return b, n, d
        end)
        if ok2 then
            rec.bb = bb
            rec.nameLbl = nameLbl
            rec.distLbl = distLbl
            rec.tagPart = part
            rec.lastDist = nil
        end
    end
    if rec.bb and rec.nameLbl then
        if rec.nameLbl.Text ~= rec.name then rec.nameLbl.Text = rec.name end
        if rec.nameLbl.TextColor3 ~= bright then rec.nameLbl.TextColor3 = bright end
        local rp = playerPos()
        if rp then
            local studs = math.floor((part.Position - rp).Magnitude + 0.5)
            if rec.lastDist ~= studs then
                rec.lastDist = studs
                rec.distLbl.Text = studs .. " 格"
            end
        elseif rec.lastDist ~= false then
            rec.lastDist = false
            rec.distLbl.Text = ""
        end
    end
    applyLabelState(rec, "esp", bright)
end

local function tryTrack(inst, source, fromIndicator)
    local root = resolveRoot(inst)
    if not root or not root:IsDescendantOf(workspace) or isExcluded(root) then return nil end
    local rec = entities[root]
    if rec then
        local key = norm(rec.name)
        if (fromIndicator or CollectionService:HasTag(root, "NodeMonster")) and not rec.isNode and not MAIN_MONSTER_KEYS[key] then
            rec.isNode = true
            rec.color = colorFor(rec.name, true)
            notifyNode(rec)
        end
        return rec
    end
    local key = norm(root.Name)
    if EXCLUDED_KEYS[key] then return nil end
    local name, isNode, color = resolveInfo(root)
    if not name then
        if not fromIndicator then return nil end
        name = cleanName(root.Name)
        isNode = true
        color = colorFor(name, true)
    elseif fromIndicator and not isNode and not MAIN_MONSTER_KEYS[norm(name)] then
        isNode = true
        color = colorFor(name, true)
    end
    rec = { root = root, name = name, isNode = isNode, color = color, born = os.clock() }
    entities[root] = rec
    if rec.isNode then notifyNode(rec) end
    refreshVisual(rec)
    return rec
end

--------------------------------------------------------------------------------
-- Trickster Room highlighter (Workspace.GameplayFolder.Rooms.<room>.TricksterRoom)
--------------------------------------------------------------------------------

local TRICKSTER_COLOR = Color3.fromRGB(255, 205, 64)
local tricksterRooms = {}

local function getRoomsFolder()
    local gf = workspace:FindFirstChild("GameplayFolder")
    return gf and gf:FindFirstChild("Rooms")
end

local function isTricksterRoom(inst)
    return inst ~= nil and inst:IsA("Model") and norm(inst.Name) == "tricksterroom"
end

local function roomAnchorPart(root)
    if root.PrimaryPart then return root.PrimaryPart end
    local best, bestVol = nil, -1
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") then
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol then best, bestVol = d, v end
        end
    end
    return best
end

local function destroyTricksterVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        rec.hlColor = nil
        rec.hlTrans = nil
        rec.brightColor = nil
        pcall(function() old:Destroy() end)
    end
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

local TRICKSTER_BRIGHT = brighten(TRICKSTER_COLOR)

local function refreshTricksterVisual(rec)
    if not STATE.tricksterRoom then
        if rec.hl or rec.bb then destroyTricksterVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not root:IsDescendantOf(workspace) then
        destroyTricksterVisual(rec)
        return
    end
    rec.hlColor = customColorOf("tricksterRoom", TRICKSTER_COLOR)
    local bright = accentOf(rec)
    local trans = customFillTransparency("tricksterRoom")
    if not rec.hl or not rec.hl.Parent then
        local ok, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "PressureESP_TricksterHighlight"
            h.FillColor = rec.hlColor
            h.FillTransparency = trans
            h.OutlineColor = bright
            pcall(function() h.OutlineSize = 3 end)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = root
            h.Parent = root
            return h
        end)
        rec.hl = ok and hl or nil
        rec.hlTrans = ok and trans or nil
    end
    if rec.hl then bright = applyHighlightStyle(rec, rec.hl, "tricksterRoom", TRICKSTER_COLOR) end
    -- The room anchor (largest part) is cached; only recomputed if it vanishes
    local part = rec.part
    if not part or not part.Parent then
        part = roomAnchorPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    if not part then return end
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        local offsetY = rec.offsetY
        if not offsetY then
            offsetY = 6
            local ok2, cf, size = pcall(function() return root:GetBoundingBox() end)
            if ok2 and cf and size then
                offsetY = math.clamp((cf.Position.Y + size.Y * 0.5) - part.Position.Y + 3, 3, 400)
            end
            rec.offsetY = offsetY
        end
        local ok3, bb, nameLbl, distLbl = pcall(function()
            local b = Instance.new("BillboardGui")
            b.Name = "PressureESP_TricksterTag"
            b.Adornee = part
            b.AlwaysOnTop = true
            b.MaxDistance = 2000
            b.LightInfluence = 0
            b.Size = UDim2.new(0, 260, 0, 46)
            b.StudsOffset = Vector3.new(0, offsetY, 0)
            b.ClipsDescendants = false
            local n = Instance.new("TextLabel")
            n.Name = "Name"
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1, 0, 0, 26)
            n.Font = Enum.Font.GothamBold
            n.TextSize = 22
            n.TextColor3 = bright
            n.TextStrokeColor3 = Color3.new(0, 0, 0)
            n.TextStrokeTransparency = 0.1
            n.Text = "欺诈房间"
            n.Parent = b
            local d = Instance.new("TextLabel")
            d.Name = "Distance"
            d.BackgroundTransparency = 1
            d.Position = UDim2.new(0, 0, 0, 27)
            d.Size = UDim2.new(1, 0, 0, 16)
            d.Font = Enum.Font.Gotham
            d.TextSize = 13
            d.TextColor3 = Color3.fromRGB(240, 240, 245)
            d.TextStrokeColor3 = Color3.new(0, 0, 0)
            d.TextStrokeTransparency = 0.25
            d.Text = ""
            d.Parent = b
            b.Parent = part
            return b, n, d
        end)
        if ok3 then
            rec.bb = bb
            rec.nameLbl = nameLbl
            rec.distLbl = distLbl
            rec.tagPart = part
            rec.lastDist = nil
        end
    end
    if rec.distLbl then
        local rp = playerPos()
        if rp then
            local studs = math.floor((part.Position - rp).Magnitude + 0.5)
            if rec.lastDist ~= studs then
                rec.lastDist = studs
                rec.distLbl.Text = "已高亮  ·  " .. studs .. " 格"
            end
        elseif rec.lastDist ~= false then
            rec.lastDist = false
            rec.distLbl.Text = ""
        end
    end
    applyLabelState(rec, "tricksterRoom", bright)
end

local function trackTricksterRoom(inst)
    if not isTricksterRoom(inst) then return nil end
    local rec = tricksterRooms[inst]
    if rec then return rec end
    rec = { root = inst, hl = nil, bb = nil, announced = false, born = os.clock() }
    tricksterRooms[inst] = rec
    if STATE.notifier and not rec.announced then
        rec.announced = true
        showNotification("欺诈房间", TRICKSTER_COLOR, "发现假房间")
    end
    refreshTricksterVisual(rec)
    return rec
end

local function scanTricksterRooms()
    local rooms = getRoomsFolder()
    if not rooms then return end
    for _, d in ipairs(rooms:GetDescendants()) do
        if isTricksterRoom(d) then trackTricksterRoom(d) end
    end
end

local function cleanupTricksterRooms()
    for root, rec in pairs(tricksterRooms) do
        if not root:IsDescendantOf(workspace) then
            destroyTricksterVisual(rec)
            tricksterRooms[root] = nil
        else
            refreshTricksterVisual(rec)
        end
    end
end

local function liveTricksterCount()
    local n = 0
    for root in pairs(tricksterRooms) do
        if root:IsDescendantOf(workspace) then n = n + 1 end
    end
    return n
end

--------------------------------------------------------------------------------
-- Locker ESP: real hiding lockers (cyan) and fake MonsterLockers (purple)
--------------------------------------------------------------------------------

local LOCKER_COLOR = Color3.fromRGB(86, 206, 255)
local MONSTER_LOCKER_COLOR = Color3.fromRGB(168, 84, 255)
local lockers = {}

local LOCKER_BRIGHT = brighten(LOCKER_COLOR)
local MONSTER_LOCKER_BRIGHT = brighten(MONSTER_LOCKER_COLOR)

local function lockerKindOf(inst)
    if not inst or not inst:IsA("Model") then return nil end
    local attr = inst:GetAttribute("InteractionType")
    local key
    -- Cheap name/child pre-filter: every non-locker model in the map bails out
    -- here without any pcall or ancestor walks
    if attr ~= "LockerBase" and attr ~= "MonsterLocker" then
        key = norm(inst.Name)
        local isLockerName = key == "monsterlocker" or key == "locker" or key == "lockers"
        if not isLockerName then
            if not (inst:FindFirstChild("Void") and inst:FindFirstChild("highlight")) then return nil end
        end
    end
    local ok, inWs = pcall(function() return inst:IsDescendantOf(workspace) end)
    if not ok or not inWs then return nil end
    local ch = LocalPlayer.Character
    if ch and inst:IsDescendantOf(ch) then return nil end
    if attr == "MonsterLocker" then return "monster" end
    if attr == "LockerBase" then return "locker" end
    if inst:FindFirstChild("Void") and inst:FindFirstChild("highlight") then return "monster" end
    if (key == "locker" or key == "lockers") and inst:FindFirstChild("LockerCollision") then return "locker" end
    return nil
end

local function lockerDisplayName(kind)
    return kind == "monster" and "怪物储物柜" or "储物柜"
end

local function lockerAnchorPart(root)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == "Locker" then return d end
    end
    if root.PrimaryPart then return root.PrimaryPart end
    local best, bestVol = nil, -1
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") then
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol then best, bestVol = d, v end
        end
    end
    return best
end

local function destroyLockerVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        pcall(function() old:Destroy() end)
    end
    rec.hlKind = nil
    rec.hlTrans = nil
    rec.brightColor = nil
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

-- Highlight / tag builders. They only run when a visual is first created,
-- after an on/off toggle, or when the locker's kind changes - steady-state
-- refreshes just compare a couple of numbers.
local function createLockerHighlight(rec)
    local isMonster = rec.kind == "monster"
    local key = isMonster and "monsterLockerEsp" or "lockerEsp"
    local fallback = isMonster and MONSTER_LOCKER_COLOR or LOCKER_COLOR
    local color = customColorOf(key, fallback)
    local bright = brighten(color)
    local trans = customFillTransparency(key)
    rec.color = fallback
    rec.hlColor = color
    local ok, hl = pcall(function()
        local h = Instance.new("Highlight")
        h.Name = "PressureESP_LockerHighlight"
        h.FillColor = color
        h.FillTransparency = trans
        h.OutlineColor = bright
        pcall(function() h.OutlineSize = isMonster and 3 or 2 end)
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = rec.root
        h.Parent = rec.root
        return h
    end)
    rec.hl = ok and hl or nil
    rec.hlTrans = ok and trans or nil
    rec.hlKind = rec.kind
end

local function createLockerTag(rec, part)
    local isMonster = rec.kind == "monster"
    local bright = accentOf(rec)
    local offsetY = rec.offsetY
    if not offsetY then
        offsetY = math.clamp(part.Size.Y * 0.5 + 2, 3, 14)
        local okb, cf, size = pcall(function() return rec.root:GetBoundingBox() end)
        if okb and cf and size then
            offsetY = math.clamp((cf.Position.Y + size.Y * 0.5) - part.Position.Y + 2.5, 3, 60)
        end
        rec.offsetY = offsetY
    end
    local ok2, bb, nameLbl, distLbl = pcall(function()
        local b = Instance.new("BillboardGui")
        b.Name = "PressureESP_LockerTag"
        b.Adornee = part
        b.AlwaysOnTop = true
        b.MaxDistance = 900
        b.LightInfluence = 0
        b.Size = UDim2.new(0, 220, 0, 38)
        b.StudsOffset = Vector3.new(0, offsetY, 0)
        b.ClipsDescendants = false
        local n = Instance.new("TextLabel")
        n.Name = "Name"
        n.BackgroundTransparency = 1
        n.Size = UDim2.new(1, 0, 0, 23)
        n.Font = Enum.Font.GothamBold
        n.TextSize = isMonster and 19 or 16
        n.TextColor3 = bright
        n.TextStrokeColor3 = Color3.new(0, 0, 0)
        n.TextStrokeTransparency = 0.1
        n.Text = rec.name
        n.Parent = b
        local d = Instance.new("TextLabel")
        d.Name = "Distance"
        d.BackgroundTransparency = 1
        d.Position = UDim2.new(0, 0, 0, 23)
        d.Size = UDim2.new(1, 0, 0, 14)
        d.Font = Enum.Font.GothamMedium
        d.TextSize = 12
        d.TextColor3 = isMonster and Color3.fromRGB(232, 210, 255) or Color3.fromRGB(220, 240, 255)
        d.TextStrokeColor3 = Color3.new(0, 0, 0)
        d.TextStrokeTransparency = 0.25
        d.Text = ""
        d.Parent = b
        b.Parent = part
        return b, n, d
    end)
    if ok2 then
        rec.bb = bb
        rec.nameLbl = nameLbl
        rec.distLbl = distLbl
        rec.tagPart = part
        rec.lastDist = nil
    end
end

local function refreshLockerVisual(rec)
    local key = (rec.kind == "monster") and "monsterLockerEsp" or "lockerEsp"
    if not STATE[key] then
        if rec.hl or rec.bb then destroyLockerVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not root:IsDescendantOf(workspace) then
        destroyLockerVisual(rec)
        return
    end
    if rec.hlKind ~= rec.kind or not rec.hl or not rec.hl.Parent then
        if rec.hl then
            local old = rec.hl
            rec.hl = nil
            pcall(function() old:Destroy() end)
        end
        createLockerHighlight(rec)
    end
    local bright = rec.hl
        and applyHighlightStyle(rec, rec.hl, key,
            rec.kind == "monster" and MONSTER_LOCKER_COLOR or LOCKER_COLOR)
        or accentOf(rec)
    local part = rec.part
    if not part or not part.Parent then
        part = lockerAnchorPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    if not part then return end
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        createLockerTag(rec, part)
    end
    if not rec.distLbl then return end
    local rp = playerPos()
    if rp then
        local studs = math.floor((part.Position - rp).Magnitude + 0.5)
        if rec.lastDist ~= studs then
            rec.lastDist = studs
            rec.distLbl.Text = ((rec.kind == "monster") and "假储物柜  ·  " or "可躲藏  ·  ") .. studs .. " 格"
        end
    elseif rec.lastDist ~= false then
        rec.lastDist = false
        rec.distLbl.Text = ""
    end
    applyLabelState(rec, key, bright)
end

local function announceMonsterLocker(rec)
    if rec.announced then return end
    rec.announced = true
    showNotification("怪物储物柜", MONSTER_LOCKER_COLOR, "假储物柜")
end

local function trackLocker(inst, kind)
    kind = kind or lockerKindOf(inst)
    if not kind then return nil end
    local rec = lockers[inst]
    if rec then
        rec.attr = inst:GetAttribute("InteractionType")
        if rec.kind ~= kind then
            rec.kind = kind
            rec.name = lockerDisplayName(kind)
            destroyLockerVisual(rec)
            if kind == "monster" then announceMonsterLocker(rec) end
            refreshLockerVisual(rec)
        end
        return rec
    end
    rec = {
        root = inst,
        kind = kind,
        attr = inst:GetAttribute("InteractionType"),
        name = lockerDisplayName(kind),
        color = kind == "monster" and MONSTER_LOCKER_COLOR or LOCKER_COLOR,
        hl = nil,
        bb = nil,
        announced = false,
        born = os.clock(),
    }
    lockers[inst] = rec
    if kind == "monster" then announceMonsterLocker(rec) end
    refreshLockerVisual(rec)
    return rec
end

local function tryTrackLocker(inst)
    local kind = lockerKindOf(inst)
    if kind then return trackLocker(inst, kind) end
    return nil
end

local function scanLockers()
    local rooms = getRoomsFolder()
    local rootScan = rooms or workspace
    for _, d in ipairs(rootScan:GetDescendants()) do
        if d:IsA("Model") then
            local kind = lockerKindOf(d)
            if kind then trackLocker(d, kind) end
        end
    end
    if rooms then
        for _, d in ipairs(workspace:GetChildren()) do
            if d:IsA("Model") then
                local kind = lockerKindOf(d)
                if kind then trackLocker(d, kind) end
            end
        end
    end
end

local function cleanupLockers()
    for root, rec in pairs(lockers) do
        if not root:IsDescendantOf(workspace) then
            destroyLockerVisual(rec)
            lockers[root] = nil
        else
            -- Only re-classify when the InteractionType attribute actually
            -- changed (e.g. a locker turning into a MonsterLocker); avoids
            -- running lockerKindOf on every tracked locker every tick
            local attr = root:GetAttribute("InteractionType")
            if attr ~= rec.attr then
                rec.attr = attr
                local kind = lockerKindOf(root)
                if kind and kind ~= rec.kind then
                    rec.kind = kind
                    rec.name = lockerDisplayName(kind)
                    destroyLockerVisual(rec)
                    if kind == "monster" then announceMonsterLocker(rec) end
                end
            end
            refreshLockerVisual(rec)
        end
    end
end

local function liveLockerCounts()
    local real, fake = 0, 0
    for root, rec in pairs(lockers) do
        if root:IsDescendantOf(workspace) then
            if rec.kind == "monster" then fake = fake + 1 else real = real + 1 end
        end
    end
    return real, fake
end

--------------------------------------------------------------------------------
-- Generator ESP: highlight unfixed generators (ignore fixed/repaired ones)
--------------------------------------------------------------------------------

local GENERATOR_COLOR = Color3.fromRGB(120, 255, 170)
local GENERATOR_BRIGHT = brighten(GENERATOR_COLOR)
local generators = {}

local function isGeneratorFixed(inst)
    local fixed = inst:FindFirstChild("Fixed")
    if fixed and (fixed:IsA("NumberValue") or fixed:IsA("IntValue") or fixed:IsA("BoolValue")) then
        local v = fixed.Value
        if type(v) == "boolean" then return v end
        if type(v) == "number" then return v >= 100 end
    end
    local attr = inst:GetAttribute("Fixed") or inst:GetAttribute("IsFixed")
    if type(attr) == "boolean" then return attr end
    if type(attr) == "number" then return attr >= 100 end
    -- Defensive: fixed/repaired marker in the name (including "GeneratorFixred")
    local n = norm(inst.Name)
    if n:find("generatorfix", 1, true) or n:find("fixedgenerator", 1, true) then return true end
    return false
end

local function isGeneratorModel(inst)
    if not inst or not inst:IsA("Model") then return false end
    if not inst:IsDescendantOf(workspace) then return false end
    if isGeneratorFixed(inst) then return false end
    local n = norm(inst.Name)
    local taggedFinale, taggedTram = false, false
    pcall(function()
        taggedFinale = inst:HasTag("FinaleGenerator")
        taggedTram = inst:HasTag("TramGenerator")
    end)
    local interaction = inst:GetAttribute("InteractionType")
    local isRepair = type(interaction) == "string" and norm(interaction) == "repairsystem"
    local hasRepairParts = (inst:FindFirstChild("ProxyPart") ~= nil)
        and (inst:FindFirstChild("ProgressBar") ~= nil or inst:FindFirstChild("SuccessIndicator") ~= nil or inst:FindFirstChild("RemoteEvent") ~= nil)
    local isGen = taggedFinale or taggedTram or isRepair or hasRepairParts
        or n:find("generator", 1, true) ~= nil
    if not isGen then return false end
    -- Generators are compact machines; never outline a whole room whose
    -- name happens to mention a generator. (Real generators can be tall.)
    local okB, _, sz = pcall(function() return inst:GetBoundingBox() end)
    if okB and sz and (sz.X > 35 or sz.Z > 35 or sz.Y > 160) then return false end
    if okB and sz and sz.X > 20 and sz.Z > 20 then return false end
    return true
end

local function generatorAnchorPart(root)
    if root.PrimaryPart then return root.PrimaryPart end
    local proxy = root:FindFirstChild("ProxyPart", true)
    if proxy and proxy:IsA("BasePart") then return proxy end
    local best, bestVol = nil, -1
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") then
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol then best, bestVol = d, v end
        end
    end
    return best
end

local function destroyGeneratorVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        rec.hlColor = nil
        rec.hlTrans = nil
        rec.brightColor = nil
        pcall(function() old:Destroy() end)
    end
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

local function refreshGeneratorVisual(rec)
    if not STATE.generatorEsp then
        if rec.hl or rec.bb then destroyGeneratorVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not root:IsDescendantOf(workspace) then
        destroyGeneratorVisual(rec)
        return
    end
    rec.hlColor = customColorOf("generatorEsp", GENERATOR_COLOR)
    local bright = accentOf(rec)
    local trans = customFillTransparency("generatorEsp")
    if not rec.hl or not rec.hl.Parent then
        local ok, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "PressureESP_GeneratorHighlight"
            h.FillColor = rec.hlColor
            h.FillTransparency = trans
            h.OutlineColor = bright
            pcall(function() h.OutlineSize = 3 end)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = root
            h.Parent = root
            return h
        end)
        rec.hl = ok and hl or nil
        rec.hlTrans = ok and trans or nil
    end
    if rec.hl then bright = applyHighlightStyle(rec, rec.hl, "generatorEsp", GENERATOR_COLOR) end
    local part = rec.part
    if not part or not part.Parent then
        part = generatorAnchorPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    if not part then return end
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        local offsetY = rec.offsetY
        if not offsetY then
            offsetY = math.clamp(part.Size.Y * 0.5 + 2.5, 2, 14)
            local okb, cf, size = pcall(function() return root:GetBoundingBox() end)
            if okb and cf and size then
                offsetY = math.clamp((cf.Position.Y + size.Y * 0.5) - part.Position.Y + 1.5, 2, 20)
            end
            rec.offsetY = offsetY
        end
        local ok2, bb, nameLbl, distLbl = pcall(function()
            local b = Instance.new("BillboardGui")
            b.Name = "PressureESP_GeneratorTag"
            b.Adornee = part
            b.AlwaysOnTop = true
            b.MaxDistance = 1200
            b.LightInfluence = 0
            b.Size = UDim2.new(0, 220, 0, 40)
            b.StudsOffset = Vector3.new(0, offsetY, 0)
            b.ClipsDescendants = false
            local n = Instance.new("TextLabel")
            n.Name = "Name"
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1, 0, 0, 22)
            n.Font = Enum.Font.GothamBold
            n.TextSize = 18
            n.TextColor3 = bright
            n.TextStrokeColor3 = Color3.new(0, 0, 0)
            n.TextStrokeTransparency = 0.1
            n.Text = "发电机"
            n.Parent = b
            local d = Instance.new("TextLabel")
            d.Name = "Distance"
            d.BackgroundTransparency = 1
            d.Position = UDim2.new(0, 0, 0, 23)
            d.Size = UDim2.new(1, 0, 0, 14)
            d.Font = Enum.Font.Gotham
            d.TextSize = 12
            d.TextColor3 = Color3.fromRGB(238, 238, 244)
            d.TextStrokeColor3 = Color3.new(0, 0, 0)
            d.TextStrokeTransparency = 0.25
            d.Text = ""
            d.Parent = b
            b.Parent = part
            return b, n, d
        end)
        if ok2 then
            rec.bb = bb
            rec.nameLbl = nameLbl
            rec.distLbl = distLbl
            rec.tagPart = part
            rec.lastDist = nil
        end
    end
    if rec.distLbl then
        local rp = playerPos()
        local pp = part.Position
        if rp then
            local studs = math.floor((pp - rp).Magnitude + 0.5)
            if rec.lastDist ~= studs then
                rec.lastDist = studs
                rec.distLbl.Text = studs .. " 格"
            end
        else
            local origin = cameraPos()
            local fallback = origin and math.floor((pp - origin).Magnitude + 0.5) or 0
            if rec.lastDist ~= fallback then
                rec.lastDist = fallback
                rec.distLbl.Text = fallback .. " 格"
            end
        end
    end
    applyLabelState(rec, "generatorEsp", bright)
end

local function trackGenerator(inst)
    if not isGeneratorModel(inst) then return nil end
    local rec = generators[inst]
    if rec then return rec end
    rec = { root = inst, hl = nil, bb = nil, born = os.clock() }
    generators[inst] = rec
    refreshGeneratorVisual(rec)
    return rec
end

local function tryTrackGenerator(inst)
    if inst and inst:IsA("Model") and isGeneratorModel(inst) then
        return trackGenerator(inst)
    end
    return nil
end

local function scanGenerators()
    local rooms = getRoomsFolder()
    local rootScan = rooms or workspace
    for _, d in ipairs(rootScan:GetDescendants()) do
        if d:IsA("Model") then tryTrackGenerator(d) end
    end
    if rooms then
        for _, d in ipairs(workspace:GetChildren()) do
            if d:IsA("Model") then tryTrackGenerator(d) end
        end
    end
end

local function cleanupGenerators()
    for root, rec in pairs(generators) do
        if not root:IsDescendantOf(workspace) then
            destroyGeneratorVisual(rec)
            generators[root] = nil
        elseif isGeneratorFixed(root) then
            -- Repaired: stop highlighting
            destroyGeneratorVisual(rec)
            generators[root] = nil
        else
            refreshGeneratorVisual(rec)
        end
    end
end

local function liveGeneratorCount()
    local n = 0
    for root in pairs(generators) do
        if root:IsDescendantOf(workspace) and not isGeneratorFixed(root) then n = n + 1 end
    end
    return n
end

--------------------------------------------------------------------------------
-- Loot / Keycard ESP: keycards, items, Research, Batteries & rare pickups
-- spawns in DrawerBase / ItemSpawn / Present SpawnLocations + dropped items
--------------------------------------------------------------------------------

local LOOT_COLORS = {
    keycard = Color3.fromRGB(255, 214, 64),
    item = Color3.fromRGB(255, 152, 72),
    currency = Color3.fromRGB(118, 235, 140),
    rare = Color3.fromRGB(255, 92, 92),
    neostyk = Color3.fromRGB(255, 112, 220),
    battery = Color3.fromRGB(172, 236, 96),
}

local LOOT_DISTANCE = {
    keycard = 900,
    rare = 350,
    item = 200,
    neostyk = 200,
    battery = 200,
    currency = 130,
}
-- Highlights outline the item's actual meshes; only enable them nearby so
-- we stay well under Roblox's active-Highlight limit.
local LOOT_HIGHLIGHT_DIST = {
    keycard = 220,
    rare = 120,
    item = 85,
    neostyk = 95,
    battery = 95,
    currency = 85,
}

local LOOT_KEY_TYPES = { KeyCard = true, InnerKeyCard = true, PasswordPaper = true }
local LOOT_ITEM_TYPES = {
    ItemBase = true, Hanger = true, NeoStykPickup = true, Battery = true,
    DrawerLandmine = true, Notebook = true,
}
local LOOT_RARE_TYPES = { Hanger = true, DrawerLandmine = true, Notebook = true }
local LOOT_LABELS = {
    hanger = "救赎者左轮", drawerlandmine = "地雷", notebook = "笔记本",
    neostykpickup = "NeoStyk 荧光棒", battery = "电池",
}
local lootItems = {}

local function lootDisplayName(inst, fallback)
    for _, attrName in ipairs({ "DisplayName", "ItemName" }) do
        local v = inst:GetAttribute(attrName)
        if type(v) == "string" and v ~= "" then return v end
    end
    local attr = inst:GetAttribute("InteractionType")
    if attr and LOOT_LABELS[norm(attr)] then return LOOT_LABELS[norm(attr)] end
    local n = tostring(inst.Name or "")
    if n == "" or n == "Model" or n == "Part" or n == "MeshPart" then return fallback or "物品" end
    return (n:gsub("(%l)(%u)", "%1 %2"))
end

local function keycardLabel(inst)
    local k = norm(inst.Name)
    if k == "passwordpaper" then return "密码纸" end
    local dn = inst:GetAttribute("DisplayName")
    if type(dn) == "string" and dn ~= "" then return dn end
    if k == "keycard" or k == "normalkeycard" then return "钥匙卡" end
    local base = tostring(inst.Name):gsub("[Kk][Ee][Yy]%s*[Cc][Aa][Rr][Dd]$", "")
    base = base:gsub("[_%-%s]+$", ""):gsub("^[_%-%s]+", "")
    if base == "" then return "钥匙卡" end
    base = base:gsub("(%l)(%u)", "%1 %2")
    return base .. " 钥匙卡"
end

local function isShopStock(inst)
    local rooms = getRoomsFolder()
    local p = inst.Parent
    while p and p ~= workspace do
        if p.Name == "Shop" and p.Parent and rooms and p.Parent.Parent == rooms then return true end
        p = p.Parent
    end
    return false
end

local function lootInfo(inst)
    if not inst or not inst:IsA("Model") then return nil end
    -- Only real spawned pickups carry InteractionType. Name-only "keycard"
    -- matches hit whole rooms (e.g. CatwalkKeycard1), so never classify
    -- from a name alone.
    local attr = inst:GetAttribute("InteractionType")
    if not attr then return nil end
    local ok, inWs = pcall(function() return inst:IsDescendantOf(workspace) end)
    if not ok or not inWs then return nil end
    if inst:FindFirstChild("SpawnLocations") then return nil end
    local rooms = getRoomsFolder()
    if rooms and inst.Parent == rooms then return nil end
    if LOOT_KEY_TYPES[attr] then
        -- Keycard pickups are tiny; reject room/door models that carry a
        -- stray keycard tag so we only highlight the card itself.
        local okB, _, sz = pcall(function() return inst:GetBoundingBox() end)
        if okB and sz and (sz.X > 15 or sz.Y > 15 or sz.Z > 15) then return nil end
        return "keycard", keycardLabel(inst), LOOT_COLORS.keycard
    end
    -- Shop merchandise is on display for purchase, not spawned loot
    if isShopStock(inst) then return nil end
    if attr == "CurrencyBase" then
        local dn = inst:GetAttribute("DisplayName")
        if type(dn) == "string" and dn ~= "" then return "rare", dn, LOOT_COLORS.rare end
        local n = tonumber(inst:GetAttribute("Amount"))
        if not n then n = tonumber(tostring(inst.Name):match("(%d+)")) end
        return "currency", n and ("研究点数 +" .. tostring(math.floor(n))) or "研究点数", LOOT_COLORS.currency
    end
    if attr == "NeoStykPickup" then return "neostyk", "NeoStyk 荧光棒", LOOT_COLORS.neostyk end
    if attr == "Battery" then return "battery", "电池", LOOT_COLORS.battery end
    if attr == "DrawerLandmine" then return "rare", "陷阱：别碰", LOOT_COLORS.rare end
    if attr and LOOT_ITEM_TYPES[attr] then
        local label = lootDisplayName(inst)
        if LOOT_RARE_TYPES[attr] then return "rare", label, LOOT_COLORS.rare end
        return "item", label, LOOT_COLORS.item
    end
    return nil
end

local function lootAnchorPart(root)
    if root:IsA("BasePart") then return root end
    local proxy = root:FindFirstChild("ProxyPart", true)
    if proxy and proxy:IsA("BasePart") then return proxy end
    if root.PrimaryPart then return root.PrimaryPart end
    local best, bestVol = nil, -1
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") then
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol then best, bestVol = d, v end
        end
    end
    return best
end

local function destroyLootVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        rec.hlOn = nil
        rec.hlColor = nil
        rec.hlTrans = nil
        rec.brightColor = nil
        pcall(function() old:Destroy() end)
    end
    if rec.box then
        local old = rec.box
        rec.box = nil
        rec.boxPart = nil
        rec.boxInput = nil
        pcall(function() old:Destroy() end)
    end
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

local function refreshLootVisual(rec)
    if not STATE.lootEsp then
        if rec.hl or rec.box or rec.bb then destroyLootVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not root:IsDescendantOf(workspace) then
        destroyLootVisual(rec)
        return
    end
    -- Anchor part is resolved once and reused until it disappears
    local part = rec.part
    if not part or not part.Parent then
        part = lootAnchorPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    if not part then return end
    local color = customColorOf("lootEsp", rec.color)
    local isKey = rec.kind == "keycard"
    local maxDist = LOOT_DISTANCE[rec.kind] or 180
    local origin = cameraPos()
    local rp = playerPos()
    local pp = part.Position
    local dist = origin and (pp - origin).Magnitude or 0
    local hlInRange = (not origin) or dist <= (LOOT_HIGHLIGHT_DIST[rec.kind] or 85)
    -- Remove any legacy hitbox box from an older version
    if rec.box then
        local old = rec.box
        rec.box = nil
        rec.boxPart = nil
        rec.boxInput = nil
        pcall(function() old:Destroy() end)
    end
    -- Highlight the item's own meshes (Adornee = pickup model), never a box
    -- around its invisible ProxyPart hitbox.
    rec.hlColor = color
    local bright = accentOf(rec)
    local trans = customFillTransparency("lootEsp")
    if not rec.hl or not rec.hl.Parent then
        local okh, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "PressureESP_LootHighlight"
            h.FillColor = color
            h.FillTransparency = trans
            h.OutlineColor = bright
            pcall(function() h.OutlineSize = isKey and 3 or 2 end)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = root
            h.Parent = root
            return h
        end)
        rec.hl = okh and hl or nil
        rec.hlOn = nil
        rec.hlTrans = okh and trans or nil
    end
    if rec.hl then
        bright = applyHighlightStyle(rec, rec.hl, "lootEsp", rec.color)
        if rec.hlOn ~= hlInRange then
            rec.hlOn = hlInRange
            pcall(function() rec.hl.Enabled = hlInRange end)
        end
    end
    -- Billboard tag: name + distance
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        local offsetY = rec.offsetY
        if not offsetY then
            offsetY = math.clamp(part.Size.Y * 0.5 + 1.5, 1.2, 10)
            local okb, cf, size = pcall(function() return root:GetBoundingBox() end)
            if okb and cf and size then
                offsetY = math.clamp((cf.Position.Y + size.Y * 0.5) - pp.Y + 1.2, 1.2, 16)
            end
            rec.offsetY = offsetY
        end
        local nameSize = isKey and 18 or ((rec.kind == "rare") and 16 or 14)
        local ok2, bb, nameLbl, distLbl = pcall(function()
            local b = Instance.new("BillboardGui")
            b.Name = "PressureESP_LootTag"
            b.Adornee = part
            b.AlwaysOnTop = true
            b.MaxDistance = maxDist
            b.LightInfluence = 0
            b.Size = UDim2.new(0, isKey and 220 or 190, 0, isKey and 38 or 32)
            b.StudsOffset = Vector3.new(0, offsetY, 0)
            b.ClipsDescendants = false
            local n = Instance.new("TextLabel")
            n.Name = "Name"
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1, 0, 0, nameSize + 4)
            n.Font = Enum.Font.GothamBold
            n.TextSize = nameSize
            n.TextColor3 = bright
            n.TextStrokeColor3 = Color3.new(0, 0, 0)
            n.TextStrokeTransparency = 0.1
            n.Text = rec.name
            n.Parent = b
            local d = Instance.new("TextLabel")
            d.Name = "Distance"
            d.BackgroundTransparency = 1
            d.Position = UDim2.new(0, 0, 0, nameSize + 4)
            d.Size = UDim2.new(1, 0, 0, 13)
            d.Font = Enum.Font.Gotham
            d.TextSize = 11
            d.TextColor3 = Color3.fromRGB(238, 238, 244)
            d.TextStrokeColor3 = Color3.new(0, 0, 0)
            d.TextStrokeTransparency = 0.25
            d.Text = ""
            d.Parent = b
            b.Parent = part
            return b, n, d
        end)
        if ok2 then
            rec.bb = bb
            rec.nameLbl = nameLbl
            rec.distLbl = distLbl
            rec.tagPart = part
            rec.lastDist = nil
        end
    end
    if rec.nameLbl and rec.nameLbl.Text ~= rec.name then rec.nameLbl.Text = rec.name end
    if rec.distLbl then
        if rp then
            local studs = math.floor((pp - rp).Magnitude + 0.5)
            if rec.lastDist ~= studs then
                rec.lastDist = studs
                rec.distLbl.Text = studs .. " 格"
            end
        else
            local fallback = origin and math.floor((pp - origin).Magnitude + 0.5) or 0
            if rec.lastDist ~= fallback then
                rec.lastDist = fallback
                rec.distLbl.Text = fallback .. " 格"
            end
        end
    end
    applyLabelState(rec, "lootEsp", bright)
end

local function announceKeycard(rec)
    if rec.announced then return end
    rec.announced = true
    if rec.kind ~= "keycard" then return end
    local header = rec.name == "密码纸" and "发现密码" or "发现钥匙卡"
    showNotification(rec.name, rec.color, header)
end

local function trackLoot(inst, kind, label, color)
    if not kind then
        kind, label, color = lootInfo(inst)
    end
    if not kind then return nil end
    local rec = lootItems[inst]
    if rec then
        rec.attr = inst:GetAttribute("InteractionType")
        if rec.kind ~= kind or rec.name ~= label then
            rec.kind = kind
            rec.name = label
            rec.color = color
            destroyLootVisual(rec)
            if kind == "keycard" then announceKeycard(rec) end
            refreshLootVisual(rec)
        else
            rec.color = color
        end
        return rec
    end
    rec = {
        root = inst,
        kind = kind,
        attr = inst:GetAttribute("InteractionType"),
        name = label,
        color = color,
        hl = nil,
        box = nil,
        bb = nil,
        announced = false,
        born = os.clock(),
    }
    lootItems[inst] = rec
    if kind == "keycard" then announceKeycard(rec) end
    refreshLootVisual(rec)
    return rec
end

local function tryTrackLoot(inst)
    local kind, label, color = lootInfo(inst)
    if kind then return trackLoot(inst, kind, label, color) end
    return nil
end

--------------------------------------------------------------------------------
-- Late-attribute watcher
-- Loot templates in ReplicatedStorage.Items carry no InteractionType; the
-- server sets it on the spawned model right around the time it is parented
-- (sometimes after). Instead of rescanning the whole map on a timer, watch
-- just the plausible pickup models for that one attribute change.
--------------------------------------------------------------------------------

local attrConns = setmetatable({}, { __mode = "k" })

local function onWatchedAttrChanged(inst)
    if not running or not inst.Parent then return end
    local attr = inst:GetAttribute("InteractionType")
    if attr == "LockerBase" or attr == "MonsterLocker" then
        tryTrackLocker(inst)
    end
    if attr ~= nil then
        tryTrackLoot(inst)
    end
end

local function isLootAttrCandidate(inst)
    if inst:FindFirstChild("ProxyPart") or inst:FindFirstChild("SpawnLocations") then return true end
    local p = inst.Parent
    for _ = 1, 4 do
        if not p or p == workspace then break end
        if p.Name == "SpawnLocations" or p:GetAttribute("InteractionType") ~= nil then return true end
        p = p.Parent
    end
    local n = norm(inst.Name)
    return n:find("keycard", 1, true) ~= nil or n:find("passwordpaper", 1, true) ~= nil
        or n:find("currency", 1, true) ~= nil or n:find("locker", 1, true) ~= nil
end

local function watchModelAttrs(inst)
    if attrConns[inst] then return end
    if inst:GetAttribute("InteractionType") ~= nil then return end
    if not isLootAttrCandidate(inst) then return end
    local ok, sig = pcall(function() return inst:GetAttributeChangedSignal("InteractionType") end)
    if not ok or not sig then return end
    attrConns[inst] = sig:Connect(function() onWatchedAttrChanged(inst) end)
end

local function scanLootFolder(container)
    if not container then return end
    for _, d in ipairs(container:GetDescendants()) do
        if d:IsA("Model") then
            local kind, label, color = lootInfo(d)
            if kind then
                trackLoot(d, kind, label, color)
            elseif not attrConns[d] then
                watchModelAttrs(d)
            end
        end
    end
end

local function scanLoot()
    scanLootFolder(getRoomsFolder())
    local gf = workspace:FindFirstChild("GameplayFolder")
    local rooms = getRoomsFolder()
    if gf then
        for _, ch in ipairs(gf:GetChildren()) do
            if ch ~= rooms and (ch:IsA("Folder") or ch:IsA("Model")) then
                scanLootFolder(ch)
            end
        end
    end
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch:IsA("Model") then
            local kind, label, color = lootInfo(ch)
            if kind then
                trackLoot(ch, kind, label, color)
            elseif not attrConns[ch] then
                watchModelAttrs(ch)
            end
        end
    end
end

local function cleanupLoot()
    for root, rec in pairs(lootItems) do
        if not root:IsDescendantOf(workspace) then
            destroyLootVisual(rec)
            lootItems[root] = nil
        else
            -- Re-classify only when InteractionType changed; the common path
            -- is a single attribute read plus the cheap visual refresh
            local attr = root:GetAttribute("InteractionType")
            if attr ~= rec.attr then
                rec.attr = attr
                local kind, label, color = lootInfo(root)
                if not kind then
                    destroyLootVisual(rec)
                    lootItems[root] = nil
                    rec = nil
                elseif kind ~= rec.kind or label ~= rec.name then
                    rec.kind = kind
                    rec.name = label
                    rec.color = color
                    destroyLootVisual(rec)
                    if kind == "keycard" then announceKeycard(rec) end
                else
                    rec.color = color
                end
            end
            if rec then refreshLootVisual(rec) end
        end
    end
end

local function liveLootCount()
    local n = 0
    for root in pairs(lootItems) do
        if root:IsDescendantOf(workspace) then n = n + 1 end
    end
    return n
end

--------------------------------------------------------------------------------
-- Door ESP: real progression doors only (ProgressDoor + Enter/Exit links)
--------------------------------------------------------------------------------

local DOOR_COLOR = Color3.fromRGB(96, 204, 255)
local DOOR_LOCKED_COLOR = Color3.fromRGB(255, 112, 112)
local DOOR_TAG_MAX = 260
local DOOR_HIGHLIGHT_DIST = 100
local doors = {}
local scannedRoomContainers = setmetatable({}, { __mode = "k" })
local doorAttrConns = setmetatable({}, { __mode = "k" })

local function isDoorCandidate(inst)
    if not inst or not inst:IsA("Model") then return false end
    local kind = inst:GetAttribute("InteractionType")
    if kind ~= "DoorBase" and kind ~= "DoubleDoor" and kind ~= "LargeRoundDoor" and kind ~= "InnerLock" and kind ~= "BigDoor" then return false end
    local ok, inWs = pcall(function() return inst:IsDescendantOf(workspace) end)
    if not ok or not inWs then return false end
    if inst:FindFirstAncestor("TricksterDoor") then return false end
    local open = inst:FindFirstChild("OpenValue")
    if open and open:IsA("ValueBase") and open.Value then return false end
    -- BigDoor is also used for scenery, so it needs the progression checks below
    if kind ~= "DoorBase" and kind ~= "BigDoor" then return true end
    if inst:GetAttribute("ProgressDoor") == true then return true end
    -- Side-by-side pairs (e.g. SewersDam): each leaf sits under a DoubleDoorSide model
    -- and has no Enter/Exit links or ProgressDoor attribute of its own
    local parent = inst.Parent
    if parent and parent:GetAttribute("InteractionType") == "DoubleDoorSide" then return true end
    -- Real doors connect two rooms; display/decorative doors do not
    local enter = inst:FindFirstChild("Enter")
    local exit = inst:FindFirstChild("Exit")
    return enter ~= nil and enter:IsA("ObjectValue")
        and exit ~= nil and exit:IsA("ObjectValue")
end

local function isProgressDoor(inst)
    if not isDoorCandidate(inst) then return false end
    if inst:GetAttribute("InteractionType") ~= "DoorBase" then return true end
    local okB, _, sz = pcall(function() return inst:GetBoundingBox() end)
    if okB and sz and (sz.X > 26 or sz.Y > 26 or sz.Z > 20) then return false end
    return true
end

local function doorAnchorPart(root)
    local best, bestVol = nil, -1
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency < 0.9 then
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol then best, bestVol = d, v end
        end
    end
    return best or root:FindFirstChild("CollisionPart", true) or root:FindFirstChild("Root", true)
end

local function destroyDoorVisual(rec)
    if rec.hl then
        local old = rec.hl
        rec.hl = nil
        rec.hlOn = nil
        rec.hlColor = nil
        rec.hlTrans = nil
        rec.brightColor = nil
        pcall(function() old:Destroy() end)
    end
    if rec.bb then
        local old = rec.bb
        rec.bb = nil
        rec.nameLbl = nil
        rec.distLbl = nil
        rec.tagPart = nil
        pcall(function() old:Destroy() end)
    end
    rec.lastDist = nil
end

local function refreshDoorVisual(rec)
    if not STATE.doorEsp then
        if rec.hl or rec.bb then destroyDoorVisual(rec) end
        return
    end
    local root = rec.root
    if not root or not isDoorCandidate(root) then
        destroyDoorVisual(rec)
        return
    end
    local locked = root:GetAttribute("Locked") == true
    local baseColor = locked and DOOR_LOCKED_COLOR or DOOR_COLOR
    local color = customColorOf("doorEsp", baseColor)
    if rec.baseColor ~= baseColor then
        rec.baseColor = baseColor
        if rec.nameLbl then rec.nameLbl.Text = locked and "上锁的门" or "门" end
    end
    rec.color = baseColor
    rec.hlColor = color
    local bright = accentOf(rec)
    local part = rec.part
    if not part or not part.Parent then
        part = doorAnchorPart(root)
        rec.part = part
        rec.offsetY = nil
    end
    local origin = cameraPos()
    local rp = playerPos()
    local pp = part and part.Position or (origin or Vector3.zero)
    local dist = origin and (pp - origin).Magnitude or 0
    local hlInRange = (not origin) or dist <= DOOR_HIGHLIGHT_DIST
    local trans = customFillTransparency("doorEsp")
    if not rec.hl or not rec.hl.Parent then
        local okh, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "PressureESP_DoorHighlight"
            h.FillColor = color
            h.FillTransparency = trans
            h.OutlineColor = bright
            pcall(function() h.OutlineSize = 3 end)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = root
            h.Parent = root
            return h
        end)
        rec.hl = okh and hl or nil
        rec.hlOn = nil
        rec.hlTrans = okh and trans or nil
    end
    if rec.hl then
        bright = applyHighlightStyle(rec, rec.hl, "doorEsp", baseColor)
        if rec.hlOn ~= hlInRange then
            rec.hlOn = hlInRange
            pcall(function() rec.hl.Enabled = hlInRange end)
        end
    end
    if not part then return end
    if not rec.bb or not rec.bb.Parent or rec.tagPart ~= part then
        if rec.bb then
            local old = rec.bb
            rec.bb = nil
            pcall(function() old:Destroy() end)
        end
        local offsetY = rec.offsetY
        if not offsetY then
            offsetY = math.clamp(part.Size.Y * 0.5 + 2, 2, 14)
            local okb, cf, size = pcall(function() return root:GetBoundingBox() end)
            if okb and cf and size then
                offsetY = math.clamp((cf.Position.Y + size.Y * 0.5) - pp.Y + 1.5, 2, 18)
            end
            rec.offsetY = offsetY
        end
        local ok2, bb, nameLbl, distLbl = pcall(function()
            local b = Instance.new("BillboardGui")
            b.Name = "PressureESP_DoorTag"
            b.Adornee = part
            b.AlwaysOnTop = true
            b.MaxDistance = DOOR_TAG_MAX
            b.LightInfluence = 0
            b.Size = UDim2.new(0, 180, 0, 36)
            b.StudsOffset = Vector3.new(0, offsetY, 0)
            b.ClipsDescendants = false
            local n = Instance.new("TextLabel")
            n.Name = "Name"
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1, 0, 0, 20)
            n.Font = Enum.Font.GothamBold
            n.TextSize = 15
            n.TextColor3 = bright
            n.TextStrokeColor3 = Color3.new(0, 0, 0)
            n.TextStrokeTransparency = 0.1
            n.Text = locked and "上锁的门" or "门"
            n.Parent = b
            local d = Instance.new("TextLabel")
            d.Name = "Distance"
            d.BackgroundTransparency = 1
            d.Position = UDim2.new(0, 0, 0, 21)
            d.Size = UDim2.new(1, 0, 0, 13)
            d.Font = Enum.Font.Gotham
            d.TextSize = 11
            d.TextColor3 = Color3.fromRGB(238, 238, 244)
            d.TextStrokeColor3 = Color3.new(0, 0, 0)
            d.TextStrokeTransparency = 0.25
            d.Text = ""
            d.Parent = b
            b.Parent = part
            return b, n, d
        end)
        if ok2 then
            rec.bb = bb
            rec.nameLbl = nameLbl
            rec.distLbl = distLbl
            rec.tagPart = part
            rec.lastDist = nil
        end
    end
    if rec.distLbl then
        local studs = rp and math.floor((pp - rp).Magnitude + 0.5)
            or (origin and math.floor(dist + 0.5) or 0)
        if rec.lastDist ~= studs then
            rec.lastDist = studs
            rec.distLbl.Text = studs .. " 格"
        end
    end
    applyLabelState(rec, "doorEsp", bright)
end

local function trackDoor(inst)
    if not isProgressDoor(inst) then return nil end
    local rec = doors[inst]
    if rec then return rec end
    rec = { root = inst, color = DOOR_COLOR, hl = nil, bb = nil, born = os.clock() }
    doors[inst] = rec
    refreshDoorVisual(rec)
    return rec
end

local function tryTrackDoor(inst)
    if inst and inst:IsA("Model") and isDoorCandidate(inst) then
        return trackDoor(inst)
    end
    return nil
end

local function watchDoorAttrs(inst)
    if doorAttrConns[inst] then return end
    local p = inst.Parent
    if not (p and p.Name == "Entrances") then return end
    local ok, sig = pcall(function() return inst:GetAttributeChangedSignal("ProgressDoor") end)
    local ok2, sig2 = pcall(function() return inst:GetAttributeChangedSignal("InteractionType") end)
    local list = {}
    if ok and sig then list[#list + 1] = sig:Connect(function() tryTrackDoor(inst) end) end
    if ok2 and sig2 then list[#list + 1] = sig2:Connect(function() tryTrackDoor(inst) end) end
    if #list > 0 then doorAttrConns[inst] = list end
end

scanDoorFolder = function(container)
    if not container then return end
    for _, d in ipairs(container:GetDescendants()) do
        if d:IsA("Model") then
            if isDoorCandidate(d) then
                trackDoor(d)
            else
                watchDoorAttrs(d)
            end
        end
    end
end

refreshDoorScan = function()
    local rooms = getRoomsFolder()
    if not rooms then return end
    scanDoorFolder(rooms)
    for _, room in ipairs(rooms:GetChildren()) do
        scannedRoomContainers[room] = true
    end
end

local function scanDoors()
    refreshDoorScan()
end

-- New rooms can replicate in a batch after their parent folder exists; check
-- each room container once so doors in newly loaded rooms are always found.
local function scanNewRoomsForDoors()
    if not STATE.doorEsp then return end
    local rooms = getRoomsFolder()
    if not rooms then return end
    for _, room in ipairs(rooms:GetChildren()) do
        if not scannedRoomContainers[room] then
            scannedRoomContainers[room] = true
            scanDoorFolder(room)
        end
    end
end

local function cleanupDoors()
    for root, rec in pairs(doors) do
        if not root:IsDescendantOf(workspace) or not isDoorCandidate(root) then
            destroyDoorVisual(rec)
            doors[root] = nil
        else
            refreshDoorVisual(rec)
        end
    end
end

--------------------------------------------------------------------------------
-- Event hooks, initial scan, housekeeping
--------------------------------------------------------------------------------

conns[#conns + 1] = workspace.DescendantAdded:Connect(function(inst)
    if inst:IsA("Model") then
        if isTricksterRoom(inst) then
            local rooms = getRoomsFolder()
            if rooms and inst:IsDescendantOf(rooms) then trackTricksterRoom(inst) end
        end
        if STATE.antiAbomination and Anti.isAbominationModel and Anti.isAbominationModel(inst) then Anti.neutralizeAbomination(inst) end
        if STATE.antiFirewall and Anti.isFirewallModel and Anti.isFirewallModel(inst) then Anti.neutralizeFirewallModel(inst) end
        if STATE.antiTurret and Anti.isTurretModel and Anti.isTurretModel(inst) then Anti.neutralizeTurretModel(inst) end
        tryTrackLocker(inst)
        tryTrackGenerator(inst)
        tryTrackDoor(inst)
        watchDoorAttrs(inst)
        if STATE.doorEsp and scanDoorFolder
            and (inst.Name == "Rooms" or inst.Name == "Entrances" or inst:FindFirstChild("Entrances")) then
            scanDoorFolder(inst)
        end
        tryTrackLoot(inst)
        watchModelAttrs(inst)
        if isSearchlightModel(inst) and STATE.removeLights then hideTree(inst) end
        tryTrack(inst, "ws")
    elseif inst:IsA("BasePart") then
        if inst.Parent == workspace then
            tryTrack(inst, "ws")
        elseif STATE.removeLights and hiddenTrees[inst.Parent] then
            rememberAndHide(inst)
        end
    elseif inst:IsA("RemoteEvent") then
        local root = registerSearchlightRemote(inst)
        if root and STATE.removeLights then hideSearchlightAround(root) end
    elseif inst:IsA("Sound") and STATE.antiFirewall and inst.Name == "FireWallMusic" then
        pcall(function() inst:Stop() end)
        pcall(function() inst.Volume = 0 end)
    end
end)

for _, tag in ipairs({ "NodeMonster", "ClientNodeMonster", "Monster", "Squiddle" }) do
    local ok, sig = pcall(function() return CollectionService:GetInstanceAddedSignal(tag) end)
    if ok and sig then
        conns[#conns + 1] = sig:Connect(function(inst)
            tryTrack(inst, "tag")
        end)
    end
end

local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
local specialEffect = eventsFolder and eventsFolder:FindFirstChild("SpecialEffect")
if specialEffect then
    conns[#conns + 1] = specialEffect.OnClientEvent:Connect(function(key, a1)
        if key == "EntityIndicator" and typeof(a1) == "Instance" then
            tryTrack(a1, "indicator", true)
        end
    end)
end

local function initialScan()
    local mf = getMonstersFolder()
    if mf then
        for _, ch in ipairs(mf:GetChildren()) do
            if ch:IsA("BasePart") or ch:IsA("Model") then tryTrack(ch, "init") end
        end
    end
    for _, tag in ipairs({ "NodeMonster", "ClientNodeMonster", "Monster", "Squiddle" }) do
        for _, inst in ipairs(CollectionService:GetTagged(tag)) do
            tryTrack(inst, "init")
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") then
            if isSearchlightModel(d) then
                if STATE.removeLights then hideTree(d) end
            end
            if ENTITY_NAMES[norm(d.Name)] then tryTrack(d, "init") end
        elseif d:IsA("RemoteEvent") and d.Name == "RemoteEvent" then
            registerSearchlightRemote(d)
        elseif d:IsA("BasePart") and d.Parent == workspace then
            if ENTITY_NAMES[norm(d.Name)] then tryTrack(d, "init") end
        end
    end
    if STATE.removeLights then applyRemovalNow() end
    scanTricksterRooms()
    scanLockers()
    scanGenerators()
    scanDoors()
    scanLoot()
    if STATE.antiAbomination and Anti.scanAbomination then Anti.scanAbomination() end
    if STATE.antiFirewall and Anti.scanFirewall then Anti.scanFirewall() end
    if STATE.antiTurret and applyAntiTurretNow then applyAntiTurretNow() end
end

-- Steady-state loop. Everything is event-driven (DescendantAdded + attribute
-- watchers + tag signals) and each tick only touches already-tracked objects,
-- using cached anchor parts, cached colors and change-guarded property writes.
local function housekeeping()
    while running do
        invalidatePositionCache()
        cleanupTricksterRooms()
        cleanupLockers()
        cleanupGenerators()
        scanNewRoomsForDoors()
        cleanupDoors()
        cleanupLoot()
        if STATE.antiAbomination and Anti.scanAbomination then Anti.scanAbomination() end
        if STATE.antiFirewall and Anti.scanFirewall then Anti.scanFirewall() end
        if Anti.maybeFullScan then Anti.maybeFullScan() end

        for root, rec in pairs(entities) do
            if not root:IsDescendantOf(workspace) then
                destroyVisual(rec)
                entities[root] = nil
            else
                if rec.name == "实体" then
                    local nm, isN, col = resolveInfo(root)
                    if nm and nm ~= rec.name then
                        rec.name = nm
                        rec.color = col
                        if isN and not rec.isNode then
                            rec.isNode = true
                            notifyNode(rec)
                        end
                    end
                end
                refreshVisual(rec)
            end
        end

        for _, ch in ipairs(workspace:GetChildren()) do
            if ch:IsA("BasePart") or ch:IsA("Model") then
                if ENTITY_NAMES[norm(ch.Name)] or hasMonsterTag(ch) then
                    tryTrack(ch, "poll")
                end
            end
        end
        local mf = getMonstersFolder()
        if mf then
            for _, ch in ipairs(mf:GetChildren()) do
                if ch:IsA("BasePart") or ch:IsA("Model") then tryTrack(ch, "poll") end
            end
        end

        local liveLights = 0
        for root in pairs(slRoots) do
            if root:IsDescendantOf(workspace) then
                liveLights = liveLights + 1
                if not namecallHooked and STATE.stealth and root:GetAttribute("DisabledEyes") ~= true then
                    pcall(function() root:SetAttribute("DisabledEyes", true) end)
                end
                if STATE.removeLights then
                    local p = root.Parent
                    if p then
                        for _, sib in ipairs(p:GetChildren()) do
                            if isSearchlightModel(sib) and not hiddenTrees[sib] then hideTree(sib) end
                        end
                    end
                end
            end
        end

        local ec = 0
        for _ in pairs(entities) do ec = ec + 1 end
        local tc = liveTricksterCount()
        local realLockers, fakeLockers = liveLockerCounts()
        local liveLoot = liveLootCount()
        if syncStatusUI then
            syncStatusUI(ec, liveLights, realLockers + fakeLockers, fakeLockers, liveLoot, tc > 0)
        end
        task.wait(0.2)
    end
end

--------------------------------------------------------------------------------
-- Start & public handle
--------------------------------------------------------------------------------

local function stop()
    running = false
    pcall(function()
        if _G.PressureESP_ConfigUI and _G.PressureESP_ConfigUI.Destroy then
            _G.PressureESP_ConfigUI.Destroy()
        end
    end)
    for i = #conns, 1, -1 do
        local c = conns[i]
        conns[i] = nil
        pcall(function() c:Disconnect() end)
    end
    for inst, c in pairs(attrConns) do
        attrConns[inst] = nil
        pcall(function() c:Disconnect() end)
    end
    for inst, list in pairs(doorAttrConns) do
        doorAttrConns[inst] = nil
        for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
    end
    for root, rec in pairs(entities) do
        destroyVisual(rec)
        entities[root] = nil
    end
    for root, rec in pairs(tricksterRooms) do
        destroyTricksterVisual(rec)
        tricksterRooms[root] = nil
    end
    for root, rec in pairs(lockers) do
        destroyLockerVisual(rec)
        lockers[root] = nil
    end
    for root, rec in pairs(generators) do
        destroyGeneratorVisual(rec)
        generators[root] = nil
    end
    for root, rec in pairs(doors) do
        destroyDoorVisual(rec)
        doors[root] = nil
    end
    for root, rec in pairs(lootItems) do
        destroyLootVisual(rec)
        lootItems[root] = nil
    end
    if restoreHiddenNow then restoreHiddenNow() end
    if eyeRayBlockPart then
        pcall(function() eyeRayBlockPart:Destroy() end)
        eyeRayBlockPart = nil
    end
    if gameMeta and ourNamecall and gameMeta.__namecall == ourNamecall then
        pcall(function() setreadonly(gameMeta, false) end)
        gameMeta.__namecall = oldNamecall
        pcall(function() setreadonly(gameMeta, true) end)
    end
    if gui then
        local g = gui
        gui = nil
        pcall(function() g:Destroy() end)
    end
    if _G.PressureESP then _G.PressureESP = nil end
end

local okInit, initErr = xpcall(initialScan, debug.traceback)
if not okInit then
    stop()
    error(initErr, 0)
end
task.spawn(housekeeping)

featureTables = {
    esp = entities,
    lockerEsp = lockers,
    monsterLockerEsp = lockers,
    lootEsp = lootItems,
    generatorEsp = generators,
    doorEsp = doors,
    tricksterRoom = tricksterRooms,
}
featureRefreshers = {
    esp = refreshVisual,
    lockerEsp = refreshLockerVisual,
    monsterLockerEsp = refreshLockerVisual,
    lootEsp = refreshLootVisual,
    generatorEsp = refreshGeneratorVisual,
    doorEsp = refreshDoorVisual,
    tricksterRoom = refreshTricksterVisual,
}

_G.PressureESP = {
    State = STATE,
    Settings = ESP_SETTINGS,
    Stop = stop,
    TricksterRooms = tricksterRooms,
    Lockers = lockers,
    Generators = generators,
    Doors = doors,
    Loot = lootItems,
    Notify = function(name)
        name = tostring(name or "测试实体")
        showNotification(name, colorFor(name, PRIMARY_KEYS[norm(name)] == true))
    end,
}

if identifyexecutor then
    pcall(function() identifyexecutor() end)
end
