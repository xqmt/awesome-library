--!nocheck
local repo = "https://raw.githubusercontent.com/xqmt/awesome-library/refs/heads/main/"
local Library = loadstring(game:HttpGet(repo .. "library.lua"))()

local Flags = Library.Flags
local Options = Library.Options
local Theme = Library.Theme

Library.Folder = "neuro.net"
Library.ConfigFolder = "neuro.net/configs"
Library.MenuKey = Enum.KeyCode.RightShift
Library.TweenTime = 0.25
Library.RainbowSpeed = 0.0025
Library.NotifyPosition = "Top Right"

local Win = Library:Window({
	Title = "neuro.net",
	Version = "beta",
	Game = "Counter strike 2",
	Width = 564,
	Height = 694,
	BorderSpeed = 0.035,
	Resizable = true,
	MinSize = Vector2.new(460, 380),
	MaxSize = Vector2.new(1280, 960),
	MobileToggle = true,
	MobileTogglePos = UDim2.fromOffset(10, 56),
})

local RageTab = Win:Tab({ Name = "Ragebot" })
local LegitTab = Win:Tab({ Name = "Legitbot" })
local VisualsTab = Win:Tab({ Name = "Visuals" })
local MiscTab = Win:Tab({ Name = "Misc" })
local SkinsTab = Win:Tab({ Name = "Skins" })

local SubRageMain = RageTab:SubTab({ Name = "Aimbot" })
local SubRageAntiAim = RageTab:SubTab({ Name = "Anti-aim" })

local SubLegitMain = LegitTab:SubTab({ Name = "Aimbot" })
local SubLegitWeapon = LegitTab:SubTab({ Name = "Triggerbot" })

local SubVisEsp = VisualsTab:SubTab({ Name = "ESP" })
local SubVisEffects = VisualsTab:SubTab({ Name = "Visual" })
local SubVisWorld = VisualsTab:SubTab({ Name = "World" })

local SubMiscMain = MiscTab:SubTab({ Name = "Movement" })
local SubMiscUtility = MiscTab:SubTab({ Name = "Miscellaneous" })

local SubSkinsMain = SkinsTab:SubTab({ Name = "Inventory" })
local SubSkinsModel = SkinsTab:SubTab({ Name = "Models" })

local RageAimLeft = SubRageMain:Section({ Name = "Aimbot", Side = "Left" })
RageAimLeft:Toggle({ Name = "Enabled", Flag = "RageEnabled", Default = true }):AddKeybind({ Mode = "Toggle" })
RageAimLeft:Toggle({ Name = "Silent aim", Flag = "RageSilent", Default = true })
RageAimLeft:Dropdown({ Name = "Target selection", Flag = "RageTargetSel", Options = { "Cycle", "Cycle (2x)", "Near crosshair", "Highest damage", "Lowest health", "Most lethal" }, Default = "Highest damage" })
RageAimLeft:Dropdown({ Name = "Hitbox", Flag = "RageHitbox", Multi = true, Options = { "Head", "Chest", "Stomach", "Arms", "Legs", "Feet" }, Default = { "Head", "Stomach", "Legs" } })
RageAimLeft:Dropdown({ Name = "Multipoint", Flag = "RageMultipoint", Multi = true, Options = { "Head", "Upper chest", "Stomach", "Pelvis", "Legs", "Feet" }, Default = { "Head", "Stomach" } })
RageAimLeft:Slider({ Name = "Multipoint scale", Flag = "RageMultipointScale", Min = 1, Max = 100, Default = 65, Suffix = "%" })
RageAimLeft:Slider({ Name = "Minimum damage", Flag = "RageMinDmg", Min = 1, Max = 126, Default = 65, Suffix = " hp" })
RageAimLeft:Slider({ Name = "Hit chance", Flag = "RageHitChance", Min = 0, Max = 100, Default = 75, Suffix = "%" })
RageAimLeft:Toggle({ Name = "Automatic fire", Flag = "RageAutoFire", Risky = true })
RageAimLeft:Toggle({ Name = "Automatic scope", Flag = "RageAutoScope", Default = true })
RageAimLeft:Toggle({ Name = "Auto stop", Flag = "RageAutoStop", Default = true })

