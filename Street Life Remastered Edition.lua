local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local teleportService = game:GetService("TeleportService")
local httpService = game:GetService("HttpService")
local pathfindingService = game:GetService("PathfindingService")
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local coreGui = game:GetService("CoreGui")
local localPlayer = players.LocalPlayer
local newcclosure = newcclosure or function(p2) return p2 end
local checkcaller = checkcaller or function() return false end
local hookfunction = hookfunction or replaceclosure
local getnamecallmethod = getnamecallmethod
local setnamecallmethod = setnamecallmethod
local v13 = {
  Enabled = false,
  Resolve = nil,
  Pending = nil,
  FireRemote = nil,
}

task.spawn(function()
  local ok, fireRemote = pcall(function()
    local waitForChild = replicatedStorage:WaitForChild("Modules", 30)
    local waitForChild2 = waitForChild:WaitForChild("GunFramework", 30):WaitForChild(
      "Remotes", 30
    )

    return waitForChild2:WaitForChild("Fire", 30)
  end)

  if ok and fireRemote then
    v13.FireRemote = fireRemote
  end
end)
local seen = {}

for _, value in ipairs({
  "103147620865081", "116048588333795", "83640716223541", "72579423244522", "10734950309",
  "3926305904", "12977615774", "18245826428", "116204929609664", "128155293790451",
  "95816097006870", "4996891970", "70449495580650", "1204397029", "529659138", "15861930865",
  "13329667664", "120330515197752", "11558559086", "14840862230", "13387627918", "13711943220",
  "19005999590", "80114840017452", "111833693501471", "74812558983299", "74360183964831",
  "91717322021928", "106985554407226", "137206543747815", "76383795824440", "111973669155622",
  "15088255768", "107845011312901", "6065821980", "11389137937", "6065821596", "6065775281",
  "5642383285", "1513966937", "1188942192", "483437370", "483448923", "4911962991",
  "130516018594923", "18406573371", "14122651741", "6014261993", "11520996670", "11520882762",
  "11436779516", "11435586663", "7734053495", "7734053426", "7733960981", "10723407389",
  "10723406299", "10723365457", "10137941941", "11036884234", "9619665977", "12978095818",
  "4155801252", "4031889928", "4805639000", "6035047409", "6035067836", "6031280882",
  "86292495586194", "3560564077", "9886659671", "6276641225", "10709791437", "18274452449",
  "130188194486745", "10734896206", "1316045217", "5554236805", "6031094682", "6282522798",
  "6031094678", "6031094677", "6031082527", "80999662900595", "117788349049947", "7733717447",
  "7733658504", "6034818372", "14768967526", "107372407704319", "92661965333918", "10709790948",
  "139785960036434", "126987373762224", "72824869889812", "103682857544461", "82522249020124",
}) do
  seen["rbxassetid://" .. value] = true
end

for _, value2 in ipairs({
  "rbxasset://velocity_assets", "rbxasset://wave", "rbxasset://wave_assets",
  "rbxasset://wavett",
}) do
  seen[value2] = true
end

local v17 = { EncodingService = true, MessagingService = true, UGCValidationService = true }
local v18 = game

local function f3(p3)
  if setreadonly then
    setreadonly(p3, false)
  elseif make_writeable then
    make_writeable(p3)
  end
end

local contentProvider = v18:GetService("ContentProvider")

local function findFirstChild(p4)
  if p4 == nil then
    return false
  end

  if p4 == localPlayer then
    return true
  end

  local character = localPlayer.Character

  if character and p4 == character then
    return true
  end

  local map = workspace:FindFirstChild("Map")

  if map and p4 == map then
    return true
  end

  return false
end

local function f4()
  return {
    Connect = function() return { Disconnect = function() end, Connected = true } end,
    Wait = function() end,
    Once = function() end,
  }
end

local function f5(p5)
  if setreadonly then
    setreadonly(p5, true)
  elseif make_readonly then
    make_readonly(p5)
  end
end

local function f6(key2, fn)
  local function f7()
    local rawmetatable = getrawmetatable(game)
    f3(rawmetatable)
    rawmetatable[key2] = newcclosure(fn(rawmetatable[key2]))
    f5(rawmetatable)
  end

  if pcall(f7) then
    return true
  end

  local v21

  if hookmetamethod then
    v21 = nil
    return (pcall(function()
      v21 = hookmetamethod(game, key2, newcclosure(fn(function(...) return v21(...) end)))
    end))
  end

  return false
end

f6("__namecall", function(fn2)
  return function(p6, ...)
    local v22 = { ... }
    local kind = getnamecallmethod and getnamecallmethod() or ""

    if not checkcaller() then
      if kind == "FireServer" then
        if v13.Enabled and v13.Resolve and p6 == v13.FireRemote then
          local old = v22[3]
          local v23 = v22[2]
          local v24 = v22[1]

          if typeof(v23) == "Vector3" and typeof(old) == "Vector3" then
            local v25 = v13.Resolve(v23)

            if v25 then
              v13.Pending = {
                Origin = v23,
                Old = old,
                New = v25,
                Time = os.clock(),
              }

              if setnamecallmethod then
                setnamecallmethod(kind)
              end

              return fn2(p6, v24, v23, v25)
            end
          end
        end

        local v26 = tostring(v22[1] or "")
        local text2 = tostring(select(2, unpack(v22)) or "")

        if v26 == "SaveSettings" and text2:sub(1, 1) == "{" then
          return
        end
      elseif kind == "GetRealPhysicsFPS" then
        local v27 = fn2(p6, unpack(v22))

        if type(v27) == "number" and v27 > 70 then
          return 60
        end

        return v27
      elseif kind == "GetAssetFetchStatus" then
        local v28 = v22[1]

        if type(v28) == "table" then
          error("blocked")
        end

        if seen[v28] then
          return Enum.AssetFetchStatus.None
        end
      elseif kind == "GetAssetFetchStatusChangedSignal" then
        return f4()
      elseif kind == "FindService" then
        if v17[v22[1]] then
          return nil
        end
      elseif kind == "Destroy" or kind == "Remove" or kind == "ClearAllChildren" then
        if findFirstChild(p6) then
          return
        end
      elseif kind == "Kick" then
        if p6 == localPlayer then
          return
        end
      end
    end

    return fn2(p6, unpack(v22))
  end
end)
f6("__newindex", function(fn3)
  return function(p7, p8, p9)
    if p8 == "Parent" and p9 == nil and not checkcaller() then
      if findFirstChild(p7) then
        return
      end
    end

    return fn3(p7, p8, p9)
  end
end)

pcall(function()
  local connect = game.Changed:Connect(function() end)
  local rawmetatable2 = getrawmetatable(connect)
  connect:Disconnect()
  f3(rawmetatable2)
  local index2 = rawmetatable2.__index
  rawmetatable2.__index = newcclosure(function(p10, key3)
    local v29

    if type(index2) == "function" then
      v29 = index2(p10, key3)
    else
      v29 = index2[key3]
    end

    if v29 == nil and type(key3) == "string" and key3:sub(1, 9) == "Connected" then
      return true
    end

    return v29
  end)
  f5(rawmetatable2)
end)

if hookfunction then
  pcall(function()
    local getAssetFetchStatus = contentProvider.GetAssetFetchStatus
    local v31
    v31 = hookfunction(getAssetFetchStatus, newcclosure(function(p11, key4)
      if type(key4) == "table" then
        error("blocked")
      end

      if seen[key4] then
        return Enum.AssetFetchStatus.None
      end

      return v31(p11, key4)
    end))
  end)
  pcall(function()
    hookfunction(
      contentProvider.GetAssetFetchStatusChangedSignal, newcclosure(function() return f4() end)
    )
  end)
  pcall(function()
    local getRealPhysicsFPS = workspace.GetRealPhysicsFPS
    local v33
    v33 = hookfunction(getRealPhysicsFPS, newcclosure(function(p12)
      local v34 = v33(p12)

      if v34 and v34 > 70 then
        return 60
      end

      return v34
    end))
  end)
  pcall(function()
    local v35
    v35 = hookfunction(game.FindService, newcclosure(function(p13, key5)
      if v17[key5] then
        return nil
      end

      return v35(p13, key5)
    end))
  end)
end

local function f8(child)
  if not child:IsA("LocalScript") then
    return false
  end

  if child.Name == "CharacterCleanup" then
    return true
  end

  return false
end

local function waitForChild3()
  local playerScripts = localPlayer:WaitForChild("PlayerScripts")
  local v37, v38 = playerScripts:GetChildren()

  for _, value3 in next, v37, v38 do
    if f8(value3) then
      value3.Disabled = true
      value3:Destroy()
    end
  end

  playerScripts.ChildAdded:Connect(function(child2)
    task.defer(function()
      if f8(child2) then
        child2.Disabled = true
        child2:Destroy()
      end
    end)
  end)
end

waitForChild3()

task.wait(4)
local ok2, result = pcall(function() return identifyexecutor() end)

if ok2 and result then
  local lower = string.lower(result)

  if string.find(lower, "xeno") then
    players.LocalPlayer.Kick(players.LocalPlayer, "检测到 Xeno 执行器 (" .. result
      .. ")。请勿使用执行器进入游戏。")
  end