local RageAimRight = SubRageMain:Section({ Name = "Other", Side = "Right" })
RageAimRight:Toggle({ Name = "Auto wall", Flag = "RageAutoWall", Default = true })
RageAimRight:Toggle({ Name = "Double tap", Flag = "RageDoubleTap", Risky = true }):AddKeybind({ Mode = "Toggle" })
RageAimRight:Toggle({ Name = "Hide shots", Flag = "RageHideShots", Default = true }):AddKeybind({ Mode = "Toggle" })
RageAimRight:Toggle({ Name = "Force body aim", Flag = "RageForceBaim", Risky = true }):AddKeybind({ Mode = "Hold" })
RageAimRight:Toggle({ Name = "Force safe point", Flag = "RageForceSafe" }):AddKeybind({ Mode = "Hold" })
RageAimRight:Separator()
local RageCustomPred = RageAimRight:Toggle({ Name = "Custom prediction", Flag = "RageCustomPred" })
RageAimRight:Slider({ Name = "Prediction X", Flag = "RagePredX", Min = 0, Max = 1, Default = 0.14, Decimals = 3, Dependency = RageCustomPred })
RageAimRight:Slider({ Name = "Prediction Y", Flag = "RagePredY", Min = 0, Max = 1, Default = 0.12, Decimals = 3, Dependency = RageCustomPred })
RageAimRight:Textbox({ Name = "Priority target", Flag = "RagePriorityUser", Placeholder = "Target name..." })
RageAimRight:Button({ Name = "Reset ragebot", Confirm = true, Callback = function()
	Options.RageMinDmg:Set(65)
	Options.RageHitChance:Set(75)
	Library:Notify("Ragebot reset", 2)
end })

local RageResolverSec = SubRageMain:Section({ Name = "Resolver & Exploits", Side = "Right" })
RageResolverSec:Toggle({ Name = "Pitch resolver", Flag = "RagePitchResolver", Default = true })
RageResolverSec:Toggle({ Name = "Yaw resolver", Flag = "RageYawResolver", Risky = true, Default = true })
RageResolverSec:Dropdown({ Name = "Resolver mode", Flag = "RageResolverMode", Options = { "Automatic", "Logic", "Bruteforce", "Adaptive" }, Default = "Adaptive" })
RageResolverSec:Slider({ Name = "Max backtrack ticks", Flag = "RageBacktrackTicks", Min = 0, Max = 24, Default = 12, Suffix = " ticks" })
RageResolverSec:Button({ Name = "Force brute step", Callback = function()
	Library:Notify("Stepped resolver brute table", 2)
end })

local RageAALeft = SubRageAntiAim:Section({ Name = "Angles", Side = "Left" })
RageAALeft:Toggle({ Name = "Enabled", Flag = "AAEnabled", Default = true })
RageAALeft:Dropdown({ Name = "Pitch", Flag = "AAPitch", Options = { "Off", "Down", "Up", "Zero", "Random" }, Default = "Down" })
RageAALeft:Dropdown({ Name = "Yaw base", Flag = "AAYawBase", Options = { "Local view", "At targets", "Random" }, Default = "At targets" })
RageAALeft:Dropdown({ Name = "Yaw", Flag = "AAYawType", Options = { "Off", "180", "Spin", "Static" }, Default = "180" })
RageAALeft:Slider({ Name = "Yaw add", Flag = "AAYawAdd", Min = -180, Max = 180, Default = 0, Suffix = " deg" })
RageAALeft:Dropdown({ Name = "Yaw jitter", Flag = "AAJitterType", Options = { "Off", "Offset", "Center", "Random" }, Default = "Center" })
RageAALeft:Slider({ Name = "Jitter range", Flag = "AAJitterRange", Min = 0, Max = 180, Default = 35, Suffix = " deg" })
RageAALeft:Toggle({ Name = "On shot anti-aim", Flag = "AAOnShot", Default = true })

local RageAARight = SubRageAntiAim:Section({ Name = "Fake lag & Desync", Side = "Right" })
RageAARight:Toggle({ Name = "Fake lag", Flag = "FakeLag", Default = true })
RageAARight:Dropdown({ Name = "Amount", Flag = "FakeLagMode", Options = { "Dynamic", "Maximum", "Fluctuate" }, Default = "Dynamic" })
RageAARight:Slider({ Name = "Limit", Flag = "FakeLagLimit", Min = 1, Max = 16, Default = 14, Suffix = " ticks" })
RageAARight:Separator()
RageAARight:Toggle({ Name = "Body yaw", Flag = "BodyYaw", Risky = true, Default = true })
RageAARight:Slider({ Name = "Body yaw limit", Flag = "BodyYawLimit", Min = 0, Max = 60, Default = 58, Suffix = " deg" })
RageAARight:Toggle({ Name = "Invert desync", Flag = "AAInvertDesync" }):AddKeybind({ Mode = "Toggle" })
RageAARight:Keybind({ Name = "Freestanding", Flag = "FreestandKey", Default = Enum.KeyCode.E, Mode = "Hold" })

local RageAAModSec = SubRageAntiAim:Section({ Name = "Modifiers", Side = "Left" })
RageAAModSec:Dropdown({ Name = "Leg movement", Flag = "AALegMove", Options = { "Normal", "Slide", "Never slide", "Walk" }, Default = "Slide" })
RageAAModSec:Slider({ Name = "Spin speed", Flag = "AASpinSpeed", Min = 1, Max = 50, Default = 18, Suffix = " rpm" })
RageAAModSec:Toggle({ Name = "Edge yaw", Flag = "AAEdgeYaw", Default = true })
RageAAModSec:Toggle({ Name = "Avoid overlap", Flag = "AAAvoidOverlap", Default = true })

local LegitLeft = SubLegitMain:Section({ Name = "Aimbot", Side = "Left" })
LegitLeft:Toggle({ Name = "Enabled", Flag = "LegitEnabled" }):AddKeybind({ Mode = "Hold" })
LegitLeft:Toggle({ Name = "Draw FOV", Flag = "LegitDrawFOV" }):AddColorpicker({ Title = "FOV Color", Default = Color3.fromHex("b9d0fa") })
LegitLeft:Slider({ Name = "FOV", Flag = "LegitFOV", Min = 1, Max = 180, Default = 15, Suffix = " deg" })
LegitLeft:Slider({ Name = "Smooth", Flag = "LegitSmooth", Min = 1, Max = 100, Default = 25, Suffix = "%" })
LegitLeft:Slider({ Name = "Reaction delay", Flag = "LegitDelay", Min = 0, Max = 300, Default = 40, Suffix = " ms" })
LegitLeft:Dropdown({ Name = "Hitbox", Flag = "LegitHitbox", Multi = true, Options = { "Head", "Chest", "Stomach" }, Default = { "Head" } })

local LegitRight = SubLegitMain:Section({ Name = "Recoil & Checks", Side = "Right" })
LegitRight:Toggle({ Name = "Recoil control", Flag = "LegitRCS", Default = true })
LegitRight:Slider({ Name = "RCS X", Flag = "RCSYaw", Min = 0, Max = 100, Default = 80, Suffix = "%" })
LegitRight:Slider({ Name = "RCS Y", Flag = "RCSPitch", Min = 0, Max = 100, Default = 80, Suffix = "%" })
LegitRight:Dropdown({ Name = "Checks", Flag = "LegitChecks", Multi = true, Options = { "Team check", "Visibility", "Smoke check", "Flash check" }, Default = { "Team check", "Visibility" } })

local LegitAssistSec = SubLegitMain:Section({ Name = "Assist & Backtrack", Side = "Right" })
LegitAssistSec:Toggle({ Name = "Backtrack", Flag = "LegitBacktrack", Default = true })
LegitAssistSec:Slider({ Name = "Backtrack time", Flag = "LegitBacktrackMs", Min = 10, Max = 200, Default = 120, Suffix = " ms" })
LegitAssistSec:Toggle({ Name = "Auto wall", Flag = "LegitAutoWall" })
LegitAssistSec:Toggle({ Name = "Magnet aim", Flag = "LegitMagnet" })