end

local rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

-- 黑曜石主题：深火山玻璃黑底色 + 紫罗兰光泽点缀
local obsidianTheme = {
  TextColor = Color3.fromRGB(235, 235, 245),

  Background = Color3.fromRGB(10, 10, 14),
  Topbar = Color3.fromRGB(16, 16, 22),
  Shadow = Color3.fromRGB(4, 4, 6),

  NotificationBackground = Color3.fromRGB(14, 14, 20),
  NotificationActionsBackground = Color3.fromRGB(36, 33, 52),

  TabBackground = Color3.fromRGB(18, 18, 26),
  TabStroke = Color3.fromRGB(40, 38, 56),
  TabBackgroundSelected = Color3.fromRGB(30, 28, 44),
  TabTextColor = Color3.fromRGB(205, 205, 220),
  SelectedTabTextColor = Color3.fromRGB(255, 255, 255),

  ElementBackground = Color3.fromRGB(16, 16, 24),
  ElementBackgroundHover = Color3.fromRGB(24, 23, 34),
  SecondaryElementBackground = Color3.fromRGB(12, 12, 18),
  ElementStroke = Color3.fromRGB(44, 42, 62),
  SecondaryElementStroke = Color3.fromRGB(34, 33, 48),

  SliderBackground = Color3.fromRGB(44, 40, 70),
  SliderProgress = Color3.fromRGB(124, 104, 238),
  SliderStroke = Color3.fromRGB(146, 126, 255),

  ToggleBackground = Color3.fromRGB(18, 18, 26),
  ToggleEnabled = Color3.fromRGB(124, 104, 238),
  ToggleDisabled = Color3.fromRGB(56, 56, 68),
  ToggleEnabledStroke = Color3.fromRGB(152, 130, 255),
  ToggleDisabledStroke = Color3.fromRGB(64, 64, 76),
  ToggleEnabledOuterStroke = Color3.fromRGB(88, 72, 200),
  ToggleDisabledOuterStroke = Color3.fromRGB(48, 48, 60),

  DropdownSelected = Color3.fromRGB(34, 31, 52),
  DropdownUnselected = Color3.fromRGB(18, 18, 26),

  InputBackground = Color3.fromRGB(13, 13, 19),
  InputStroke = Color3.fromRGB(44, 42, 62),
  PlaceholderColor = Color3.fromRGB(150, 150, 170),
}

local window = rayfield:CreateWindow({
  Name = "YZ HUB",
  Icon = 77434646025119,
  LoadingTitle = "YZ HUB",
  LoadingSubtitle = "黑曜石主题",
  Theme = obsidianTheme,
  DisableRayfieldPrompts = true,
  DisableBuildWarnings = true,
  ConfigurationSaving = {
    Enabled = true,
    FolderName = "StreetLifeConfig",
    FileName = "StreetLife",
  },
  KeySystem = false,
})
local mainTab = window:CreateTab("主页", "home")
local visualTab = window:CreateTab("视觉", "eye")
local combatTab = window:CreateTab("战斗", "crosshair")
local gunModsTab = window:CreateTab("武器修改", "wrench")
local playerTab = window:CreateTab("玩家", "user")
local shopTab = window:CreateTab("商店", "shopping-cart")
local miscTab = window:CreateTab("杂项", "settings")
local player = {
  Box = false,
  BoxGradient = false,
  Glow = false,
  GlowGradient = false,
  GlowColor = Color3.fromRGB(255, 80, 180),
  GlowTransparency = 0.4,
  HealthBar = false,
  HealthBarGradient = false,
  HealthText = false,
  HealthTextGradient = false,
  Name = false,
  DisplayName = false,
  NameGradient = false,
  Avatar = false,
  Weapon = false,
  WeaponGradient = false,
  Backpack = false,
  BackpackGradient = false,
  Distance = false,
  DistanceGradient = false,
  GradientColor1 = Color3.fromRGB(255, 255, 255),
  GradientColor2 = Color3.fromRGB(255, 80, 180),
}
local v39 = {
  Enabled = false,
  ShowFov = false,
  FovColor = Color3.fromRGB(255, 255, 255),
  FovSize = 200,
  FovOrigin = "鼠标位置",
  TargetDot = false,
  TargetHighlight = false,
  FovSnapline = false,
  Wallcheck = false,
  Friendcheck = false,
}
local v40 = { Enabled = false, Color = Color3.fromRGB(255, 80, 180), Duration = 3 }
local v41 = {
  ["Scar-17"] = 10000,
  ["AKS-74U"] = 8500,
  BinaryG17 = 7000,
  ["TSR-15"] = 8000,
  MP5 = 7500,
  Vector = 7000,
  ARPistol = 5000,
  HoneyBadger = 5500,
  ["AK-47"] = 6500,
  Draco = 5200,
  AUG = 5000,
  GlockSwitch = 5400,
  UMP = 4800,
  Glock19X = 5000,
  Shotgun = 5000,
  Glock17 = 1200,
  Mac = 3000,
  ["Tec-9"] = 3500,
  Ruger = 800,
  Makarov = 1000,
}
local v42 = {
  ["Shotgun Ammo"] = 100,
  ["SMG Ammo"] = 100,
  ["Rifle Ammo"] = 100,
  ["Pistol Ammo"] = 50,
}
local value4 = false
local count3 = 0
local selectGun = "Glock17"
local selectAmmo = "Pistol Ammo"
local withdrawAmount = 250000
local depositAmount = 50000
local selectPlayer = ""
local amount = 1000
local getService = game.GetService
local service = getService(game, "Players")

local function f9(p14)
  if type(p14) == "table" then
    return p14[1]
  end

  return p14
end

local function getPlayers()
  local list = {}

  for _, value5 in ipairs(service:GetPlayers()) do
    if value5 ~= service.LocalPlayer then
      table.insert(list, value5.Name)
    end
  end

  if #list == 0 then
    table.insert(list, "无玩家")
  end

  return list
end

visualTab:CreateSection("ESP 开关")
visualTab:CreateToggle({
  Name = "方框 ESP",
  CurrentValue = false,
  Flag = "ESPBox",
  Callback = function(value6) player.Box = value6 end,
})
visualTab:CreateToggle({
  Name = "方框渐变",
  CurrentValue = false,
  Flag = "ESPBoxGradient",
  Callback = function(value7) player.BoxGradient = value7 end,
})
visualTab:CreateToggle({
  Name = "发光",
  CurrentValue = false,
  Flag = "ESPGlow",
  Callback = function(value8) player.Glow = value8 end,
})
visualTab:CreateToggle({
  Name = "发光渐变",
  CurrentValue = false,
  Flag = "ESPGlowGradient",
  Callback = function(value9) player.GlowGradient = value9 end,
})
visualTab:CreateToggle({
  Name = "血条",
  CurrentValue = false,
  Flag = "ESPHealthBar",
  Callback = function(value10) player.HealthBar = value10 end,
})
visualTab:CreateToggle({
  Name = "血条渐变",
  CurrentValue = false,
  Flag = "ESPHealthBarGradient",
  Callback = function(value11) player.HealthBarGradient = value11 end,
})
visualTab:CreateToggle({
  Name = "血量数字",
  CurrentValue = false,
  Flag = "ESPHealthText",
  Callback = function(value12) player.HealthText = value12 end,
})
visualTab:CreateToggle({
  Name = "血量数字渐变",
  CurrentValue = false,
  Flag = "ESPHealthTextGradient",
  Callback = function(value13) player.HealthTextGradient = value13 end,
})
visualTab:CreateToggle({
  Name = "玩家名字",
  CurrentValue = false,
  Flag = "ESPName",
  Callback = function(value14) player.Name = value14 end,
})
visualTab:CreateToggle({
  Name = "显示名称",
  CurrentValue = false,
  Flag = "ESPDisplayName",
  Callback = function(value15) player.DisplayName = value15 end,
})
visualTab:CreateToggle({
  Name = "名字渐变",
  CurrentValue = false,
  Flag = "ESPNameGradient",
  Callback = function(value16) player.NameGradient = value16 end,
})
visualTab:CreateSection("ESP 样式与颜色")
visualTab:CreateToggle({
  Name = "头像",
  CurrentValue = false,
  Flag = "ESPAvatar",
  Callback = function(value17) player.Avatar = value17 end,
})
visualTab:CreateToggle({
  Name = "手持武器",
  CurrentValue = false,
  Flag = "ESPWeapon",
  Callback = function(value18) player.Weapon = value18 end,
})
visualTab:CreateToggle({
  Name = "武器渐变",
  CurrentValue = false,
  Flag = "ESPWeaponGradient",
  Callback = function(value19) player.WeaponGradient = value19 end,
})
visualTab:CreateToggle({
  Name = "背包物品",
  CurrentValue = false,
  Flag = "ESPBackpack",
  Callback = function(value20) player.Backpack = value20 end,
})
visualTab:CreateToggle({
  Name = "背包渐变",
  CurrentValue = false,
  Flag = "ESPBackpackGradient",
  Callback = function(value21) player.BackpackGradient = value21 end,
})
visualTab:CreateToggle({
  Name = "距离",
  CurrentValue = false,
  Flag = "ESPDistance",
  Callback = function(value22) player.Distance = value22 end,
})
visualTab:CreateToggle({
  Name = "距离渐变",
  CurrentValue = false,
  Flag = "ESPDistanceGradient",
  Callback = function(value23) player.DistanceGradient = value23 end,
})