local LegitTrigLeft = SubLegitWeapon:Section({ Name = "Triggerbot", Side = "Left" })
LegitTrigLeft:Toggle({ Name = "Enabled", Flag = "TriggerEnabled" }):AddKeybind({ Mode = "Hold" })
LegitTrigLeft:Slider({ Name = "Burst time", Flag = "TriggerBurst", Min = 0, Max = 500, Default = 45, Suffix = " ms" })
LegitTrigLeft:Slider({ Name = "Delay", Flag = "TriggerDelay", Min = 0, Max = 500, Default = 25, Suffix = " ms" })
LegitTrigLeft:Slider({ Name = "Hit chance", Flag = "TriggerHitChance", Min = 0, Max = 100, Default = 70, Suffix = "%" })
LegitTrigLeft:Toggle({ Name = "Shoot through smoke", Flag = "TriggerSmoke" })

local LegitTrigRight = SubLegitWeapon:Section({ Name = "Weapon Group", Side = "Right" })
LegitTrigRight:List({ Name = "Class", Flag = "LegitWepClass", Height = 110, Options = { "Pistols", "Heavy pistols", "Rifles", "SMGs", "Snipers" }, Default = "Rifles" })
LegitTrigRight:Toggle({ Name = "Override settings", Flag = "LegitWepOverride" })
LegitTrigRight:Dropdown({ Name = "Target hitboxes", Flag = "TriggerHitboxes", Multi = true, Options = { "Head", "Chest", "Stomach", "Arms", "Legs" }, Default = { "Head", "Chest" } })

local VisEspLeft = SubVisEsp:Section({ Name = "Player ESP", Side = "Left" })
local EspMaster = VisEspLeft:Toggle({ Name = "Activation", Flag = "ESPEnabled", Default = true })
VisEspLeft:Toggle({ Name = "Bounding box", Flag = "ESPBox", Default = true, Dependency = EspMaster }):AddColorpicker({ Title = "Box Color", Default = Color3.fromHex("b9d0fa") })
VisEspLeft:Toggle({ Name = "Name", Flag = "ESPName", Default = true, Dependency = EspMaster }):AddColorpicker({ Title = "Name Color", Default = Color3.new(1, 1, 1) })
VisEspLeft:Toggle({ Name = "Health bar", Flag = "ESPHealth", Default = true, Dependency = EspMaster }):AddColorpicker({ Title = "Health Bar Color", Default = Color3.fromRGB(90, 255, 130) })
VisEspLeft:Toggle({ Name = "Weapon", Flag = "ESPWeapon", Default = true, Dependency = EspMaster }):AddColorpicker({ Title = "Weapon Color", Default = Color3.fromRGB(220, 220, 255) })
VisEspLeft:Toggle({ Name = "Skeleton", Flag = "ESPSkeleton", Dependency = EspMaster }):AddColorpicker({ Title = "Skeleton Color", Default = Color3.fromRGB(185, 208, 250) })
VisEspLeft:Dropdown({ Name = "Flags", Flag = "ESPFlags", Multi = true, Options = { "Money", "Armor", "Scoped", "Flashed", "Fake" }, Default = { "Armor", "Scoped" }, Dependency = EspMaster })
VisEspLeft:Toggle({ Name = "Out of FOV arrow", Flag = "OOFArrow", Default = true }):AddColorpicker({ Title = "Arrow Color", Default = Color3.fromHex("b9d0fa") })
VisEspLeft:Slider({ Name = "Arrow radius", Flag = "OOFArrowRadius", Min = 40, Max = 350, Default = 140, Suffix = " px" })