local color = Color3.fromRGB(255, 80, 180)
visualTab:CreateColorPicker({
  Name = "发光颜色",
  Color = color,
  Flag = "ESPGlowColor",
  Callback = function(value24) player.GlowColor = value24 end,
})
local color2 = Color3.fromRGB(255, 255, 255)
visualTab:CreateColorPicker({
  Name = "渐变颜色 1",
  Color = color2,
  Flag = "ESPGradientColor1",
  Callback = function(value25) player.GradientColor1 = value25 end,
})
local color3 = Color3.fromRGB(255, 80, 180)

visualTab:CreateColorPicker({
  Name = "渐变颜色 2",
  Color = color3,
  Flag = "ESPGradientColor2",
  Callback = function(value26) player.GradientColor2 = value26 end,
})
visualTab:CreateSection("子弹轨迹")
visualTab:CreateToggle({
  Name = "启用子弹轨迹",
  CurrentValue = false,
  Flag = "VisualTracerEnabled",
  Callback = function(value27) v40.Enabled = value27 end,
})

local color4 = Color3.fromRGB(255, 80, 180)

visualTab:CreateColorPicker({
  Name = "轨迹颜色",
  Color = color4,
  Flag = "VisualTracerColor",
  Callback = function(value28) v40.Color = value28 end,
})
visualTab:CreateSlider({
  Name = "轨迹显示时长",
  Range = { 1, 10 },
  Increment = 1,
  Suffix = "秒",
  CurrentValue = 3,
  Flag = "VisualTracerDuration",
  Callback = function(value29) v40.Duration = value29 end,
})

combatTab:CreateSection("静默瞄准")
combatTab:CreateToggle({
  Name = "启用静默瞄准",
  CurrentValue = false,
  Flag = "CombatEnabled",
  Callback = function(value30)
    v39.Enabled = value30
    v13.Enabled = value30
  end,
})
combatTab:CreateToggle({
  Name = "显示 FOV",
  CurrentValue = false,
  Flag = "CombatShowFov",
  Callback = function(value31) v39.ShowFov = value31 end,
})
combatTab:CreateSlider({
  Name = "FOV 大小",
  Range = { 50, 800 },
  Increment = 5,
  Suffix = "px",
  CurrentValue = 200,
  Flag = "CombatFovSize",
  Callback = function(value32) v39.FovSize = value32 end,
})
combatTab:CreateDropdown({
  Name = "FOV 圆心",
  Options = { "鼠标位置", "屏幕中心" },
  CurrentOption = { "鼠标位置" },
  MultipleOptions = false,
  Flag = "CombatFovOrigin",
  Callback = function(value33) v39.FovOrigin = f9(value33) end,
})

local color5 = Color3.fromRGB(255, 255, 255)

combatTab:CreateColorPicker({
  Name = "FOV 颜色",
  Color = color5,
  Flag = "CombatFovColor",
  Callback = function(value34) v39.FovColor = value34 end,
})
combatTab:CreateSection("目标显示与检测")
combatTab:CreateToggle({
  Name = "目标红点",
  CurrentValue = false,
  Flag = "CombatTargetDot",
  Callback = function(value35) v39.TargetDot = value35 end,
})
combatTab:CreateToggle({
  Name = "目标高亮",
  CurrentValue = false,
  Flag = "CombatTargetHighlight",
  Callback = function(value36) v39.TargetHighlight = value36 end,
})
combatTab:CreateToggle({
  Name = "FOV 连线",
  CurrentValue = false,
  Flag = "CombatFovSnapline",
  Callback = function(value37) v39.FovSnapline = value37 end,
})
combatTab:CreateToggle({
  Name = "墙壁检测",
  CurrentValue = false,
  Flag = "CombatWallcheck",
  Callback = function(value38) v39.Wallcheck = value38 end,
})
combatTab:CreateToggle({
  Name = "好友过滤",
  CurrentValue = false,
  Flag = "CombatFriendcheck",
  Callback = function(value39) v39.Friendcheck = value39 end,
})

local function findFirstChild2(selectGun2)
  local backpack = localPlayer:FindFirstChildOfClass("Backpack")

  if backpack and backpack:FindFirstChild(selectGun2) then
    return true
  end

  local character2 = localPlayer.Character
  return character2 ~= nil and character2:FindFirstChild(selectGun2) ~= nil
end

local function findFirstChild3(p15, p16)
  local remotes = replicatedStorage:FindFirstChild("Remotes")
  local gunBuy = remotes and remotes:FindFirstChild("GunBuy")

  if gunBuy and p16 then
    gunBuy:FireServer(p15, p16)
    return true
  end

  return false
end

shopTab:CreateSection("武器购买")
shopTab:CreateDropdown({
  Name = "选择武器",
  Options = {
    "Scar-17", "AKS-74U", "BinaryG17", "TSR-15", "MP5", "Vector", "ARPistol", "HoneyBadger",
    "AK-47", "Draco", "AUG", "GlockSwitch", "UMP", "Glock19X", "Shotgun", "Glock17", "Mac",
    "Tec-9", "Ruger", "Makarov",
  },
  CurrentOption = { "Glock17" },
  MultipleOptions = false,
  Flag = "ShopGunSelect",
  Callback = function(value40) selectGun = f9(value40) end,
})
shopTab:CreateButton({
  Name = "购买所选武器",
  Callback = function() pcall(function() findFirstChild3(selectGun, v41[selectGun]) end) end,
})

local toggle = shopTab:CreateToggle({
  Name = "自动购买所选武器",
  CurrentValue = false,
  Flag = "ShopAutoBuyGun",
  Callback = function(value41)
    value4 = value41
    count3 = 0
  end,
})

shopTab:CreateSection("弹药购买")
shopTab:CreateDropdown({
  Name = "选择弹药",
  Options = { "Shotgun Ammo", "SMG Ammo", "Rifle Ammo", "Pistol Ammo" },
  CurrentOption = { "Pistol Ammo" },
  MultipleOptions = false,
  Flag = "ShopAmmoSelect",
  Callback = function(value42) selectAmmo = f9(value42) end,
})
shopTab:CreateButton({
  Name = "购买所选弹药",
  Callback = function() pcall(function() findFirstChild3(selectAmmo, v42[selectAmmo]) end) end,
})

task.spawn(function()
  while true do
    if value4 then
      pcall(function()
        if not findFirstChild2(selectGun) then
          if count3 >= 5 then
            value4 = false
            toggle:Set(false)
            local selectGun3 = selectGun
            rayfield:Notify({
              Title = "自动购买",
              Content = "连续 5 次未收到 " .. selectGun3 .. "，已自动停止",
              Duration = 5,
            })
          else
            count3 = count3 + 1
            findFirstChild3(selectGun, v41[selectGun])
          end
        end
      end)
    end

    task.wait(3)
  end
end)

miscTab:CreateSection("ATM 银行")
miscTab:CreateInput({
  Name = "取款金额",
  CurrentValue = "250000",
  PlaceholderText = "例如 250000",
  RemoveTextAfterFocusLost = false,
  Flag = "AtmWithdrawAmount",
  Callback = function(value43)
    local v43 = tonumber(value43)

    if v43 then
      withdrawAmount = v43
    end
  end,
})
miscTab:CreateButton({
  Name = "取款",
  Callback = function()
    pcall(function()
      local remotes2 = replicatedStorage:FindFirstChild("Remotes")
      local atm = remotes2 and remotes2:FindFirstChild("ATM")

      if atm then
        atm:FireServer("Withdraw", withdrawAmount)
      end
    end)
  end,
})
miscTab:CreateInput({
  Name = "存款金额",
  CurrentValue = "50000",
  PlaceholderText = "例如 50000",
  RemoveTextAfterFocusLost = false,
  Flag = "AtmDepositAmountInput",
  Callback = function(value44)
    local v44 = tonumber(value44)

    if v44 then
      depositAmount = v44
    end
  end,
})
miscTab:CreateButton({
  Name = "存款",
  Callback = function()
    pcall(function()
      local remotes3 = replicatedStorage:FindFirstChild("Remotes")
      local atm2 = remotes3 and remotes3:FindFirstChild("ATM")

      if atm2 then
        atm2:FireServer("Deposit", depositAmount)
      end
    end)
  end,
})
miscTab:CreateSection("服务器")
miscTab:CreateButton({
  Name = "切换服务器",
  Callback = function()
    pcall(function()
      for _, value45 in ipairs(httpService:JSONDecode(game:HttpGet(
        "https://games.roblox.com/v1/games/"
        .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
      )).data) do
        if value45.playing < value45.maxPlayers and value45.id ~= game.JobId then
          teleportService:TeleportToPlaceInstance(game.PlaceId, value45.id)
          break
        end
      end
    end)
  end,
})
miscTab:CreateButton({
  Name = "重进服务器",
  Callback = function()
    pcall(function() teleportService:Teleport(game.PlaceId, service.LocalPlayer) end)
  end,
})
miscTab:CreateSection("转账汇款")

local selectPlayerDropdown = miscTab:CreateDropdown({
  Name = "选择玩家",
  Options = getPlayers(),
  CurrentOption = {},
  MultipleOptions = false,
  Flag = "MiscSelectPlayer",
  Callback = function(value46) selectPlayer = f9(value46) or "" end,
})

local function f10()
  pcall(function() selectPlayerDropdown:Refresh(getPlayers()) end)
end

service.PlayerAdded:Connect(function() task.delay(0.5, f10) end)
service.PlayerRemoving:Connect(function() task.delay(0.5, f10) end)

miscTab:CreateInput({
  Name = "转账金额",
  CurrentValue = "1000",
  PlaceholderText = "例如 1000",
  RemoveTextAfterFocusLost = false,
  Flag = "MiscSendAmount",
  Callback = function(value47)
    local v45 = tonumber(value47)

    if v45 then
      amount = v45
    end
  end,
})
miscTab:CreateButton({
  Name = "发送转账",
  Callback = function()
    pcall(function()
      local findFirstChild4 = service:FindFirstChild(selectPlayer)

      if findFirstChild4 then
        local remotes4 = replicatedStorage:FindFirstChild("Remotes")
        local phone = remotes4 and remotes4:FindFirstChild("Phone")

        if phone then
          phone:FireServer("SendMoney", findFirstChild4, amount)
        end
      end
    end)
  end,
})

local currentCamera = workspace.CurrentCamera
local ok3, result2 = pcall(function()
  return loadstring(
    game:HttpGet("https://raw.githubusercontent.com/Ali-lov3/Custom-Tween/refs/heads/main/CustomTweenSystem.luau")
  )()
end)
local new = ok3 and type(result2) == "table" and result2.new
local v46

if new then
  v46 = result2
else
  v46 = {
    new = function(p17, p18, p19, p20)
      local new2 = TweenInfo.new
      local easingStyle = Enum.EasingStyle
      local linear = easingStyle.Linear
      local easingDirection = Enum.EasingDirection
      local create = tweenService:Create(p17, new2(p18, linear, easingDirection.Out), p19)

      return (setmetatable({
        Play = function(p21) create:Play() end,
        Cancel = function(p22) create:Cancel() end,
      }, {
        __index = function(_, key6)
          if key6 == "PlaybackState" then
            return create.PlaybackState
          end

          return nil
        end,
      }))
    end,
  }
end

local localPlayer2 = service.LocalPlayer
local tweenSpeed = 35
local value48 = false
local v53 = "正常"
local value49 = false
local v54 = "正常"
local value50 = false
local v55 = 50000
local v56 = 0
local v57 = 0
local total = 0
local v58 = 0
local count4 = 0
local flag = false
local vector = Vector3.new(205.29685974121, 52.389934539795, 339.01358032227)
local vector2 = Vector3.new(157.49252319336, 53.042175292969, 261.87377929688)
local list2 = {
  Vector3.new(166.37951660156, 53.042163848877, 273.50561523438),
  Vector3.new(130.12022399902, 66.790840148926, 271.17868041992),
}

mainTab:CreateSection("刷钱任务")
local f11

mainTab:CreateToggle({
  Name = "启用搬箱任务",
  CurrentValue = false,
  Flag = "FarmBoxFarm",
  Callback = function(value51)
    value48 = value51

    if f11 then
      f11()
    end
  end,
})
mainTab:CreateDropdown({
  Name = "搬箱方式",
  Options = { "正常", "快速" },
  CurrentOption = { "正常" },
  MultipleOptions = false,
  Flag = "FarmBoxMethod",
  Callback = function(value52) v53 = f9(value52) end,
})
mainTab:CreateToggle({
  Name = "启用清洁任务",
  CurrentValue = false,
  Flag = "FarmCleanFarm",
  Callback = function(value53)
    value49 = value53

    if f11 then
      f11()
    end
  end,
})
mainTab:CreateDropdown({
  Name = "清洁方式",
  Options = { "正常", "快速" },
  CurrentOption = { "正常" },
  MultipleOptions = false,
  Flag = "FarmCleanMethod",
  Callback = function(value54) v54 = f9(value54) end,
})
mainTab:CreateSlider({
  Name = "移动速度",
  Range = { 1, 35 },
  Increment = 1,
  Suffix = "",
  CurrentValue = 35,
  Flag = "FarmSpeed",
  Callback = function(value55) tweenSpeed = value55 end,
})
mainTab:CreateToggle({
  Name = "启用自动存款",
  CurrentValue = false,
  Flag = "FarmAutoDeposit",
  Callback = function(value56) value50 = value56 end,
})
mainTab:CreateInput({
  Name = "存款目标金额",
  CurrentValue = "",
  PlaceholderText = "例如 50000",
  RemoveTextAfterFocusLost = false,
  Flag = "FarmDepositAmount",
  Callback = function(value57)
    local v59 = tonumber(value57)

    if v59 then
      v55 = v59
    end
  end,
})
mainTab:CreateSection("刷钱信息")

local statusIdleLabel = mainTab:CreateLabel("状态 - 待机")
local label = mainTab:CreateLabel("起始资金 - 0")
local label2 = mainTab:CreateLabel("当前资金 - 0")
local label3 = mainTab:CreateLabel("已赚取资金 - 0")
local label4 = mainTab:CreateLabel("已用时间 - 00-00-00")

local boxESP = Instance.new("ScreenGui")
boxESP.Name = "BoxESP"
boxESP.ResetOnSpawn = false
boxESP.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
boxESP.IgnoreGuiInset = true
boxESP.Parent = gethui and gethui() or coreGui

local folder = Instance.new("Folder")
folder.Parent = boxESP

local silentAimFOV = Instance.new("ScreenGui")
silentAimFOV.Name = "SilentAimFOV"
silentAimFOV.ResetOnSpawn = false
silentAimFOV.IgnoreGuiInset = true
silentAimFOV.Parent = gethui and gethui() or coreGui

local circle = Drawing.new("Circle")
circle.Filled = false
circle.NumSides = 64
circle.Thickness = 1.2
circle.Transparency = 1
circle.Color = v39.FovColor
circle.Visible = false

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(8, 8)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
frame.BorderSizePixel = 0
frame.Visible = false
frame.ZIndex = 2
frame.Parent = silentAimFOV

Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)

local line = Drawing.new("Line")
line.Thickness = 1.2
line.Transparency = 1
line.Color = v39.FovColor
line.Visible = false

local highlight = Instance.new("Highlight")
highlight.FillTransparency = 0.5
highlight.OutlineTransparency = 0
highlight.FillColor = Color3.fromRGB(255, 80, 180)
highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
highlight.Parent = nil

local function f12(head, character3)
  if not v39.Wallcheck then
    return true
  end

  local position = currentCamera.CFrame.Position
  local v60 = head.Position - position

  local raycastParams = RaycastParams.new()
  raycastParams.FilterType = Enum.RaycastFilterType.Exclude

  local filterDescendantsInstances = { localPlayer2.Character }

  if character3 then
    table.insert(filterDescendantsInstances, character3)
  end

  raycastParams.FilterDescendantsInstances = filterDescendantsInstances
  raycastParams.IgnoreWater = true

  local raycast = workspace:Raycast(position, v60, raycastParams)

  if not raycast then
    return true
  end

  return raycast.Instance.IsDescendantOf(raycast.Instance, character3)
end

local live2 = {}

local function f13(p23)
  if p23 == localPlayer2 then
    return false
  end

  if v39.Friendcheck then
    local ok4, result3 = pcall(function() return localPlayer2:IsFriendsWith(p23.UserId) end)

    if ok4 and result3 then
      return false
    end
  end

  return true
end

local function getPlayers2()
  local getMouseLocation

  if v39.FovOrigin == "鼠标位置" then
    getMouseLocation = userInputService:GetMouseLocation()
  else
    getMouseLocation = Vector2.new(
      currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2
    )
  end

  local fovSize = v39.FovSize
  local head2, vector3, character4

  for _, value58 in ipairs(service:GetPlayers()) do
    if f13(value58) and value58.Character then
      local character5 = value58.Character
      local head3 = character5:FindFirstChild("Head")
      local humanoid = character5:FindFirstChildWhichIsA("Humanoid")

      if head3 and humanoid and humanoid.Health > 0 then
        local screenPoint, onScreen = currentCamera:WorldToViewportPoint(head3.Position)

        if onScreen then
          local magnitude = (Vector2.new(screenPoint.X, screenPoint.Y)
            - getMouseLocation).Magnitude

          if magnitude < fovSize then
            if f12(head3, character5) then
              fovSize = magnitude
              head2 = head3
              vector3 = Vector2.new(screenPoint.X, screenPoint.Y)
              character4 = character5
            end
          end
        end
      end
    end
  end

  return head2, vector3, character4, getMouseLocation
end