local VisEspRight = SubVisEsp:Section({ Name = "Colored models", Side = "Right" })
VisEspRight:Toggle({ Name = "Player", Flag = "ChamsPlayer", Default = true }):AddColorpicker({ Title = "Player Chams Color", Default = Color3.fromRGB(255, 110, 110), Alpha = 0.45 })
VisEspRight:Toggle({ Name = "Behind wall", Flag = "ChamsXQZ", Default = true }):AddColorpicker({ Title = "Behind Wall Color", Default = Color3.fromHex("b9d0fa"), Alpha = 0.5 })
VisEspRight:Dropdown({ Name = "Material", Flag = "ChamsMaterial", Options = { "Flat", "SmoothPlastic", "Neon", "ForceField" }, Default = "SmoothPlastic" })
VisEspRight:Toggle({ Name = "Local viewmodel", Flag = "ChamsViewmodel" }):AddColorpicker({ Title = "Viewmodel Color", Default = Color3.fromRGB(140, 190, 255), Alpha = 0.35 })

local VisEspExtras = SubVisEsp:Section({ Name = "Extras & Indicators", Side = "Right" })
VisEspExtras:Toggle({ Name = "Sound ESP", Flag = "SoundESP", Default = true }):AddColorpicker({ Title = "Sound ESP Color", Default = Color3.fromRGB(120, 220, 255) })
VisEspExtras:Toggle({ Name = "Desync indicator", Flag = "DesyncIndicator", Default = true })
VisEspExtras:Toggle({ Name = "Spectator list", Flag = "SpectatorList", Default = true })
VisEspExtras:Slider({ Name = "Max ESP distance", Flag = "ESPMaxDist", Min = 100, Max = 5000, Default = 2000, Suffix = " m" })

local VisEffectsLeft = SubVisEffects:Section({ Name = "Visual effects", Side = "Left" })
VisEffectsLeft:Toggle({ Name = "Bullet tracers", Flag = "BulletTracers", Default = true }):AddColorpicker({ Title = "Tracer Color", Default = Color3.fromHex("b9d0fa") })
VisEffectsLeft:Slider({ Name = "Tracer lifetime", Flag = "TracerTime", Min = 0.2, Max = 5, Default = 1.5, Decimals = 1, Suffix = " s" })
VisEffectsLeft:Toggle({ Name = "Hit marker", Flag = "HitMarker", Default = true })
VisEffectsLeft:Toggle({ Name = "Damage indicator", Flag = "DamageIndicator", Default = true }):AddColorpicker({ Title = "Damage Color", Default = Color3.fromRGB(255, 180, 70) })
VisEffectsLeft:Toggle({ Name = "Grenade trajectory", Flag = "GrenadePredict", Default = true }):AddColorpicker({ Title = "Trajectory Color", Default = Color3.fromRGB(150, 255, 165) })

local VisEffectsRight = SubVisEffects:Section({ Name = "Camera & View", Side = "Right" })
VisEffectsRight:Toggle({ Name = "Thirdperson", Flag = "Thirdperson" }):AddKeybind({ Mode = "Toggle" })
VisEffectsRight:Slider({ Name = "Thirdperson distance", Flag = "ThirdpersonDist", Min = 3, Max = 25, Default = 8, Suffix = " st" })
VisEffectsRight:Slider({ Name = "Camera FOV", Flag = "CameraFOV", Min = 60, Max = 120, Default = 90, Suffix = " deg" })
VisEffectsRight:Slider({ Name = "Aspect ratio", Flag = "AspectRatio", Min = 0.5, Max = 2.0, Default = 1.0, Decimals = 2 })
VisEffectsRight:Toggle({ Name = "Sniper crosshair", Flag = "SniperCrosshair", Default = true })

local VisWorldLeft = SubVisWorld:Section({ Name = "Environment", Side = "Left" })
VisWorldLeft:Toggle({ Name = "Ambient lighting", Flag = "WorldAmbient" }):AddColorpicker({ Title = "Ambient Color", Default = Color3.fromRGB(135, 160, 255) })
VisWorldLeft:Slider({ Name = "Clock time", Flag = "WorldTime", Min = 0, Max = 24, Default = 14, Decimals = 1, Suffix = " hr" })
VisWorldLeft:Slider({ Name = "Exposure", Flag = "WorldExposure", Min = -3, Max = 3, Default = 0, Decimals = 2 })
VisWorldLeft:Dropdown({ Name = "Custom skybox", Flag = "WorldSkybox", Options = { "Default", "Night", "Sunset", "Void", "Aurora" }, Default = "Default" })

local VisWorldRight = SubVisWorld:Section({ Name = "Removals", Side = "Right" })
VisWorldRight:Dropdown({ Name = "Removals", Flag = "VisualRemovals", Multi = true, Options = { "Scope overlay", "Fog", "Post processing", "Ragdolls" }, Default = { "Scope overlay", "Fog" } })
VisWorldRight:Toggle({ Name = "World modulation", Flag = "WorldModulate" }):AddColorpicker({ Title = "Modulation Color", Default = Color3.fromRGB(210, 220, 255) })
VisWorldRight:Toggle({ Name = "Fullbright", Flag = "WorldFullbright" })

local MiscMoveLeft = SubMiscMain:Section({ Name = "Movement", Side = "Left" })
MiscMoveLeft:Toggle({ Name = "Bunny hop", Flag = "MiscBhop", Default = true })
MiscMoveLeft:Toggle({ Name = "Auto strafe", Flag = "MiscAutoStrafe", Default = true })
MiscMoveLeft:Dropdown({ Name = "Strafe style", Flag = "MiscStrafeMode", Options = { "Directional", "Legit", "Rage" }, Default = "Directional" })
MiscMoveLeft:Toggle({ Name = "Slow walk", Flag = "MiscSlowWalk" }):AddKeybind({ Mode = "Hold" })
MiscMoveLeft:Slider({ Name = "Slow walk speed", Flag = "MiscSlowWalkSpeed", Min = 10, Max = 100, Default = 35, Suffix = "%" })
MiscMoveLeft:Toggle({ Name = "Fake duck", Flag = "MiscFakeDuck", Risky = true }):AddKeybind({ Mode = "Hold" })

local MiscMoveRight = SubMiscMain:Section({ Name = "Assists", Side = "Right" })
MiscMoveRight:Toggle({ Name = "Edge jump", Flag = "MiscEdgeJump" }):AddKeybind({ Mode = "Hold" })
MiscMoveRight:Toggle({ Name = "Jump bug", Flag = "MiscJumpBug" }):AddKeybind({ Mode = "Hold" })
MiscMoveRight:Toggle({ Name = "Edge bug", Flag = "MiscEdgeBug" }):AddKeybind({ Mode = "Hold" })
MiscMoveRight:Toggle({ Name = "No fall damage", Flag = "MiscNoFall" })
MiscMoveRight:Toggle({ Name = "Auto jump", Flag = "MiscAutoJump" })

local MiscUtilLeft = SubMiscUtility:Section({ Name = "Logs & Audio", Side = "Left" })
MiscUtilLeft:Dropdown({ Name = "Event log", Flag = "EventLogs", Multi = true, Options = { "Damage", "Misses", "Purchases", "Warnings" }, Default = { "Damage", "Misses", "Warnings" } })
MiscUtilLeft:Toggle({ Name = "Hit sound", Flag = "HitSound", Default = true })
MiscUtilLeft:Dropdown({ Name = "Hit sound type", Flag = "HitSoundType", Options = { "Gamesense", "Bameware", "Fatality", "Bubble" }, Default = "Gamesense" })
MiscUtilLeft:Slider({ Name = "Hit sound volume", Flag = "HitSoundVol", Min = 0, Max = 100, Default = 75, Suffix = "%" })
MiscUtilLeft:Button({ Name = "Clear log", Callback = function()
	Library:Notify("Event log cleared", 2)
end })

local MiscUtilRight = SubMiscUtility:Section({ Name = "Miscellaneous", Side = "Right" })
MiscUtilRight:Toggle({ Name = "Anti-AFK", Flag = "AntiAFK", Default = true })
MiscUtilRight:Toggle({ Name = "Auto accept", Flag = "AutoAccept" })
MiscUtilRight:Toggle({ Name = "Chat spammer", Flag = "ChatSpammer" })
MiscUtilRight:Textbox({ Name = "Clan tag", Flag = "ClanTag", Placeholder = "Enter tag..." })
MiscUtilRight:Button({ Name = "Copy server info", Callback = function()
	Library:Notify("Server info copied", 2)
end })