function v13.Resolve(p24)
  local v61 = getPlayers2()

  if not v61 then
    return nil
  end

  local v62 = v61.Position - p24

  if v62.Magnitude < 0.001 then
    return nil
  end

  return v62.Unit
end

local function makeTextLabel(player2)
  local frame2 = Instance.new("Frame")
  frame2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
  frame2.BackgroundTransparency = 1
  frame2.BorderSizePixel = 0
  frame2.Visible = false
  frame2.Parent = folder

  local glow = Instance.new("ImageLabel")
  glow.Name = "Glow"
  glow.BackgroundTransparency = 1
  glow.Position = UDim2.new(0, -15, 0, -15)
  glow.Size = UDim2.new(1, 30, 1, 30)
  glow.Image = "rbxassetid://5028857084"
  glow.ScaleType = Enum.ScaleType.Slice
  glow.SliceCenter = Rect.new(24, 24, 276, 276)
  glow.ImageColor3 = Color3.fromRGB(255, 255, 255)
  glow.ImageTransparency = player.GlowTransparency
  glow.ZIndex = 0
  glow.Parent = frame2


  local glowGradient = Instance.new("UIGradient")
  glowGradient.Name = "GlowGradient"
  glowGradient.Parent = glow

  local boxStroke = Instance.new("UIStroke")
  boxStroke.Name = "BoxStroke"
  boxStroke.Color = Color3.fromRGB(255, 255, 255)
  boxStroke.Thickness = 1
  boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
  boxStroke.Parent = frame2

  local strokeGradient = Instance.new("UIGradient")
  strokeGradient.Name = "StrokeGradient"
  strokeGradient.Parent = boxStroke

  local fill = Instance.new("Frame")
  fill.Name = "Fill"
  fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
  fill.BackgroundTransparency = 0.65
  fill.BorderSizePixel = 0
  fill.Size = UDim2.fromScale(1, 1)
  fill.Position = UDim2.fromScale(0, 0)
  fill.Parent = frame2

  local fillGradient = Instance.new("UIGradient")
  fillGradient.Name = "FillGradient"
  fillGradient.Rotation = 90
  fillGradient.Parent = fill

  local healthBarBg = Instance.new("Frame")
  healthBarBg.Name = "HealthBarBg"
  healthBarBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
  healthBarBg.BackgroundTransparency = 0.4
  healthBarBg.BorderSizePixel = 0
  healthBarBg.Size = UDim2.new(0, 2, 1, 0)
  healthBarBg.Position = UDim2.new(0, -5, 0, 0)
  healthBarBg.Parent = frame2

  local healthBar = Instance.new("Frame")
  healthBar.Name = "HealthBar"
  healthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
  healthBar.BorderSizePixel = 0
  healthBar.Size = UDim2.fromScale(1, 1)
  healthBar.Position = UDim2.fromScale(0, 0)
  healthBar.Parent = healthBarBg

  local healthBarGradient = Instance.new("UIGradient")
  healthBarGradient.Name = "HealthBarGradient"
  healthBarGradient.Rotation = 90
  healthBarGradient.Parent = healthBar

  local healthText = Instance.new("TextLabel")
  healthText.Name = "HealthText"
  healthText.BackgroundTransparency = 1
  healthText.Size = UDim2.new(0, 52, 0, 12)
  healthText.Position = UDim2.new(0, -59, 0, -2)
  healthText.Font = Enum.Font.SourceSansBold
  healthText.TextSize = 11
  healthText.TextColor3 = Color3.fromRGB(255, 255, 255)
  healthText.TextXAlignment = Enum.TextXAlignment.Right
  healthText.Parent = frame2

  local healthTextGradient = Instance.new("UIGradient")
  healthTextGradient.Name = "HealthTextGradient"
  healthTextGradient.Parent = healthText

  local uiStroke = Instance.new("UIStroke")
  uiStroke.Thickness = 1
  uiStroke.Color = Color3.fromRGB(0, 0, 0)
  uiStroke.Parent = healthText

  local nameText = Instance.new("TextLabel")
  nameText.Name = "NameText"
  nameText.BackgroundTransparency = 1
  nameText.Size = UDim2.new(1, 0, 0, 14)
  nameText.Position = UDim2.new(0, 0, 0, -16)
  nameText.Font = Enum.Font.SourceSansBold
  nameText.TextSize = 12
  nameText.TextColor3 = Color3.fromRGB(255, 255, 255)
  nameText.TextXAlignment = Enum.TextXAlignment.Center
  nameText.Parent = frame2

  local nameTextGradient = Instance.new("UIGradient")
  nameTextGradient.Name = "NameTextGradient"
  nameTextGradient.Parent = nameText

  local uiStroke2 = Instance.new("UIStroke")
  uiStroke2.Thickness = 1
  uiStroke2.Color = Color3.fromRGB(0, 0, 0)
  uiStroke2.Parent = nameText

  local avatarImage = Instance.new("ImageLabel")
  avatarImage.Name = "AvatarImage"
  avatarImage.BackgroundTransparency = 1
  avatarImage.Size = UDim2.new(0, 25, 0, 25)
  avatarImage.Position = UDim2.new(0.5, -12.5, 0, -43)
  avatarImage.BorderSizePixel = 0
  avatarImage.Parent = frame2

  local weaponText = Instance.new("TextLabel")
  weaponText.Name = "WeaponText"
  weaponText.BackgroundTransparency = 1
  weaponText.Size = UDim2.new(1, 0, 0, 14)
  weaponText.Font = Enum.Font.SourceSansBold
  weaponText.TextSize = 11
  weaponText.TextColor3 = Color3.fromRGB(255, 255, 255)
  weaponText.TextXAlignment = Enum.TextXAlignment.Center
  weaponText.Parent = frame2

  local weaponTextGradient = Instance.new("UIGradient")
  weaponTextGradient.Name = "WeaponTextGradient"
  weaponTextGradient.Parent = weaponText

  local uiStroke3 = Instance.new("UIStroke")
  uiStroke3.Thickness = 1
  uiStroke3.Color = Color3.fromRGB(0, 0, 0)
  uiStroke3.Parent = weaponText

  local distanceText = Instance.new("TextLabel")
  distanceText.Name = "DistanceText"
  distanceText.BackgroundTransparency = 1
  distanceText.Size = UDim2.new(1, 0, 0, 14)
  distanceText.Font = Enum.Font.SourceSansBold
  distanceText.TextSize = 11
  distanceText.TextColor3 = Color3.fromRGB(255, 255, 255)
  distanceText.TextXAlignment = Enum.TextXAlignment.Center
  distanceText.Parent = frame2

  local distanceTextGradient = Instance.new("UIGradient")
  distanceTextGradient.Name = "DistanceTextGradient"
  distanceTextGradient.Parent = distanceText

  local uiStroke4 = Instance.new("UIStroke")
  uiStroke4.Thickness = 1
  uiStroke4.Color = Color3.fromRGB(0, 0, 0)
  uiStroke4.Parent = distanceText

  local backpackText = Instance.new("TextLabel")
  backpackText.Name = "BackpackText"
  backpackText.BackgroundTransparency = 1
  backpackText.Size = UDim2.new(1, 0, 0, 14)
  backpackText.Font = Enum.Font.SourceSans
  backpackText.TextSize = 10
  backpackText.TextColor3 = Color3.fromRGB(255, 255, 255)
  backpackText.TextXAlignment = Enum.TextXAlignment.Center
  backpackText.Parent = frame2

  local backpackTextGradient = Instance.new("UIGradient")
  backpackTextGradient.Name = "BackpackTextGradient"
  backpackTextGradient.Parent = backpackText

  local uiStroke5 = Instance.new("UIStroke")
  uiStroke5.Thickness = 1
  uiStroke5.Color = Color3.fromRGB(0, 0, 0)
  uiStroke5.Parent = backpackText

  task.spawn(function()
    local image, v63 = service:GetUserThumbnailAsync(
      player2.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100
    )

    if v63 and avatarImage then
      avatarImage.Image = image
    end
  end)
  return {
    Box = frame2,
    Glow = glow,
    GlowGradient = glowGradient,
    Stroke = boxStroke,
    StrokeGradient = strokeGradient,
    Fill = fill,
    FillGradient = fillGradient,
    HealthBarBg = healthBarBg,
    HealthBar = healthBar,
    HealthBarGradient = healthBarGradient,
    HealthText = healthText,
    HealthTextGradient = healthTextGradient,
    NameText = nameText,
    NameTextGradient = nameTextGradient,
    AvatarImage = avatarImage,
    WeaponText = weaponText,
    WeaponTextGradient = weaponTextGradient,
    DistanceText = distanceText,
    DistanceTextGradient = distanceTextGradient,
    BackpackText = backpackText,
    BackpackTextGradient = backpackTextGradient,
    Player = player2,
  }
end