local SkinsInvLeft = SubSkinsMain:Section({ Name = "Weapon skins", Side = "Left" })
SkinsInvLeft:Dropdown({ Name = "Weapon", Flag = "SkinWeapon", Options = { "AK-47", "M4A4", "M4A1-S", "AWP", "Desert Eagle", "USP-S", "Glock-18" }, Default = "AK-47" })
SkinsInvLeft:Dropdown({ Name = "Paint kit", Flag = "SkinPaintKit", Options = { "Default", "Dragon Lore", "Asiimov", "Printstream", "Neon Rider", "Case Hardened" }, Default = "Case Hardened" })
SkinsInvLeft:Slider({ Name = "Wear", Flag = "SkinWear", Min = 0, Max = 1, Default = 0.02, Decimals = 2 })
SkinsInvLeft:Slider({ Name = "Seed", Flag = "SkinSeed", Min = 1, Max = 1000, Default = 661 })
SkinsInvLeft:Toggle({ Name = "StatTrak", Flag = "SkinStatTrak", Default = true })
SkinsInvLeft:Slider({ Name = "StatTrak kills", Flag = "SkinStatTrakKills", Min = 0, Max = 99999, Default = 1337 })
SkinsInvLeft:Button({ Name = "Apply skin", Callback = function()
	Library:Notify("Applied " .. tostring(Flags.SkinPaintKit) .. " on " .. tostring(Flags.SkinWeapon), 2)
end })

local SkinsInvRight = SubSkinsMain:Section({ Name = "Knife & Gloves", Side = "Right" })
SkinsInvRight:Dropdown({ Name = "Knife", Flag = "KnifeModel", Options = { "Karambit", "Butterfly Knife", "M9 Bayonet", "Talon Knife" }, Default = "Karambit" })
SkinsInvRight:Dropdown({ Name = "Knife finish", Flag = "KnifeFinish", Options = { "Fade", "Doppler Ruby", "Doppler Emerald", "Lore", "Blue Gem" }, Default = "Blue Gem" })
SkinsInvRight:Dropdown({ Name = "Gloves", Flag = "GloveModel", Options = { "Sport Gloves", "Driver Gloves", "Specialist Gloves" }, Default = "Sport Gloves" })
SkinsInvRight:Dropdown({ Name = "Glove finish", Flag = "GloveFinish", Options = { "Vice", "Superconductor", "Nocts", "Slingshot" }, Default = "Vice" })
SkinsInvRight:Button({ Name = "Apply loadout", Callback = function()
	Library:Notify("Equipped " .. tostring(Flags.KnifeModel) .. " (" .. tostring(Flags.KnifeFinish) .. ")", 2)
end })

local SkinsModelLeft = SubSkinsModel:Section({ Name = "Character models", Side = "Left" })
SkinsModelLeft:Dropdown({ Name = "T agent", Flag = "AgentT", Options = { "Default", "Sir Bloody Miami", "Osiris", "Dragomir" }, Default = "Default" })
SkinsModelLeft:Dropdown({ Name = "CT agent", Flag = "AgentCT", Options = { "Default", "Special Agent Ava", "Cmdr. Mae", "Lt. Commander" }, Default = "Default" })
SkinsModelLeft:Button({ Name = "Refresh models", Callback = function()
	Library:Notify("Character models refreshed", 2)
end })

local SkinsModelRight = SubSkinsModel:Section({ Name = "Model options", Side = "Right" })
SkinsModelRight:Toggle({ Name = "Force default models", Flag = "ForceDefaultModel" })
SkinsModelRight:Toggle({ Name = "Custom nametag", Flag = "CustomNametag" })
SkinsModelRight:Textbox({ Name = "Nametag", Flag = "NametagText", Placeholder = "Enter nametag..." })
SkinsModelRight:Slider({ Name = "Viewmodel FOV", Flag = "ViewmodelFOV", Min = 50, Max = 110, Default = 68, Suffix = " deg" })

Library:SettingsTab(Win, {
	Name = "Settings",
	Game = "counter strike 2",
	License = "neuro.net",
	Credits = { "- xqmt", "- gamesense" },
})

Library:Notify("neuro.net loaded!", 3, Theme.Accent)
return Library