local function findFirstChild5(text3)
  local player3 = text3.Player
  local character6 = player3.Character

  if not character6 then
    text3.Box.Visible = false
    return
  end

  local humanoidRootPart = character6:FindFirstChild("HumanoidRootPart")
  local v64 = not humanoidRootPart
  local humanoid2 = character6:FindFirstChildOfClass("Humanoid")

  if v64 or not humanoid2 or humanoid2.Health <= 0 then
    text3.Box.Visible = false
    return
  end

  local screenPoint2, onScreen2 = currentCamera:WorldToViewportPoint(humanoidRootPart.Position)

  if not onScreen2 then
    text3.Box.Visible = false
    return
  end

  local head4 = character6:FindFirstChild("Head")
  local v65 = head4 and head4.Position + Vector3.new(0, 0.5, 0)
    or humanoidRootPart.Position + Vector3.new(0, 3, 0)
  local position2 = humanoidRootPart.Position
  local vector4 = Vector3.new(0, 3.5, 0)
  local worldToViewportPoint = currentCamera:WorldToViewportPoint(v65)
  local worldToViewportPoint2 = currentCamera:WorldToViewportPoint(position2 - vector4)
  local distance = math.abs(worldToViewportPoint.Y - worldToViewportPoint2.Y)
  local v66 = distance * 0.65
  local x = screenPoint2.X
  local y = worldToViewportPoint.Y

  text3.Box.Position = UDim2.fromOffset(x - v66 / 2, y)
  text3.Box.Size = UDim2.fromOffset(v66, distance)

  local colorSequence = ColorSequence.new(player.GradientColor1, player.GradientColor2)

  if player.Glow then
    text3.Glow.Visible = true
    text3.Glow.ImageTransparency = player.GlowTransparency
    text3.GlowGradient.Enabled = player.GlowGradient

    if player.GlowGradient then
      text3.GlowGradient.Color = colorSequence
      text3.Glow.ImageColor3 = Color3.fromRGB(255, 255, 255)
    else
      text3.Glow.ImageColor3 = player.GlowColor
    end
  else
    text3.Glow.Visible = false
  end

  text3.Stroke.Enabled = player.Box
  text3.StrokeGradient.Enabled = player.Box and player.BoxGradient

  if player.BoxGradient then
    text3.StrokeGradient.Color = colorSequence
  end

  text3.Fill.Visible = player.Box
  text3.FillGradient.Enabled = player.Box and player.BoxGradient

  if player.BoxGradient then
    text3.FillGradient.Color = colorSequence
  end

  local clamped = math.clamp(humanoid2.Health, 0, humanoid2.MaxHealth)
  local v67 = clamped / humanoid2.MaxHealth

  if player.HealthBar then
    text3.HealthBarBg.Visible = true
    text3.HealthBar.Size = UDim2.fromScale(1, v67)
    text3.HealthBar.Position = UDim2.fromScale(0, 1 - v67)
    text3.HealthBarGradient.Enabled = player.HealthBarGradient

    if player.HealthBarGradient then
      text3.HealthBarGradient.Color = colorSequence
      text3.HealthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    else
      local healthBar2 = text3.HealthBar
      local color6 = Color3.fromRGB(255, 0, 0)
      healthBar2.BackgroundColor3 = color6:Lerp(Color3.fromRGB(0, 255, 0), v67)
    end
  else
    text3.HealthBarBg.Visible = false
  end

  if player.HealthText then
    text3.HealthText.Visible = true
    text3.HealthText.Text = math.floor(clamped) .. " 血量"
    text3.HealthTextGradient.Enabled = player.HealthTextGradient

    if player.HealthTextGradient then
      text3.HealthTextGradient.Color = colorSequence
      text3.HealthText.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
      local healthText2 = text3.HealthText
      local color7 = Color3.fromRGB(255, 0, 0)
      healthText2.TextColor3 = color7:Lerp(Color3.fromRGB(0, 255, 0), v67)
    end
  else
    text3.HealthText.Visible = false
  end

  local displayName = player.DisplayName or player.Name

  if player.DisplayName and player.Name then
    text3.NameText.Visible = true
    text3.NameText.Text = player3.DisplayName .. " (@" .. player3.Name .. ")"
  elseif player.DisplayName then
    text3.NameText.Visible = true
    text3.NameText.Text = player3.DisplayName
  elseif player.Name then
    text3.NameText.Visible = true
    text3.NameText.Text = "@" .. player3.Name
  else
    text3.NameText.Visible = false
  end

  text3.NameTextGradient.Enabled = player.NameGradient

  if player.NameGradient then
    text3.NameTextGradient.Color = colorSequence
    text3.NameText.TextColor3 = Color3.fromRGB(255, 255, 255)
  else
    text3.NameText.TextColor3 = Color3.fromRGB(255, 255, 255)
  end

  if player.Avatar then
    text3.AvatarImage.Visible = true

    if displayName then
      text3.AvatarImage.Position = UDim2.new(0.5, -12.5, 0, -43)
    else
      text3.AvatarImage.Position = UDim2.new(0.5, -12.5, 0, -27)
    end
  else
    text3.AvatarImage.Visible = false
  end

  local total2 = 2

  if player.Weapon then
    local tool = character6:FindFirstChildOfClass("Tool")

    if tool then
      text3.WeaponText.Visible = true
      text3.WeaponText.Text = tool.Name
      text3.WeaponText.Position = UDim2.new(0, 0, 1, total2)
      text3.WeaponTextGradient.Enabled = player.WeaponGradient

      if player.WeaponGradient then
        text3.WeaponTextGradient.Color = colorSequence
        text3.WeaponText.TextColor3 = Color3.fromRGB(255, 255, 255)
      else
        text3.WeaponText.TextColor3 = Color3.fromRGB(255, 255, 255)
      end

      total2 = total2 + 14
    else
      text3.WeaponText.Visible = false
    end
  else
    text3.WeaponText.Visible = false
  end

  if player.Distance then
    local character7 = localPlayer2.Character
    local humanoidRootPart2 = character7 and character7:FindFirstChild("HumanoidRootPart")
    local rounded = humanoidRootPart2 and math.floor(
      (humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude
    ) or math.floor((humanoidRootPart.Position - currentCamera.CFrame.Position)
      .Magnitude)

    text3.DistanceText.Visible = true
    text3.DistanceText.Text = rounded .. " 格"
    text3.DistanceText.Position = UDim2.new(0, 0, 1, total2)
    text3.DistanceTextGradient.Enabled = player.DistanceGradient

    if player.DistanceGradient then
      text3.DistanceTextGradient.Color = colorSequence
      text3.DistanceText.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
      text3.DistanceText.TextColor3 = Color3.fromRGB(200, 200, 200)
    end

    total2 = total2 + 14
  else
    text3.DistanceText.Visible = false
  end

  if player.Backpack then
    local backpack2 = player3:FindFirstChild("Backpack")

    if backpack2 then
      local list3 = {}

      for _, value59 in ipairs(backpack2:GetChildren()) do
        if value59:IsA("Tool") then
          table.insert(list3, value59.Name)
        end
      end

      if #list3 > 0 then
        text3.BackpackText.Visible = true
        text3.BackpackText.Text = "[" .. table.concat(list3, ", ") .. "]"
        text3.BackpackText.Position = UDim2.new(0, 0, 1, total2)
        text3.BackpackTextGradient.Enabled = player.BackpackGradient

        if player.BackpackGradient then
          text3.BackpackTextGradient.Color = colorSequence
          text3.BackpackText.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
          text3.BackpackText.TextColor3 = Color3.fromRGB(180, 180, 180)
        end
      else
        text3.BackpackText.Visible = false
      end
    else
      text3.BackpackText.Visible = false
    end
  else
    text3.BackpackText.Visible = false
  end

  local box = text3.Box
  local box2 = player.Box
  local visible = box2

  if not box2 then
    local glow2 = player.Glow
    local healthBar3 = glow2 or player.HealthBar or player.HealthText or player.Name
      or player.DisplayName or player.Avatar or player.Weapon or player.Distance
      or player.Backpack

    visible = healthBar3
  end

  box.Visible = visible
end

local function f14(key7)
  if key7 == localPlayer2 then
    return
  end

  live2[key7] = makeTextLabel(key7)
end

for _, value60 in ipairs(service:GetPlayers()) do
  f14(value60)
end

service.PlayerAdded.Connect(service.PlayerAdded, f14)
service.PlayerRemoving.Connect(service.PlayerRemoving, function(key8)
  local v68 = live2[key8]

  if not v68 then
    return
  end

  v68.Box.Destroy(v68.Box)
  live2[key8] = nil
end)

local v69
runService.RenderStepped.Connect(runService.RenderStepped, function()
  for _, value61 in pairs(live2) do
    findFirstChild5(value61)
  end

  circle.Radius = v39.FovSize
  circle.Color = v39.FovColor

  local getMouseLocation2

  if v39.FovOrigin == "鼠标位置" then
    getMouseLocation2 = userInputService:GetMouseLocation()
  else
    getMouseLocation2 = Vector2.new(
      currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2
    )
  end

  circle.Position = getMouseLocation2

  if v39.Enabled and v39.ShowFov then
    circle.Visible = true
  else
    circle.Visible = false
  end

  local v70, vector5, v71, from = getPlayers2()

  if v39.Enabled and v70 and vector5 then
    if v39.TargetDot then
      frame.Visible = true
      frame.Position = UDim2.fromOffset(vector5.X, vector5.Y)
    else
      frame.Visible = false
    end

    if v39.TargetHighlight and v71 then
      if v69 ~= v71 then
        highlight.Parent = v71
        v69 = v71
      end
    else
      highlight.Parent = nil
      v69 = nil
    end

    if v39.FovSnapline then
      line.From = from
      line.To = vector5
      line.Color = v39.FovColor
      line.Visible = true
    else
      line.Visible = false
    end
  else
    frame.Visible = false
    line.Visible = false
    highlight.Parent = nil
    v69 = nil
  end
end)
local ok5, projectile = pcall(
  require, replicatedStorage.Modules.GunFramework.Modules.Projectile
)
local new3 = ok5 and projectile and projectile.new
local new4

if new3 then
  new4 = projectile.new

  function projectile.new(p25)
    local pending = v13.Pending

    if v39.Enabled and pending and p25 and p25.Origin and p25.Direction
      and os.clock() - pending.Time < 0.1 and (p25.Origin - pending.Origin).Magnitude < 0.01 then
      local lookAt = CFrame.lookAt
      local zero = Vector3.zero

      p25.Direction = (lookAt(zero, pending.New)
        * CFrame.lookAt(Vector3.zero, pending.Old):Inverse()):VectorToWorldSpace(p25
        .Direction).Unit
    end

    if v40.Enabled and p25 and p25.Origin and p25.Direction then
      task.spawn(function()
        local origin = p25.Origin
        local v72 = origin + p25.Direction * 300

        local bulletTracer = Instance.new("Part")
        bulletTracer.Name = "BulletTracer"
        bulletTracer.Anchored = true
        bulletTracer.CanCollide = false
        bulletTracer.Material = Enum.Material.Neon
        bulletTracer.Color = v40.Color
        bulletTracer.Transparency = 0.2

        local magnitude2 = (origin - v72).Magnitude

        bulletTracer.Size = Vector3.new(0.1, 0.1, magnitude2)
        bulletTracer.CFrame = CFrame.new(origin, v72) * CFrame.new(0, 0, -magnitude2 / 2)
        bulletTracer.Parent = workspace

        task.wait(v40.Duration)
        local new5 = TweenInfo.new
        local easingStyle2 = Enum.EasingStyle
        local linear2 = easingStyle2.Linear
        local easingDirection2 = Enum.EasingDirection

        local create2 = tweenService:Create(
          bulletTracer, new5(0.5, linear2, easingDirection2.Out), { Transparency = 1 }
        )
        create2:Play()
        create2.Completed.Connect(create2.Completed, function() bulletTracer:Destroy() end)
      end)
    end

    return new4(p25)
  end
end

local function f15()
  local ok6, result4 = pcall(function()
    if localPlayer2:FindFirstChild("Data")
      and localPlayer2.Data.FindFirstChild(localPlayer2.Data, "Money") then
      return localPlayer2.Data.Money.Value or 0
    end

    return 0
  end)
  return ok6 and result4 or 0
end

local function getInteract()
  local map2 = workspace:FindFirstChild("Map")
  local jobs = map2 and map2:FindFirstChild("Jobs")
  local boxJob = jobs and jobs:FindFirstChild("BoxJob")
  local deliver = boxJob and boxJob:FindFirstChild("Deliver")
  local deliver2 = deliver and deliver:FindFirstChild("Deliver")
  local interact = deliver2 and deliver2:FindFirstChild("Interact")

  if not interact then
    local deliver3 = jobs and jobs:FindFirstChild("Deliver")
    local deliver4 = deliver3 and deliver3:FindFirstChild("Deliver")

    interact = deliver4 and deliver4:FindFirstChild("Interact")
  end

  return interact
end

local function f16()
  local v73

  if value50 then
    v73 = f15()

    if v73 >= v55 and v73 > 0 then
      pcall(function()
        local remotes5 = replicatedStorage:FindFirstChild("Remotes")
        local atm3 = remotes5 and remotes5:FindFirstChild("ATM")

        if atm3 then
          atm3:FireServer("Deposit", v73)
          total = total + v73
        end
      end)
    end
  end
end

local function f17(proximityPrompt)
  if not proximityPrompt or not proximityPrompt.Parent then
    return
  end

  local holdDuration = proximityPrompt.HoldDuration or 0
  proximityPrompt:InputHoldBegin()

  if holdDuration > 0 then
    task.wait(holdDuration + 0.05)
  else
    task.wait()
  end

  proximityPrompt:InputHoldEnd()
end

local function getText(p26)
  local rounded2 = math.floor(p26 / 3600)
  local rounded3 = math.floor(p26 % 3600 / 60)

  return string.format("%02d-%02d-%02d", rounded2, rounded3, p26 % 60)
end

local function getCharacter()
  local character8 = localPlayer2.Character
    or localPlayer2.CharacterAdded.Wait(localPlayer2.CharacterAdded)
  return character8, character8:WaitForChild("Humanoid"),
    (character8:WaitForChild("HumanoidRootPart"))
end

local function f18()
  local ok7, result5 = pcall(function()
    local character9 = localPlayer2.Character

    if not character9 then
      return false
    end

    local humanoid3 = character9:FindFirstChild("Humanoid")
    return humanoid3 and humanoid3.Health > 0
  end)
  return ok7 and result5 or false
end

local function f19(p27)
  local function f20()
    statusIdleLabel:Set("状态 - " .. p27)
  end
end

local function f21(instance)
  if not instance then
    return nil
  end

  local parent = instance.Parent

  if not parent then
    return nil
  end

  if parent:IsA("BasePart") then
    return parent.Position
  end

  if parent:IsA("Attachment") then
    return parent.WorldPosition
  end

  if parent:IsA("Model") then
    return parent:GetPivot().Position
  end

  return nil
end

local function getInteract2()
  local map3 = workspace:FindFirstChild("Map")
  local jobs2 = map3 and map3:FindFirstChild("Jobs")
  local boxJob2 = jobs2 and jobs2:FindFirstChild("BoxJob")
  local take = boxJob2 and boxJob2:FindFirstChild("Take")
  local take2 = take and take:FindFirstChild("Take")

  return take2 and take2:FindFirstChild("Interact")
end

local function f22()
  pcall(function()
    if not f18() then
      return
    end

    local v77 = { getCharacter() }
    local v78 = v77[3]
    v77[2].AutoRotate = true

    v78.RotVelocity = Vector3.new(0, 0, 0)
    v78.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
  end)
end

local function f23(p28, fn4)
  if not f18() then
    return
  end

  local _, humanoid4, humanoidRootPart3 = getCharacter()
  f22()
  local path = pathfindingService:CreatePath({
    AgentRadius = 2,
    AgentHeight = 5,
    AgentCanJump = true,
  })

  if pcall(function() path:ComputeAsync(humanoidRootPart3.Position, p28) end)
    and path.Status == Enum.PathStatus.Success then
    for _, value62 in ipairs((path:GetWaypoints())) do
      if not fn4() or not f18() then
        break
      end

      if value62.Action == Enum.PathWaypointAction.Jump then
        humanoid4.Jump = true
      end

      humanoid4:MoveTo(value62.Position)
      humanoid4.MoveToFinished.Wait(humanoid4.MoveToFinished)
    end
  elseif f18() then
    humanoid4:MoveTo(p28)
    humanoid4.MoveToFinished.Wait(humanoid4.MoveToFinished)
  end

  f22()
end

local f24

local function f25(p29, p30)
  if not f18() then
    return
  end

  local _, _, humanoidRootPart4 = getCharacter()
  f22()
  local path2 = pathfindingService:CreatePath({
    AgentRadius = 2,
    AgentHeight = 5,
    AgentCanJump = true,
  })

  if pcall(function() path2:ComputeAsync(humanoidRootPart4.Position, p29) end)
    and path2.Status == Enum.PathStatus.Success then
    for _, value63 in ipairs((path2:GetWaypoints())) do
      if not p30() or not f18() then
        break
      end

      local position3 = humanoidRootPart4.Position
      local position4 = value63.Position
      local magnitude3 = (position3 - position4).Magnitude
      local clamped2 = math.clamp(tweenSpeed, 1, 35)
      local v79 = v46.new(
        humanoidRootPart4, magnitude3 / clamped2, { CFrame = CFrame.new(position4) }, "Linear"
      )

      if v79 then
        v79:Play()

        while v79.PlaybackState == Enum.PlaybackState.Playing do
          if not p30() or not f18() then
            v79:Cancel()
            break
          end

          f22()
          task.wait(0.05)
        end
      end

      if not p30() or not f18() then
        break
      end
    end
  else
    f24(p29, p30)
  end

  f22()
end

function f24(p31, fn5)
  if not f18() then
    return
  end

  local _, _, humanoidRootPart5 = getCharacter()
  f22()
  local position5 = humanoidRootPart5.Position
  local magnitude4 = (position5 - p31).Magnitude
  local clamped3 = math.clamp(tweenSpeed, 1, 35)
  local v80 = v46.new(
    humanoidRootPart5, magnitude4 / clamped3, { CFrame = CFrame.new(p31) }, "Linear"
  )

  if v80 then
    v80:Play()

    while v80.PlaybackState == Enum.PlaybackState.Playing do
      if not fn5() or not f18() then
        v80:Cancel()
        break
      end

      f22()
      task.wait(0.05)
    end
  end

  f22()
end

local function f26(p32, kind2, p33)
  if kind2 == "正常" then
    f23(p32, p33)
  elseif kind2 == "快速" then
    f25(p32, p33)
  end

  f22()
end

local function f27(position6, kind3, p34)
  if kind3 == "正常" then
    f23(position6, p34)
  elseif kind3 == "快速" then
    f24(position6, p34)
  end

  f22()
end

function f11()
  if (value48 or value49) and not flag then
    v56 = f15()
    total = 0
    v58 = 0
    count4 = 0
    flag = true
    label:Set("起始资金 - $" .. tostring(v56))
  elseif not value48 and not value49 then
    flag = false
  end
end

task.spawn(function()
  while true do
    pcall(function()
      if flag then
        count4 = count4 + 1
        label4:Set("已用时间 - " .. getText(count4))
      end

      v57 = f15()
      label2:Set("当前资金 - $" .. tostring(v57))

      if value48 or value49 then
        v58 = v57 + total - v56
        label3:Set("已赚取资金 - $" .. tostring(v58))
        f16()
      end
    end)
    task.wait(1)
  end
end)
task.spawn(function()
  while true do
    pcall(function()
      if value48 then
        if not f18() then
          localPlayer2.CharacterAdded:Wait()
          task.wait(1)
        else
          local interact2 = getInteract2()
          f26(f21(interact2) or vector, v53, function() return value48 and f18() end)

          if value48 and f18() then
            local v81 = interact2 or getInteract2()

            if v81 then
              task.wait(0.2)
              f17(v81)
              task.wait(0.5)
            end
          end

          if value48 and f18() then
            for _, value64 in ipairs(list2) do
              if not value48 or not f18() then
                break
              end

              f26(value64, v53, function() return value48 and f18() end)
            end
          end

          if value48 and f18() then
            local interact3 = getInteract()
            f26(f21(interact3) or vector2, v53, function() return value48 and f18() end)

            if value48 and f18() then
              local v82 = interact3 or getInteract()

              if v82 then
                task.wait(0.2)
                f17(v82)
                task.wait(0.5)
              end
            end
          end
        end
      end
    end)
    task.wait(1)
  end
end)
task.spawn(function()
  while true do
    pcall(function()
      if value49 then
        if not f18() then
          localPlayer2.CharacterAdded:Wait()
          task.wait(1)
        else
          local map4 = workspace:FindFirstChild("Map")
          local jobs3 = map4 and map4:FindFirstChild("Jobs")
          local cleanNPC = jobs3 and jobs3:FindFirstChild("CleanNPC")
          local clean = cleanNPC and cleanNPC:FindFirstChild("Clean")

          if clean then
            for _, value65 in ipairs(clean:GetChildren()) do
              if not value49 or not f18() then
                break
              end

              local proximityPrompt2 = value65:FindFirstChildOfClass("ProximityPrompt")
                or value65:FindFirstChild("ProximityPrompt")

              if value65:IsA("BasePart") or value65:IsA("Model") then
                f27(
                  value65:IsA("BasePart") and value65.Position or value65:GetPivot().Position,
                  v54, function() return value49 and f18() end
                )

                if value49 and f18() and proximityPrompt2 then
                  task.wait(0.2)
                  f17(proximityPrompt2)
                  task.wait(0.5)
                end
              end
            end
          end
        end
      end
    end)
    task.wait(1)
  end
end)

local map5 = { NoRecoil = false, NoSpread = false, RapidFire = false }
local v83 = 3
local v84 = {
  NoRecoil = { "Recoil" },
  NoSpread = { "SprayAngle", "SpreadFactor" },
  RapidFire = { "FireRate" },
}
local v85 = setmetatable({}, { __mode = "k" })

local function getChildren()
  local list4 = {}
  local character10 = localPlayer2.Character
  local v88 = { character10, localPlayer2:FindFirstChildOfClass("Backpack") }

  for k = 1, 2 do
    local instance2 = v88[k]

    if instance2 then
      for _, value66 in ipairs(instance2:GetChildren()) do
        if value66:IsA("Tool") then
          table.insert(list4, value66)
        end
      end
    end
  end

  return list4
end

local function findFirstChild6(instance3)
  local v90 = instance3:FindFirstChild("Settings")

  if not v90 or not v90:IsA("ModuleScript") then
    return nil
  end

  local ok8, v91 = pcall(require, v90)

  if ok8 and type(v91) == "table" then
    return v91
  end

  return nil
end

local function f28(p35, key9, p36)
  local function f29()
    if isreadonly and isreadonly(p35) then
      setreadonly(p35, false)
    end

    rawset(p35, key9, p36)
  end
end

local function f30(key10, key11, p37)
  local live3 = v85[key10]

  if not live3 then
    live3 = {}
    v85[key10] = live3
  end

  for _, value67 in ipairs(v84[key11]) do
    local v92 = rawget(key10, value67)

    if type(v92) == "number" then
      if p37 then
        if live3[value67] == nil then
          live3[value67] = v92
        end

        local v93 = 0

        if key11 == "RapidFire" then
          v93 = live3[value67] * v83
        end

        if v92 ~= v93 then
          f28(key10, value67, v93)
        end
      elseif live3[value67] ~= nil then
        f28(key10, value67, live3[value67])
        live3[value67] = nil
      end
    end
  end
end

local function f31(p38, p39)
  for _, value68 in ipairs(getChildren()) do
    local v94 = findFirstChild6(value68)

    if v94 then
      f30(v94, p38, p39)
    end
  end
end

local f32

local function f33(key12, p40)
  map5[key12] = p40
  task.spawn(function() pcall(f32, key12, p40) end)
end

function f32(p41, p42)
  f31(p41, p42)
end

gunModsTab:CreateSection("武器修改")
gunModsTab:CreateToggle({
  Name = "无后坐力",
  CurrentValue = false,
  Flag = "GunModNoRecoil",
  Callback = function(value69) f33("NoRecoil", value69) end,
})
gunModsTab:CreateToggle({
  Name = "无散布",
  CurrentValue = false,
  Flag = "GunModNoSpread",
  Callback = function(value70) f33("NoSpread", value70) end,
})
gunModsTab:CreateToggle({
  Name = "极速射击",
  CurrentValue = false,
  Flag = "GunModRapidFire",
  Callback = function(value71) f33("RapidFire", value71) end,
})
gunModsTab:CreateSlider({
  Name = "射速倍率",
  Range = { 1, 10 },
  Increment = 1,
  Suffix = "倍",
  CurrentValue = 3,
  Flag = "GunModRapidFireMultiplier",
  Callback = function(value72)
    v83 = value72

    if map5.RapidFire then
      for _, value73 in ipairs(getChildren()) do
        local v95 = findFirstChild6(value73)
        local v96 = v95 and v85[v95]

        if v96 and v96.FireRate ~= nil then
          f28(v95, "FireRate", v96.FireRate * value72)
        end
      end
    end
  end,
})

task.spawn(function()
  while true do
    pcall(function()
      for key13, value74 in pairs(map5) do
        if value74 then
          f32(key13, true)
        end
      end
    end)
    task.wait(0.1)
  end
end)
local v97 = { SpeedBoost = false, InfStamina = false, Speed = 10 }

playerTab:CreateSection("移动增强")
playerTab:CreateToggle({
  Name = "移动加速",
  CurrentValue = false,
  Flag = "PlayerSpeedBoost",
  Callback = function(value75) v97.SpeedBoost = value75 end,
})
playerTab:CreateSlider({
  Name = "加速速度",
  Range = { 10, 15 },
  Increment = 1,
  Suffix = " 格/秒",
  CurrentValue = 10,
  Flag = "PlayerBoostSpeed",
  Callback = function(value76) v97.Speed = value76 end,
})
playerTab:CreateToggle({
  Name = "无限体力",
  CurrentValue = false,
  Flag = "PlayerInfStamina",
  Callback = function(value77) v97.InfStamina = value77 end,
})

runService.Heartbeat:Connect(function(delta)
  local character11 = localPlayer2.Character

  if not character11 then
    return
  end

  local infStamina = v97.InfStamina
  local v98 = infStamina and type(character11:GetAttribute("Stamina")) == "number"

  if v98 then
    if character11:GetAttribute("Stamina") < 100 then
      character11:SetAttribute("Stamina", 100)
    end
  end

  if v97.SpeedBoost then
    local humanoid5 = character11:FindFirstChildOfClass("Humanoid")
    local v99 = humanoid5
    local humanoidRootPart6 = character11:FindFirstChild("HumanoidRootPart")

    if humanoid5 then
      v99 = humanoidRootPart6 and humanoid5.Health > 0 and humanoid5.MoveDirection.Magnitude > 0
    end

    if v99 then
      humanoidRootPart6.CFrame = humanoidRootPart6.CFrame
        + humanoid5.MoveDirection * v97.Speed * delta
    end
  end
end)
rayfield:LoadConfiguration()
