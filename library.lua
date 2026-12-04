--!nocheck
local cloneref = cloneref or function(I) return I end
local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))
local TweenService = cloneref(game:GetService("TweenService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local Stats = cloneref(game:GetService("Stats"))
local Lighting = cloneref(game:GetService("Lighting"))
local Workspace = cloneref(game:GetService("Workspace"))
local LocalPlayer = Players.LocalPlayer

local Library = {
	Flags = {},
	Options = {},
	Connections = {},
	Presets = {},
	Folder = "neuro.net",
	ConfigFolder = "neuro.net/configs",
	PresetFolder = "neuro.net/presets",
	CacheFolder = "neuro.net/cache",
	MenuKey = Enum.KeyCode.RightShift,
	TweenTime = 0.3,
	RainbowSpeed = 0.002,
	NotifyPosition = "Top Center",
	Open = true,
	_Keybinds = {},
	_Rainbows = {},
	_Popup = nil,
	_Drag = nil,
	_Listening = nil,
	_Hooks = {},
}

local Theme = {
	Accent = Color3.fromHex("b9d0fa"),
	Background = Color3.fromHex("141419"),
	Base = Color3.fromHex("1a1a20"),
	Outline = Color3.fromHex("26262d"),
	Inline = Color3.fromHex("0c0c10"),
	Text = Color3.fromHex("c8c8d0"),
	TextDim = Color3.fromHex("727278"),
	TextTab = Color3.fromHex("6e6e75"),
	Title = Color3.fromHex("d7d7d7"),
	Risky = Color3.fromHex("de5252"),
	Placeholder = Color3.fromHex("82828c"),
}
Library.Theme = Theme

Library.Presets = {
	["Neuro Default"] = {
		Accent = "b9d0fa",
		Background = "141419",
		Base = "1a1a20",
		Outline = "26262d",
		Inline = "0c0c10",
		Text = "c8c8d0",
		TextDim = "727278",
		TextTab = "6e6e75",
		Title = "d7d7d7",
		Risky = "de5252",
		Placeholder = "82828c",
	},
	["Sakura Glass"] = {
		Accent = "ffb7c5",
		Background = "151116",
		Base = "1d1720",
		Outline = "312536",
		Inline = "0d0a0e",
		Text = "e4d7e8",
		TextDim = "8c7b91",
		TextTab = "7d6c82",
		Title = "ffd6e0",
		Risky = "eb5e7c",
		Placeholder = "9a88a0",
	},
	["Obsidian Ice"] = {
		Accent = "8cb0ff",
		Background = "10141c",
		Base = "161c28",
		Outline = "232d3f",
		Inline = "090c12",
		Text = "cbd6ea",
		TextDim = "6e7c96",
		TextTab = "64728c",
		Title = "e2ecff",
		Risky = "e05d67",
		Placeholder = "7c8ba6",
	},
	["Vanta Noir"] = {
		Accent = "d8d8e0",
		Background = "0a0a0c",
		Base = "111114",
		Outline = "222228",
		Inline = "050506",
		Text = "d4d4dc",
		TextDim = "6a6a74",
		TextTab = "5e5e68",
		Title = "f2f2f7",
		Risky = "d94e4e",
		Placeholder = "7b7b86",
	},
}

local function IsMobile()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function Try(Fn, ...)
	if typeof(Fn) ~= "function" then return false end
	return pcall(Fn, ...)
end

local function EnsureFolders()
	for _, Dir in ipairs({ Library.Folder, Library.ConfigFolder, Library.PresetFolder, Library.CacheFolder }) do
		pcall(function()
			if isfolder and makefolder and not isfolder(Dir) then
				makefolder(Dir)
			end
		end)
	end
end
EnsureFolders()

local function SafeReadFile(Path)
	local Ok, Res = pcall(function()
		if isfile and readfile and isfile(Path) then
			return readfile(Path)
		end
		return nil
	end)
	return Ok and Res or nil
end

local function SafeWriteFile(Path, Content)
	return pcall(function()
		if writefile then
			writefile(Path, Content)
		end
	end)
end

local function SafeDeleteFile(Path)
	return pcall(function()
		if isfile and delfile and isfile(Path) then
			delfile(Path)
		end
	end)
end

local function FixSpaceAdvance(Data)
	if type(Data) ~= "string" or #Data < 16 then return Data end
	local Ok, Result = pcall(function()
		local NumTables = string.unpack(">I2", Data, 5)
		for I = 0, NumTables - 1 do
			local Rec = 13 + I * 16
			if Data:sub(Rec, Rec + 3) == "hmtx" then
				local At = string.unpack(">I4", Data, Rec + 8) + 5
				if string.unpack(">I2", Data, At) == 160 then
					return Data:sub(1, At - 1) .. string.pack(">I2", 192) .. Data:sub(At + 2)
				end
			end
		end
		return Data
	end)
	return Ok and Result or Data
end

local MainFont = Font.fromEnum(Enum.Font.Arial)
pcall(function()
	local Ttf = Library.Folder .. "/tahoma.ttf"
	local Fixed = Library.Folder .. "/tahoma_fixed.ttf"
	local Desc = Library.Folder .. "/tahoma_fixed.font"
	if not isfile(Ttf) then
		writefile(Ttf, game:HttpGet("https://github.com/networph-private874612748471/curly-octo-memory/raw/refs/heads/main/fs-tahoma-8px.ttf"))
	end
	if not isfile(Fixed) then writefile(Fixed, FixSpaceAdvance(readfile(Ttf))) end
	writefile(Desc, HttpService:JSONEncode({
		name = "NeuroTahoma",
		faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(Fixed) } },
	}))
	MainFont = Font.new(getcustomasset(Desc), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
end)

local function Mul(C, K)
	return Color3.new(
		math.clamp(C.R * K, 0, 1),
		math.clamp(C.G * K, 0, 1),
		math.clamp(C.B * K, 0, 1)
	)
end

local function GlowOf(C)
	local H, S, V = C:ToHSV()
	return Color3.fromHSV(H, math.min(1, S * 1.75), math.clamp(V * 0.98, 0, 1))
end

local function NormalizeHex(HexStr)
	if type(HexStr) ~= "string" then return "ffffff" end
	local Clean = HexStr:gsub("^#", ""):gsub("%s+", "")
	if #Clean == 3 then
		Clean = Clean:sub(1, 1):rep(2) .. Clean:sub(2, 2):rep(2) .. Clean:sub(3, 3):rep(2)
	end
	return Clean
end

local function ParseColorInput(Input, Fallback)
	if typeof(Input) == "Color3" then return Input end
	if type(Input) == "table" and Input.R and Input.G and Input.B then
		return Color3.new(Input.R, Input.G, Input.B)
	end
	if type(Input) == "string" then
		local Ok, C = pcall(Color3.fromHex, NormalizeHex(Input))
		if Ok and C then return C end
	end
	return Fallback or Color3.new(1, 1, 1)
end

local Binds = {}
local function Bind(Key, Fn)
	Binds[#Binds + 1] = { Key, Fn }
	pcall(Fn, Theme[Key])
end

function Library:On(EventName, Callback)
	if type(Callback) ~= "function" then return end
	self._Hooks[EventName] = self._Hooks[EventName] or {}
	table.insert(self._Hooks[EventName], Callback)
end

function Library:Emit(EventName, ...)
	local List = self._Hooks[EventName]
	if not List then return end
	for _, Fn in ipairs(List) do
		task.spawn(Fn, ...)
	end
end

function Library:SetTheme(Key, Color)
	local Resolved = ParseColorInput(Color, Theme[Key])
	Theme[Key] = Resolved
	for _, B in ipairs(Binds) do
		if B[1] == Key then
			pcall(B[2], Resolved)
		elseif B[1] == "*" then
			pcall(B[2])
		end
	end
	self:Emit("ThemeChanged", Key, Resolved)
end

function Library:ApplyPreset(PresetName)
	local Data = self.Presets[PresetName]
	if type(Data) ~= "table" then return false end
	for Key, HexVal in pairs(Data) do
		if Theme[Key] ~= nil then
			self:SetTheme(Key, HexVal)
		end
	end
	self.Flags.ThemePreset = PresetName
	self:Emit("PresetApplied", PresetName, Data)
	return true
end

function Library:SaveCustomPreset(Name, Description)
	if type(Name) ~= "string" or Name:gsub("%s+", "") == "" then return false end
	local Payload = {
		Name = Name,
		Description = Description or "Custom Theme Preset",
		SavedAt = os.time(),
		Colors = {},
	}
	for Key, Val in pairs(Theme) do
		if typeof(Val) == "Color3" then
			Payload.Colors[Key] = Val:ToHex()
		end
	end
	self.Presets[Name] = Payload.Colors
	SafeWriteFile(self.PresetFolder .. "/" .. Name .. ".json", HttpService:JSONEncode(Payload))
	return true
end

local OrderN = 0
local function NextOrder()
	OrderN += 1
	return OrderN
end

local TextClasses = { TextLabel = true, TextButton = true, TextBox = true }
local function New(Class, Props)
	local I = Instance.new(Class)
	if I:IsA("GuiObject") then
		I.BorderSizePixel = 0
	end
	if TextClasses[Class] then
		I.BackgroundTransparency = 1
		I.FontFace = MainFont
		I.TextSize = 12
		I.TextColor3 = Theme.Text
		I.Text = ""
		if Class == "TextButton" then
			I.AutoButtonColor = false
		end
		if Class == "TextBox" then
			I.ClearTextOnFocus = false
		end
	end
	for K, V in pairs(Props or {}) do
		if K ~= "Parent" then
			I[K] = V
		end
	end
	if Props and Props.Parent then
		I.Parent = Props.Parent
	end
	return I
end

local function Tween(I, T, Props, Style, Dir)
	if not I or not I.Parent then return nil end
	local Tw = TweenService:Create(
		I,
		TweenInfo.new(math.max(0.01, T or 0.15), Style or Enum.EasingStyle.Quad, Dir or Enum.EasingDirection.Out),
		Props
	)
	Tw:Play()
	return Tw
end

local function MakeGlow(Parent, ZIndex, Padding, ThemeKey, Transparency)
	local Pad = Padding or 10
	local Glow = New("ImageLabel", {
		Name = "Glow",
		Image = "rbxassetid://18245826428",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
		BackgroundTransparency = 1,
		ImageColor3 = ThemeKey and Theme[ThemeKey] or Theme.Accent,
		ImageTransparency = Transparency or 0.72,
		Position = UDim2.new(0, -Pad, 0, -Pad),
		Size = UDim2.new(1, Pad * 2, 1, Pad * 2),
		ZIndex = ZIndex or math.max(1, (Parent.ZIndex or 2) - 1),
		Parent = Parent,
	})
	if ThemeKey then
		Bind(ThemeKey, function(C)
			Glow.ImageColor3 = GlowOf(C)
		end)
	end
	return Glow
end

local function VGrad(Frame, Top, Bottom)
	Frame.BackgroundColor3 = Color3.new(1, 1, 1)
	local G = Frame:FindFirstChild("VGrad") or New("UIGradient", { Name = "VGrad", Rotation = 90, Parent = Frame })
	G.Color = ColorSequence.new(Top, Bottom)
	return G
end

local function ThemeGrad(Frame, Key, KTop, KBot)
	Bind(Key, function(C)
		VGrad(Frame, Mul(C, KTop), Mul(C, KBot))
	end)
end

local function AccentFill(Frame)
	Bind("Accent", function(C)
		VGrad(Frame, Mul(C, 0.98), Mul(C, 0.44))
	end)
end

local EdgeFade = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.27, 0),
	NumberSequenceKeypoint.new(0.74, 0),
	NumberSequenceKeypoint.new(1, 1),
})

local function Box(Parent, Pos, Size, Layers, Class, Static)
	local Outer = New(Class or "Frame", {
		Position = Pos,
		Size = Size,
		BackgroundTransparency = 0,
		Parent = Parent,
	})
	local function Paint(F, Key)
		if Static then
			F.BackgroundColor3 = Theme[Key]
		else
			Bind(Key, function(C)
				F.BackgroundColor3 = C
			end)
		end
	end
	Paint(Outer, Layers[1])
	local Cur = Outer
	for I = 2, #Layers + 1 do
		local F = New("Frame", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 1, -2),
			Parent = Cur,
		})
		if Layers[I] then
			Paint(F, Layers[I])
		end
		Cur = F
	end
	return Outer, Cur
end

local function AutoBox(Parent, Width, Layers)
	local Outer = New("Frame", {
		Size = Width,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = Parent,
	})
	Bind(Layers[1], function(C)
		Outer.BackgroundColor3 = C
	end)
	local Cur = Outer
	for I = 2, #Layers + 1 do
		New("UIPadding", {
			PaddingTop = UDim.new(0, 1),
			PaddingBottom = UDim.new(0, 1),
			PaddingLeft = UDim.new(0, 1),
			PaddingRight = UDim.new(0, 1),
			Parent = Cur,
		})
		local F = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = Cur,
		})
		if Layers[I] then
			local K = Layers[I]
			Bind(K, function(C)
				F.BackgroundColor3 = C
			end)
		end
		Cur = F
	end
	return Outer, Cur
end

local function Inside(G, P)
	if not G or not G.Parent then return false end
	local A, S = G.AbsolutePosition, G.AbsoluteSize
	return P.X >= A.X and P.X <= A.X + S.X and P.Y >= A.Y and P.Y <= A.Y + S.Y
end

local function KeyName(K)
	if not K then return "None" end
	if K == Enum.UserInputType.MouseButton1 then return "MB1" end
	if K == Enum.UserInputType.MouseButton2 then return "MB2" end
	if K == Enum.UserInputType.MouseButton3 then return "MB3" end
	return K.Name
end

local function KeyFromName(N)
	if type(N) ~= "string" or N == "None" then return nil end
	local Ok, K = pcall(function() return Enum.KeyCode[N] end)
	if Ok and K then return K end
	Ok, K = pcall(function() return Enum.UserInputType[N] end)
	if Ok and K then return K end
	return nil
end

function Library:Connect(Signal, Fn)
	if not Signal or typeof(Signal.Connect) ~= "function" then return nil end
	local C = Signal:Connect(Fn)
	table.insert(self.Connections, C)
	return C
end

function Library:_Opt(Flag, Obj, Value)
	Obj.Flag = Flag
	Obj.Serialize = Obj.Serialize or function(S) return S:Get() end
	Obj.Deserialize = Obj.Deserialize or function(S, V) S:Set(V) end
	self.Options[Flag] = Obj
	self.Flags[Flag] = Value
end

function Library:GetFlag(Flag, Default)
	local Val = self.Flags[Flag]
	if Val == nil then return Default end
	return Val
end

function Library:SetFlag(Flag, Value)
	local Opt = self.Options[Flag]
	if Opt and type(Opt.Set) == "function" then
		Opt:Set(Value)
	else
		self.Flags[Flag] = Value
	end
end

local Gui = New("ScreenGui", {
	Name = "neuro.net",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
})
do
	Try(protect_gui or (syn and syn.protect_gui), Gui)
	local Ok = pcall(function()
		Gui.Parent = (gethui and gethui()) or CoreGui
	end)
	if not Ok or not Gui.Parent then
		Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
Library.Gui = Gui

local Overlay = New("Frame", {
	Name = "Overlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 50,
	Parent = Gui,
})
Library.Overlay = Overlay

local function MousePos()
	return UserInputService:GetMouseLocation() + Overlay.AbsolutePosition
end

local NotifyHolder = New("Frame", {
	Name = "Notifications",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 60,
	Parent = Gui,
})
New("UIPadding", {
	PaddingTop = UDim.new(0, 46),
	PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
	Parent = NotifyHolder,
})
local NotifyLayout = New("UIListLayout", {
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Parent = NotifyHolder,
})

function Library:ClosePopup()
	local P = self._Popup
	if not P then return end
	self._Popup = nil
	if P.OnClose then
		pcall(P.OnClose)
	end
	if P.Closing then return end
	P.Closing = true
	local Dur = math.clamp((Library.TweenTime or 0.3) * 0.45, 0.08, 0.18)
	if P.Frame and P.Frame.Parent then
		local GoalPos = P.TargetPos and UDim2.fromOffset(P.TargetPos.X.Offset, P.TargetPos.Y.Offset - 4) or P.Frame.Position
		Tween(P.Frame, Dur, { Position = GoalPos, BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, D in ipairs(P.Frame:GetDescendants()) do
			if D:IsA("GuiObject") then
				Tween(D, Dur, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			if D:IsA("TextLabel") or D:IsA("TextButton") or D:IsA("TextBox") then
				Tween(D, Dur, { TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			elseif D:IsA("ImageLabel") or D:IsA("ImageButton") then
				Tween(D, Dur, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
		end
		task.delay(Dur + 0.02, function()
			if P.Frame and P.Frame.Parent then
				P.Frame:Destroy()
			end
		end)
	end
end

function Library:OpenPopup(Frame, Owner, OnClose, TargetPos)
	self:ClosePopup()
	self._Popup = {
		Frame = Frame,
		Owner = Owner,
		OnClose = OnClose,
		TargetPos = TargetPos or Frame.Position,
		Closing = false,
	}
end

Library:Connect(UserInputService.InputChanged, function(I)
	local T = I.UserInputType
	if Library._Drag and (T == Enum.UserInputType.MouseMovement or T == Enum.UserInputType.Touch) then
		Library._Drag(I)
	end
end)

Library:Connect(UserInputService.InputEnded, function(I)
	local T = I.UserInputType
	if T == Enum.UserInputType.MouseButton1 or T == Enum.UserInputType.Touch then
		Library._Drag = nil
	end
	for _, B in ipairs(Library._Keybinds) do
		if B:Matches(I) then
			B:Release()
		end
	end
end)

Library:Connect(UserInputService.InputBegan, function(I)
	local T = I.UserInputType
	local Mouse = MousePos()
	if (T == Enum.UserInputType.MouseButton1 or T == Enum.UserInputType.MouseButton2) and Library._Popup then
		local P = Library._Popup
		if not Inside(P.Frame, Mouse) and not (P.Owner and Inside(P.Owner, Mouse)) then
			Library:ClosePopup()
		end
	end
	local L = Library._Listening
	if L then
		if T == Enum.UserInputType.Keyboard then
			Library._Listening = nil
			if I.KeyCode == Enum.KeyCode.Escape or I.KeyCode == Enum.KeyCode.Backspace then
				L:SetKey(nil)
			else
				L:SetKey(I.KeyCode)
			end
		elseif T == Enum.UserInputType.MouseButton2 or T == Enum.UserInputType.MouseButton3 then
			Library._Listening = nil
			L:SetKey(T)
		elseif T == Enum.UserInputType.MouseButton1 then
			Library._Listening = nil
			L:Render()
		end
		return
	end
	if UserInputService:GetFocusedTextBox() then return end
	if T == Enum.UserInputType.Keyboard and I.KeyCode == Library.MenuKey then
		Library:Toggle()
	end
	for _, B in ipairs(Library._Keybinds) do
		if B:Matches(I) then
			B:Press()
		end
	end
end)

Library:Connect(RunService.RenderStepped, function()
	local Hue = (os.clock() * Library.RainbowSpeed * 60) % 1
	for _, Fn in ipairs(Library._Rainbows) do
		pcall(Fn, Hue)
	end
end)

local function OptionPopup(Anchor, Options, IsSel, OnPick, KeepOpen, OnClose, MinWidth)
	local A, Sz = Anchor.AbsolutePosition - Overlay.AbsolutePosition, Anchor.AbsoluteSize
	local RowH, MaxRows = 18, 8
	local N = #Options
	local W = math.max(Sz.X, MinWidth or 0)
	local H = math.max(1, math.min(N, MaxRows)) * RowH + 4
	local X = W > Sz.X and (A.X + Sz.X - W) or A.X
	local TargetPos = UDim2.fromOffset(X, A.Y + Sz.Y + 1)
	local StartPos = UDim2.fromOffset(X, A.Y + Sz.Y - 4)
	local P, PF = Box(Overlay, StartPos, UDim2.fromOffset(W, H), { "Inline", "Outline" }, "Frame", true)
	PF.BackgroundColor3 = Theme.Background
	PF.ClipsDescendants = true

	local Dur = math.clamp((Library.TweenTime or 0.3) * 0.55, 0.1, 0.22)
	Tween(P, Dur, { Position = TargetPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	local SF = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, N * RowH),
		ScrollBarThickness = N > MaxRows and 1 or 0,
		ScrollBarImageColor3 = Mul(Theme.Accent, 0.56),
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = PF,
	})
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = SF })
	local Rows = {}
	local function Paint()
		for O, R in pairs(Rows) do
			Tween(R, 0.12, { TextColor3 = IsSel(O) and Theme.Accent or Theme.Text })
		end
	end
	for Idx, O in ipairs(Options) do
		local R = New("TextButton", {
			Size = UDim2.new(1, 0, 0, RowH),
			Text = tostring(O),
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Theme.Base,
			BackgroundTransparency = 1,
			TextTransparency = 1,
			LayoutOrder = Idx,
			Parent = SF,
		})
		New("UIPadding", { PaddingLeft = UDim.new(0, 6), Parent = R })
		Tween(R, Dur, { TextTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		R.MouseEnter:Connect(function() Tween(R, 0.1, { BackgroundTransparency = 0 }) end)
		R.MouseLeave:Connect(function() Tween(R, 0.12, { BackgroundTransparency = 1 }) end)
		R.MouseButton1Click:Connect(function()
			OnPick(O)
			if KeepOpen then Paint() else Library:ClosePopup() end
		end)
		Rows[O] = R
	end
	Paint()
	Library:OpenPopup(P, Anchor, OnClose, TargetPos)
	return P
end

local function MakeKeybind(Parent, Opts, Flag, Name, Handler)
	local B = {
		Key = Opts.Default,
		Mode = Opts.Mode or "Toggle",
		Name = Name,
		NoList = Opts.NoList,
		Handler = Handler,
	}
	local Btn, Fill = Box(Parent, UDim2.new(), UDim2.fromOffset(40, 19), { "Outline", "Inline" }, "TextButton")
	Btn.LayoutOrder = NextOrder()
	Bind("Background", function(C) Fill.BackgroundColor3 = C end)
	local L = New("TextLabel", { Size = UDim2.fromScale(1, 1), Text = KeyName(B.Key), Parent = Fill })
	Bind("Text", function(C) L.TextColor3 = C end)
	L:GetPropertyChangedSignal("TextBounds"):Connect(function()
		Btn.Size = UDim2.fromOffset(math.max(L.TextBounds.X + 18, 19), 19)
	end)
	function B:Render()
		L.Text = (Library._Listening == self) and "..." or KeyName(self.Key)
	end
	function B:Matches(I)
		local K = self.Key
		if not K then return false end
		if K.EnumType == Enum.KeyCode then return I.KeyCode == K end
		return I.UserInputType == K
	end
	function B:Active()
		if not self.Key and self.Mode ~= "Always" then return false end
		return self.Handler.Get()
	end
	function B:Press()
		if self.Mode == "Toggle" then
			self.Handler.Set(not self.Handler.Get())
		elseif self.Mode == "Hold" then
			self.Handler.Set(true)
		end
	end
	function B:Release()
		if self.Mode == "Hold" then
			self.Handler.Set(false)
		end
	end
	function B:SetKey(K)
		self.Key = K
		self:Render()
		if Opts.Changed then task.spawn(Opts.Changed, K) end
		Library:_RefreshKeylist()
	end
	function B:SetMode(M)
		self.Mode = M
		if M == "Always" then
			self.Handler.Set(true)
		elseif M == "Hold" then
			self.Handler.Set(false)
		end
		Library:_RefreshKeylist()
	end
	Btn.MouseButton1Click:Connect(function()
		Library._Listening = B
		B:Render()
	end)
	Btn.InputBegan:Connect(function(I)
		if I.UserInputType ~= Enum.UserInputType.MouseButton2 or Library._Listening then return end
		if Library._Popup and Library._Popup.Owner == Btn and not Library._Popup.Closing then
			Library:ClosePopup()
			return
		end
		OptionPopup(Btn, { "Always", "Hold", "Toggle" }, function(O) return B.Mode == O end, function(O) B:SetMode(O) end, false, nil, 64)
	end)
	table.insert(Library._Keybinds, B)
	Library:_Opt(Flag, {
		Type = "Keybind",
		Save = Opts.Save,
		Get = function() return B.Key end,
		Set = function(_, K) B:SetKey(K) end,
		Serialize = function() return { Key = B.Key and B.Key.Name or "None", Mode = B.Mode } end,
		Deserialize = function(_, D)
			if type(D) ~= "table" then return end
			B:SetKey(KeyFromName(D.Key))
			if D.Mode then B:SetMode(D.Mode) end
		end,
	}, B.Key)
	B.Button = Btn
	return B
end

local function MakeColor(Parent, Opts, Flag)
	Opts = Opts or {}
	local Obj = { Type = "Colorpicker" }
	local H, S, V = (Opts.Default or Color3.new(1, 1, 1)):ToHSV()
	local HasAlpha = Opts.Alpha ~= nil
	local Alpha = Opts.Alpha or 1
	local Rainbow = false
	local Callback = Opts.Callback or function() end
	local TitleText = tostring(Opts.Title or Opts.Name or Flag or "Color")
	local Popup
	local Wrap = New("Frame", { Size = UDim2.fromOffset(22, 17), BackgroundTransparency = 1, LayoutOrder = NextOrder(), Parent = Parent })
	local Btn, Fill = Box(Wrap, UDim2.new(), UDim2.fromOffset(20, 17), { "Inline", "Outline" }, "TextButton")
	local PickerGlow = MakeGlow(Btn, 0, 7, nil, 0.65)

	local function Get() return Color3.fromHSV(H, S, V) end
	local function Paint()
		local C = Get()
		VGrad(Fill, Mul(C, 0.9), Mul(C, 0.36))
		if PickerGlow then
			PickerGlow.ImageColor3 = GlowOf(C)
			PickerGlow.ImageTransparency = HasAlpha and (0.62 + (1 - Alpha) * 0.33) or 0.65
		end
		if Popup then Popup() end
	end
	local function Changed()
		Paint()
		Library.Flags[Flag] = Get()
		task.spawn(Callback, Get(), Alpha)
	end
	function Obj:Get() return Get(), Alpha end
	function Obj:Set(C, A)
		if typeof(C) == "Color3" then H, S, V = C:ToHSV() end
		if type(A) == "number" then Alpha = math.clamp(A, 0, 1) end
		Changed()
	end
	function Obj:SetTitle(T)
		TitleText = tostring(T or "Color")
		if Popup then Popup() end
	end
	function Obj:SetRainbow(On)
		Rainbow = On == true
		if Popup then Popup() end
	end
	function Obj:Serialize() return { Hex = Get():ToHex(), Alpha = Alpha, Rainbow = Rainbow } end
	function Obj:Deserialize(D)
		if type(D) ~= "table" then return end
		Rainbow = D.Rainbow == true
		local Ok, C = pcall(Color3.fromHex, NormalizeHex(D.Hex or "ffffff"))
		self:Set(Ok and C or nil, D.Alpha)
	end
	Library:_Opt(Flag, Obj, Get())
	table.insert(Library._Rainbows, function(Hue)
		if Rainbow then
			H = Hue
			if S < 0.05 then S = 0.6 end
			if V < 0.05 then V = 1 end
			Changed()
		end
	end)
	local function Open()
		if Library._Popup and Library._Popup.Owner == Btn and not Library._Popup.Closing then
			Library:ClosePopup()
			return
		end
		local TopH = 20
		local PadY = 6
		local SvH = 144
		local SvTop = TopH + PadY
		local AlphaTop = SvTop + SvH + 6
		local Y0 = HasAlpha and (AlphaTop + 12 + 6) or (SvTop + SvH + 6)
		local PW, PH = 188, Y0 + 19 + 6 + 4
		local A = Btn.AbsolutePosition - Overlay.AbsolutePosition
		local VP = Overlay.AbsoluteSize
		local X = math.clamp(A.X + 24, 0, math.max(0, VP.X - PW))
		local Y = math.clamp(A.Y, 0, math.max(0, VP.Y - PH))
		local P, PF = Box(Overlay, UDim2.fromOffset(X, Y), UDim2.fromOffset(PW, PH), { "Outline", "Inline" }, "Frame", true)
		PF.BackgroundColor3 = Theme.Base

		local Line = New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Accent, ZIndex = 3, Parent = PF })
		New("UIGradient", { Transparency = EdgeFade, Parent = Line })
		Bind("Accent", function(C) Line.BackgroundColor3 = C end)

		local Header = New("Frame", { Size = UDim2.new(1, 0, 0, TopH), BackgroundTransparency = 1, ZIndex = 2, Parent = PF })
		local TitleLbl = New("TextLabel", {
			Position = UDim2.fromOffset(6, 1),
			Size = UDim2.new(1, -12, 1, -1),
			Text = TitleText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = Header,
		})
		Bind("Text", function(C) TitleLbl.TextColor3 = C end)

		local Sep = New("Frame", { Position = UDim2.fromOffset(0, TopH), Size = UDim2.new(1, 0, 0, 1), ZIndex = 2, Parent = PF })
		Bind("Outline", function(C) Sep.BackgroundColor3 = C end)

		local SVO, SVF = Box(PF, UDim2.fromOffset(6, SvTop), UDim2.fromOffset(152, SvH), { "Inline", "Outline" }, "TextButton", true)
		local Wh = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = SVF })
		New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = Wh })
		local Bk = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = SVF })
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = Bk })
		local SVC = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = SVF })
		New("UIStroke", { Color = Color3.new(0, 0, 0), Parent = SVC })
		local HO, HF = Box(PF, UDim2.fromOffset(164, SvTop), UDim2.fromOffset(14, SvH), { "Inline", "Outline" }, "TextButton", true)
		HF.BackgroundColor3 = Color3.new(1, 1, 1)
		local Keys = {}
		for I = 0, 6 do Keys[#Keys + 1] = ColorSequenceKeypoint.new(I / 6, Color3.fromHSV(I / 6, 1, 1)) end
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Keys), Parent = HF })
		local HC = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), Parent = HF })
		New("UIStroke", { Color = Color3.new(0, 0, 0), Parent = HC })
		local AO, AF, AOv, AC
		if HasAlpha then
			AO, AF = Box(PF, UDim2.fromOffset(6, AlphaTop), UDim2.fromOffset(172, 12), { "Inline", "Outline" }, "TextButton", true)
			AF.BackgroundColor3 = Theme.Background
			AOv = New("Frame", { Size = UDim2.fromScale(1, 1), Parent = AF })
			New("UIGradient", { Transparency = NumberSequence.new(1, 0), Parent = AOv })
			AC = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), Parent = AF })
			New("UIStroke", { Color = Color3.new(0, 0, 0), Parent = AC })
		end
		local _, HexF = Box(PF, UDim2.fromOffset(6, Y0), UDim2.fromOffset(100, 19), { "Inline", "Outline" }, "Frame", true)
		HexF.BackgroundColor3 = Theme.Background
		HexF.ClipsDescendants = true
		local Hex = New("TextBox", { Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -10, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = HexF })
		local RB = New("TextButton", { Position = UDim2.fromOffset(112, Y0), Size = UDim2.fromOffset(66, 19), Parent = PF })
		local _, RBF = Box(RB, UDim2.new(0, 0, 0.5, -7), UDim2.fromOffset(14, 14), { "Inline", "Outline" }, "Frame", true)
		local RBL = New("TextLabel", { Position = UDim2.fromOffset(19, 0), Size = UDim2.new(1, -19, 1, 0), Text = "Rainbow", TextXAlignment = Enum.TextXAlignment.Left, Parent = RB })
		Popup = function()
			local C = Get()
			TitleLbl.Text = TitleText
			SVF.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
			SVC.Position = UDim2.fromScale(S, 1 - V)
			HC.Position = UDim2.fromScale(0, H)
			if AF then AOv.BackgroundColor3 = C; AC.Position = UDim2.fromScale(Alpha, 0) end
			if not Hex:IsFocused() then Hex.Text = "#" .. C:ToHex() end
			if Rainbow then VGrad(RBF, Mul(Theme.Accent, 0.98), Mul(Theme.Accent, 0.44)) else VGrad(RBF, Mul(Theme.Base, 0.96), Mul(Theme.Base, 0.43)) end
			RBL.TextColor3 = Rainbow and Theme.Text or Theme.TextDim
		end
		Popup()
		local function Drag(Which, Frame)
			local function Upd()
				local M = MousePos()
				local P0, Sz = Frame.AbsolutePosition, Frame.AbsoluteSize
				local Fx = math.clamp((M.X - P0.X) / math.max(1, Sz.X), 0, 1)
				local Fy = math.clamp((M.Y - P0.Y) / math.max(1, Sz.Y), 0, 1)
				if Which == "SV" then S, V = Fx, 1 - Fy
				elseif Which == "H" then H = math.min(Fy, 0.999)
				else Alpha = Fx end
				Changed()
			end
			Upd()
			Library._Drag = Upd
		end
		SVO.MouseButton1Down:Connect(function() Drag("SV", SVF) end)
		HO.MouseButton1Down:Connect(function() Drag("H", HF) end)
		if AO then AO.MouseButton1Down:Connect(function() Drag("A", AF) end) end
		Hex.FocusLost:Connect(function()
			local Ok, C = pcall(Color3.fromHex, NormalizeHex(Hex.Text))
			if Ok and C then H, S, V = C:ToHSV(); Changed() else Popup() end
		end)
		RB.MouseButton1Click:Connect(function() Rainbow = not Rainbow; Popup() end)
		Library:OpenPopup(P, Btn, function() Popup = nil end)
	end
	Btn.MouseButton1Click:Connect(Open)
	Paint()
	Obj.Button = Btn
	return Obj
end

local Section = {}
Section.__index = Section

local function MakeSection(Window, Column, Opts)
	local Outer, Fill = AutoBox(Column, UDim2.new(1, -4, 0, 0), { "Outline", "Inline" })
	Outer.LayoutOrder = NextOrder()
	Bind("Base", function(C) Fill.BackgroundColor3 = C end)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Fill })
	local Header = New("Frame", { Size = UDim2.new(1, 0, 0, 23), BackgroundTransparency = 1, LayoutOrder = 0, Parent = Fill })
	local Line = New("Frame", { Size = UDim2.new(1, 0, 0, 1), Parent = Header })
	New("UIGradient", { Transparency = EdgeFade, Parent = Line })
	Bind("Accent", function(C) Line.BackgroundColor3 = C end)
	local Title = New("TextLabel", {
		Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 16),
		Text = Opts.Name or "Section", TextXAlignment = Enum.TextXAlignment.Left, Parent = Header,
	})
	Bind("*", function() Title.TextColor3 = Opts.Risky and Theme.Risky or Theme.Text end)
	local Body = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = Fill })
	New("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 3), Parent = Body })
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Body })
	return setmetatable({
		Window = Window, Name = Opts.Name or "Section", Side = Opts.Side, Risky = Opts.Risky,
		Frame = Outer, Body = Body, Title = Title,
	}, Section)
end

function Section:_Holder(Height)
	return New("Frame", { Size = UDim2.new(1, 0, 0, Height), BackgroundTransparency = 1, LayoutOrder = NextOrder(), Parent = self.Body })
end

function Section:_Register(Name, Holder, Opts)
	Opts = Opts or {}
	local Entry = { Name = Name or "", Holder = Holder, Section = self }
	if not Opts.NoSearch then table.insert(self.Window.Searchables, Entry) end
	if Opts.Dependency then
		local D = Opts.Dependency
		local function Upd() Holder.Visible = (D:Get() and (not D.Holder or D.Holder.Visible)) and true or false end
		D:OnChange(Upd)
		if D.Holder then D.Holder:GetPropertyChangedSignal("Visible"):Connect(Upd) end
		Upd()
	end
	return Entry
end

local function Addons(Holder)
	local A = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 2, Parent = Holder,
	})
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, -3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = A,
	})
	return A
end

local function Label(Holder, Text, X)
	return New("TextLabel", {
		Position = UDim2.fromOffset(X or 1, 0), Size = UDim2.new(1, -(X or 1), 0, 17),
		Text = Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder,
	})
end

function Section:Toggle(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "Toggle"
	local Flag = Opts.Flag or Name
	local Callback = Opts.Callback or function() end
	local State = Opts.Default == true
	local Hover = false
	local Listeners = {}
	local Holder = self:_Holder(22)
	local Hit = New("TextButton", { Size = UDim2.fromScale(1, 1), Parent = Holder })
	local _, Chk = Box(Holder, UDim2.new(0, 0, 0.5, -7), UDim2.fromOffset(14, 14), { "Inline", "Outline" })
	local ToggleGlow = MakeGlow(Chk, 0, 9, "Accent", State and 0.72 or 1)
	local Lbl = New("TextLabel", { Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -20, 1, 0), Text = Name, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder })
	local Add = Addons(Holder)

	local function Render(Instant)
		if State then VGrad(Chk, Mul(Theme.Accent, 0.98), Mul(Theme.Accent, 0.44))
		else VGrad(Chk, Mul(Theme.Base, 0.96), Mul(Theme.Base, 0.43)) end
		local On = Opts.Risky and Theme.Risky or Theme.Text
		local Off = Opts.Risky and Theme.Risky:Lerp(Theme.Base, 0.45) or Theme.TextDim
		if Hover and not State then Off = Off:Lerp(On, 0.35) end
		if Instant then
			Lbl.TextColor3 = State and On or Off
			ToggleGlow.ImageTransparency = State and 0.72 or 1
		else
			Tween(Lbl, Library.TweenTime * 0.4, { TextColor3 = State and On or Off })
			Tween(ToggleGlow, 0.14, { ImageTransparency = State and 0.72 or 1 })
		end
	end

	Bind("*", function() Render(true) end)
	local Obj = { Type = "Toggle", Holder = Holder }
	function Obj:Get() return State end
	function Obj:Set(V)
		V = V == true
		if V == State then return end
		State = V
		Library.Flags[Flag] = V
		Render(false)
		task.spawn(Callback, V)
		for _, Fn in ipairs(Listeners) do task.spawn(Fn, V) end
		Library:_RefreshKeylist()
	end
	function Obj:OnChange(Fn) table.insert(Listeners, Fn) end
	function Obj:AddKeybind(O)
		O = O or {}
		self.Keybind = MakeKeybind(Add, O, O.Flag or (Flag .. "_Bind"), Name, {
			Get = function() return State end,
			Set = function(V) Obj:Set(V) end,
		})
		return self
	end
	local Colors = 0
	function Obj:AddColorpicker(O)
		O = O or {}
		Colors += 1
		local C = MakeColor(Add, O, O.Flag or (Flag .. "_Color" .. Colors))
		self.Colorpickers = self.Colorpickers or {}
		table.insert(self.Colorpickers, C)
		return self
	end
	Hit.MouseButton1Click:Connect(function() Obj:Set(not State) end)
	Hit.MouseEnter:Connect(function() Hover = true; Render(false) end)
	Hit.MouseLeave:Connect(function() Hover = false; Render(false) end)
	Library:_Opt(Flag, Obj, State)
	self:_Register(Name, Holder, Opts)
	return Obj
end

function Section:Slider(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "Slider"
	local Flag = Opts.Flag or Name
	local Min = Opts.Min or 0
	local Max = Opts.Max or 100
	local Dec = Opts.Decimals or Opts.Rounding or 0
	local Suffix = Opts.Suffix or ""
	local Callback = Opts.Callback or function() end
	local Value = math.clamp(Opts.Default or Min, Min, Max)
	local Holder = self:_Holder(33)
	local Lbl = Label(Holder, Name)
	Bind("Text", function(C) Lbl.TextColor3 = C end)
	local Bar, Fill = Box(Holder, UDim2.fromOffset(0, 17), UDim2.new(1, 0, 0, 14), { "Inline", "Outline" }, "TextButton")
	Bind("Background", function(C) Fill.BackgroundColor3 = Mul(C, 0.8) end)
	local Prog = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = Fill })
	local SliderGlow = MakeGlow(Prog, 0, 9, "Accent", 0.72)
	AccentFill(Prog)
	local ValLbl = New("TextLabel", { Size = UDim2.fromScale(1, 1), TextStrokeTransparency = 0.5, ZIndex = 2, Parent = Fill })
	Bind("Text", function(C) ValLbl.TextColor3 = C end)

	local function Round(V) local M = 10 ^ Dec; return math.floor(V * M + 0.5) / M end
	local function Fmt(V) return (Dec > 0 and string.format("%." .. Dec .. "f", V) or tostring(math.floor(V + 0.5))) .. Suffix end
	local function Render(Instant)
		local P = Max == Min and 0 or (Value - Min) / (Max - Min)
		SliderGlow.Visible = P > 0.001
		if Instant then Prog.Size = UDim2.fromScale(P, 1) else Tween(Prog, 0.08, { Size = UDim2.fromScale(P, 1) }) end
		ValLbl.Text = Fmt(Value)
	end

	local Obj = { Type = "Slider", Holder = Holder }
	function Obj:Get() return Value end
	function Obj:Set(V)
		V = math.clamp(Round(tonumber(V) or Min), Min, Max)
		if V == Value then return end
		Value = V
		Library.Flags[Flag] = V
		Render()
		task.spawn(Callback, V)
	end
	Bar.MouseButton1Down:Connect(function()
		local function Upd()
			local M = MousePos()
			local P = math.clamp((M.X - Fill.AbsolutePosition.X) / math.max(1, Fill.AbsoluteSize.X), 0, 1)
			Obj:Set(Min + (Max - Min) * P)
		end
		Upd()
		Library._Drag = Upd
	end)
	Render(true)
	Library:_Opt(Flag, Obj, Value)
	self:_Register(Name, Holder, Opts)
	return Obj
end

function Section:Dropdown(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "Dropdown"
	local Flag = Opts.Flag or Name
	local Multi = Opts.Multi == true
	local Options = Opts.Options or Opts.Values or {}
	local Callback = Opts.Callback or function() end
	local Value = Opts.Default
	if Multi then Value = table.clone(type(Value) == "table" and Value or {})
	elseif Value == nil then Value = Options[1] end
	local HasLabel = Opts.NoLabel ~= true
	local Holder = self:_Holder(HasLabel and 40 or 23)
	if HasLabel then
		local Lbl = Label(Holder, Name)
		Bind("Text", function(C) Lbl.TextColor3 = C end)
	end
	local Btn, Fill = Box(Holder, UDim2.fromOffset(0, HasLabel and 17 or 0), UDim2.new(1, 0, 0, 21), { "Inline", "Outline" }, "TextButton")
	ThemeGrad(Fill, "Background", 1, 0.4)
	local ValLbl = New("TextLabel", {
		Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -22, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Fill,
	})
	local Plus = New("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -9, 0.5, 0),
		Size = UDim2.fromOffset(12, 12), Text = "+", Parent = Fill,
	})
	Bind("Text", function(C) ValLbl.TextColor3 = C; Plus.TextColor3 = C end)

	local function SetToggleIcon(Open)
		local Dur = math.clamp((Library.TweenTime or 0.3) * 0.45, 0.08, 0.16)
		Tween(Plus, Dur, { Rotation = Open and 180 or 0, TextColor3 = Open and Theme.Accent or Theme.Text })
		Plus.Text = Open and "-" or "+"
	end

	local function Display()
		if Multi then
			local T = {}
			for _, O in ipairs(Options) do if table.find(Value, O) then table.insert(T, tostring(O)) end end
			ValLbl.Text = #T > 0 and table.concat(T, ", ") or "None"
		else
			ValLbl.Text = Value ~= nil and tostring(Value) or "None"
		end
	end
	local Obj = { Type = "Dropdown", Holder = Holder }
	local function Fire()
		Library.Flags[Flag] = Value
		Display()
		task.spawn(Callback, Value)
	end
	function Obj:Get() return Value end
	function Obj:Set(V)
		if Multi then Value = table.clone(type(V) == "table" and V or {}) else Value = V end
		Fire()
	end
	function Obj:SetOptions(List)
		Options = List or {}
		if Multi then
			for I = #Value, 1, -1 do if not table.find(Options, Value[I]) then table.remove(Value, I) end end
		elseif not table.find(Options, Value) then
			Value = Options[1]
		end
		Fire()
	end
	Btn.MouseEnter:Connect(function()
		if not (Library._Popup and Library._Popup.Owner == Btn and not Library._Popup.Closing) then
			Tween(Plus, 0.12, { TextColor3 = Theme.Accent })
		end
	end)
	Btn.MouseLeave:Connect(function()
		if not (Library._Popup and Library._Popup.Owner == Btn and not Library._Popup.Closing) then
			Tween(Plus, 0.12, { TextColor3 = Theme.Text })
		end
	end)
	Btn.MouseButton1Click:Connect(function()
		if Library._Popup and Library._Popup.Owner == Btn and not Library._Popup.Closing then
			Library:ClosePopup()
			return
		end
		SetToggleIcon(true)
		OptionPopup(Btn, Options, function(O)
			if Multi then return table.find(Value, O) ~= nil end
			return Value == O
		end, function(O)
			if Multi then
				local I = table.find(Value, O)
				if I then table.remove(Value, I) else table.insert(Value, O) end
			else
				Value = O
			end
			Fire()
		end, Multi, function() SetToggleIcon(false) end)
	end)
	Display()
	Library:_Opt(Flag, Obj, Value)
	self:_Register(Name, Holder, Opts)
	return Obj
end

function Section:Textbox(Opts)
	Opts = Opts or {}
	local Name = Opts.Name
	local Flag = Opts.Flag or Name or ("Textbox" .. NextOrder())
	local Callback = Opts.Callback or function() end
	local Value = Opts.Default or ""
	local Holder = self:_Holder(Name and 40 or 23)
	if Name then
		local Lbl = Label(Holder, Name)
		Bind("Text", function(C) Lbl.TextColor3 = C end)
	end
	local _, Fill = Box(Holder, UDim2.fromOffset(0, Name and 17 or 0), UDim2.new(1, 0, 0, 21), { "Inline", "Outline" })
	ThemeGrad(Fill, "Background", 1, 0.4)
	Fill.ClipsDescendants = true
	local TB = New("TextBox", {
		Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -10, 1, 0), Text = Value,
		PlaceholderText = Opts.Placeholder or "", TextXAlignment = Enum.TextXAlignment.Left, Parent = Fill,
	})
	Bind("Text", function(C) TB.TextColor3 = C; TB.PlaceholderColor3 = C end)
	local Obj = { Type = "Textbox", Holder = Holder }
	function Obj:Get() return Value end
	function Obj:Set(V)
		Value = tostring(V or "")
		TB.Text = Value
		Library.Flags[Flag] = Value
		task.spawn(Callback, Value, false)
	end
	TB.FocusLost:Connect(function(Enter)
		Value = TB.Text
		Library.Flags[Flag] = Value
		task.spawn(Callback, Value, Enter)
	end)
	if Opts.Live then
		TB:GetPropertyChangedSignal("Text"):Connect(function()
			Value = TB.Text
			Library.Flags[Flag] = Value
			task.spawn(Callback, Value, false)
		end)
	end
	Obj.Save = Opts.Save
	Library:_Opt(Flag, Obj, Value)
	self:_Register(Name or Opts.Placeholder, Holder, Opts)
	return Obj
end

function Section:Button(Opts)
	Opts = Opts or {}
	local Holder = self:_Holder(23)
	local Entry = self:_Register(Opts.Name, Holder, Opts)
	local Row = {}
	local function Layout()
		local N = #Row
		for I, B in ipairs(Row) do
			B.Size = UDim2.new(1 / N, -2 * (N - 1) / N, 0, 21)
			B.Position = UDim2.new((I - 1) / N, (I - 1) * 2 / N, 0, 0)
		end
	end
	local function Add(O)
		local B, Fill = Box(Holder, UDim2.new(), UDim2.new(1, 0, 0, 21), { "Inline", "Outline" }, "TextButton")
		ThemeGrad(Fill, "Base", 1, 0.58)
		local Name = O.Name or "Button"
		local L = New("TextLabel", { Size = UDim2.fromScale(1, 1), Text = Name, Parent = Fill })
		local Hover, Pending = false, false
		local function Col()
			local C = O.Risky and Theme.Risky or Theme.Text
			return Hover and C:Lerp(Color3.new(1, 1, 1), 0.35) or C
		end
		Bind("*", function() L.TextColor3 = Col() end)
		B.MouseEnter:Connect(function() Hover = true; L.TextColor3 = Col() end)
		B.MouseLeave:Connect(function() Hover = false; L.TextColor3 = Col(); VGrad(Fill, Theme.Base, Mul(Theme.Base, 0.58)) end)
		B.MouseButton1Down:Connect(function() VGrad(Fill, Mul(Theme.Base, 0.58), Theme.Base) end)
		B.MouseButton1Up:Connect(function() VGrad(Fill, Mul(Theme.Base, 0.58), Theme.Base) end)
		B.MouseButton1Click:Connect(function()
			if O.Confirm and not Pending then
				Pending = true
				L.Text = "Are you sure?"
				task.delay(2.5, function()
					if Pending then Pending = false; L.Text = Name end
				end)
				return
			end
			Pending = false
			L.Text = Name
			if O.Callback then task.spawn(O.Callback) end
		end)
		table.insert(Row, B)
		Layout()
		if #Row > 1 then Entry.Name = Entry.Name .. " " .. Name end
	end
	Add(Opts)
	local Obj = { Type = "Button", Holder = Holder }
	function Obj:Button(O) Add(O or {}); return self end
	return Obj
end

function Section:Keybind(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "Keybind"
	local Flag = Opts.Flag or Name
	local Callback = Opts.Callback or function() end
	local State = Opts.Mode == "Always"
	local Listeners = {}
	local Holder = self:_Holder(22)
	local Lbl = New("TextLabel", { Position = UDim2.fromOffset(1, 0), Size = UDim2.new(1, -1, 1, 0), Text = Name, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder })
	Bind("Text", function(C) Lbl.TextColor3 = C end)
	local Obj = { Type = "KeybindState", Holder = Holder }
	local B = MakeKeybind(Addons(Holder), Opts, Flag, Name, {
		Get = function() return State end,
		Set = function(V)
			if V == State then return end
			State = V
			task.spawn(Callback, V)
			for _, Fn in ipairs(Listeners) do task.spawn(Fn, V) end
			Library:_RefreshKeylist()
		end,
	})
	function Obj:Get() return State end
	function Obj:GetKey() return B.Key end
	function Obj:SetKey(K) B:SetKey(K) end
	function Obj:SetMode(M) B:SetMode(M) end
	function Obj:OnChange(Fn) table.insert(Listeners, Fn) end
	Obj.Bind = B
	self:_Register(Name, Holder, Opts)
	return Obj
end

function Section:Colorpicker(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or Opts.Title or "Color"
	local Holder = self:_Holder(22)
	local Lbl = New("TextLabel", { Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -20, 1, 0), Text = Name, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder })
	Bind("TextDim", function(C) Lbl.TextColor3 = C end)
	local C = MakeColor(Addons(Holder), Opts, Opts.Flag or Name)
	C.Holder = Holder
	self:_Register(Name, Holder, Opts)
	return C
end

function Section:Label(Opts)
	if type(Opts) == "string" then Opts = { Text = Opts } end
	Opts = Opts or {}
	local Holder = self:_Holder(0)
	Holder.AutomaticSize = Enum.AutomaticSize.Y
	New("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), Parent = Holder })
	local L = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		Text = Opts.Text or "", RichText = true,
		TextXAlignment = Opts.Centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left, Parent = Holder,
	})
	Bind("*", function() L.TextColor3 = Opts.Risky and Theme.Risky or Theme.Text end)
	if Opts.Dependency then self:_Register(nil, Holder, { Dependency = Opts.Dependency, NoSearch = true }) end
	local Obj = { Holder = Holder, Label = L }
	function Obj:Set(T) L.Text = tostring(T or "") end
	return Obj
end

function Section:Separator()
	local Holder = self:_Holder(9)
	local A = New("Frame", { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 1), Parent = Holder })
	local B = New("Frame", { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 1), Parent = Holder })
	Bind("Outline", function(C) A.BackgroundColor3 = C end)
	Bind("Inline", function(C) B.BackgroundColor3 = C end)
	return { Holder = Holder }
end

function Section:List(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "List"
	local Flag = Opts.Flag or Name
	local Header = Opts.NoHeader ~= true
	local Height = Opts.Height or 200
	local RowH = Opts.RowHeight or 16
	local Options = Opts.Options or {}
	local Callback = Opts.Callback or function() end
	local Value = Opts.Default
	local Collapsed = false
	local Holder = self:_Holder(0)
	local _, Fill = Box(Holder, UDim2.new(), UDim2.new(1, 0, 1, -2), { "Inline", "Outline" })
	Bind("Background", function(C) Fill.BackgroundColor3 = C end)
	Fill.ClipsDescendants = true
	local Top, Chevron = 0, nil
	local SF
	local function Resize()
		local H = 4 + (Header and 21 or 0) + (Collapsed and 0 or ((Header and 1 or 0) + Height))
		Holder.Size = UDim2.new(1, 0, 0, H + 2)
		if SF then SF.Visible = not Collapsed end
		if Chevron then Chevron.Text = Collapsed and "v" or "^" end
	end
	if Header then
		local HB = New("TextButton", { Size = UDim2.new(1, 0, 0, 21), Parent = Fill })
		local Ic = New("Frame", { Position = UDim2.fromOffset(9, 7), Size = UDim2.fromOffset(11, 8), BackgroundTransparency = 1, Parent = HB })
		local IcS = New("UIStroke", { Parent = Ic })
		local IcT = New("Frame", { Position = UDim2.fromOffset(9, 5), Size = UDim2.fromOffset(5, 2), Parent = HB })
		local HL = New("TextLabel", { Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -44, 1, 0), Text = Name, TextXAlignment = Enum.TextXAlignment.Left, Parent = HB })
		Chevron = New("TextLabel", { Position = UDim2.new(1, -18, 0, 2), Size = UDim2.new(0, 10, 1, 0), Text = "^", Parent = HB })
		local Sep = New("Frame", { Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, 0, 0, 1), Parent = Fill })
		Bind("Text", function(C) HL.TextColor3 = C; Chevron.TextColor3 = C; IcS.Color = C; IcT.BackgroundColor3 = C end)
		Bind("Outline", function(C) Sep.BackgroundColor3 = C end)
		HB.MouseButton1Click:Connect(function() Collapsed = not Collapsed; Resize() end)
		Top = 22
	end
	SF = New("ScrollingFrame", {
		Position = UDim2.fromOffset(0, Top), Size = UDim2.new(1, 0, 1, -Top), BackgroundTransparency = 1,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 1, TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png", BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Parent = Fill,
	})
	Bind("Accent", function(C) SF.ScrollBarImageColor3 = Mul(C, 0.56) end)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = SF })
	New("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), Parent = SF })
	local Rows = {}
	local Obj = { Type = "List", Holder = Holder, Save = Opts.Save }
	local function Paint()
		for O, R in pairs(Rows) do R.TextColor3 = (O == Value) and Theme.Accent or Theme.Text end
	end
	local function Build()
		for _, R in pairs(Rows) do R:Destroy() end
		Rows = {}
		for I, O in ipairs(Options) do
			local R = New("TextButton", {
				Size = UDim2.new(1, 0, 0, RowH), Text = tostring(O), LayoutOrder = I,
				TextXAlignment = Opts.Centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = SF,
			})
			if not Opts.Centered then New("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = R }) end
			R.MouseButton1Click:Connect(function() Obj:Set(O) end)
			Rows[O] = R
		end
		Paint()
	end
	Bind("*", Paint)
	function Obj:Get() return Value end
	function Obj:Set(V)
		Value = V
		Library.Flags[Flag] = V
		Paint()
		task.spawn(Callback, V)
	end
	function Obj:SetOptions(List)
		Options = List or {}
		if Value ~= nil and not table.find(Options, Value) then Value = nil; Library.Flags[Flag] = nil end
		Build()
	end
	Resize()
	Build()
	Library:_Opt(Flag, Obj, Value)
	if Header then self:_Register(Name, Holder, Opts) end
	return Obj
end

function Section:PlayerList(Opts)
	Opts = Opts or {}
	local Query, Map, L = "", {}, nil
	local function Build()
		local Out = {}
		Map = {}
		for _, P in ipairs(Players:GetPlayers()) do
			if P ~= LocalPlayer or Opts.IncludeSelf then
				local D = P.DisplayName .. " (@" .. P.Name .. ")"
				if Query == "" or D:lower():find(Query, 1, true) then
					table.insert(Out, D)
					Map[D] = P
				end
			end
		end
		L:SetOptions(Out)
	end
	self:Textbox({
		Name = Opts.SearchName or "Search Players", Placeholder = "Type to search..", Live = true, Save = false,
		Flag = (Opts.Flag or "PlayerList") .. "_Search",
		Callback = function(T) Query = T:lower(); if L then Build() end end,
	})
	L = self:List({
		NoHeader = true, Centered = true, Height = Opts.Height or 300, RowHeight = 15, Save = false,
		Flag = Opts.Flag or "PlayerList",
		Callback = function(D) if Opts.Callback then Opts.Callback(Map[D]) end end,
	})
	Build()
	Library:Connect(Players.PlayerAdded, Build)
	Library:Connect(Players.PlayerRemoving, function() task.defer(Build) end)
	return {
		Get = function() return Map[L:Get()] end,
		Refresh = Build,
	}
end

local Page = {}
Page.__index = Page

local function MakePage(Window, Parent, Top)
	local F = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = Parent })
	local function Col(Pos)
		local S = New("ScrollingFrame", {
			Position = Pos, Size = UDim2.new(0.5, -6, 1, -(Top + 6)), BackgroundTransparency = 1,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 1, TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png", BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			Parent = F,
		})
		Bind("Accent", function(C) S.ScrollBarImageColor3 = Mul(C, 0.56) end)
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = S })
		return S
	end
	return setmetatable({
		Window = Window, Frame = F,
		Left = Col(UDim2.fromOffset(6, Top)),
		Right = Col(UDim2.new(0.5, 4, 0, Top)),
	}, Page)
end

function Page:Section(Opts)
	Opts = Opts or {}
	return MakeSection(self.Window, Opts.Side == "Right" and self.Right or self.Left, Opts)
end

local Tab = {}
Tab.__index = Tab

function Tab:Section(Opts)
	if not self.Page then
		self.Page = MakePage(self.Window, self.Container, 6)
		self.Page.Frame.Visible = true
	end
	return self.Page:Section(Opts)
end

function Tab:SelectSub(Sub)
	for _, S in ipairs(self.SubTabs) do
		local A = S == Sub
		S.Active = A
		S.Page.Frame.Visible = A
		S.Button.Size = UDim2.new(S.Button.Size.X.Scale, S.Button.Size.X.Offset, 0, A and 27 or 26)
		S.Mid.Size = UDim2.new(1, -2, 1, A and -1 or -2)
		S.Fill.Size = UDim2.new(1, -2, 1, A and -1 or -2)
		S.Gap.Visible = A
		S.Label.TextColor3 = A and Theme.Accent or Theme.TextTab
	end
	self.ActiveSub = Sub
	Library:ClosePopup()
	self.Window:_Research()
end

function Tab:SubTab(Opts)
	if type(Opts) == "string" then Opts = { Name = Opts } end
	Opts = Opts or {}
	if not self.SepLine then
		local A = New("Frame", { Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 1), Parent = self.Container })
		local B = New("Frame", { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 1), Parent = self.Container })
		Bind("Inline", function(C) A.BackgroundColor3 = C end)
		Bind("Outline", function(C) B.BackgroundColor3 = C end)
		self.SepLine = true
	end
	local Sub = { Name = Opts.Name or "SubTab", Tab = self }
	local Btn = New("TextButton", { BackgroundTransparency = 0, Parent = self.Container })
	local Mid = New("Frame", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), Parent = Btn })
	local Fill = New("Frame", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), Parent = Mid })
	local Gap = New("Frame", { Position = UDim2.fromOffset(2, 27), Size = UDim2.new(1, -4, 0, 2), Visible = false, Parent = Btn })
	Bind("Inline", function(C) Btn.BackgroundColor3 = C end)
	Bind("Outline", function(C) Mid.BackgroundColor3 = C end)
	Bind("Background", function(C) Gap.BackgroundColor3 = C end)
	ThemeGrad(Fill, "Base", 1, 0.54)
	local Lbl = New("TextLabel", { Size = UDim2.new(1, 0, 0, 24), Text = Sub.Name, Parent = Fill })
	Sub.Button, Sub.Mid, Sub.Fill, Sub.Gap, Sub.Label = Btn, Mid, Fill, Gap, Lbl
	Sub.Page = MakePage(self.Window, self.Container, 33)
	function Sub:Section(O) return self.Page:Section(O) end
	Btn.MouseButton1Click:Connect(function() self:SelectSub(Sub) end)
	Btn.MouseEnter:Connect(function() if not Sub.Active then Lbl.TextColor3 = Theme.Text end end)
	Btn.MouseLeave:Connect(function() if not Sub.Active then Lbl.TextColor3 = Theme.TextTab end end)
	table.insert(self.SubTabs, Sub)
	local N = #self.SubTabs
	for I, S in ipairs(self.SubTabs) do
		S.Button.Position = UDim2.new((I - 1) / N, (I - 1) * 2 / N, 0, 0)
		S.Button.Size = UDim2.new(1 / N, -2 * (N - 1) / N, 0, S.Active and 27 or 26)
	end
	if N == 1 then self:SelectSub(Sub) end
	return Sub
end

local Window = {}
Window.__index = Window

function Library:Window(Opts)
	Opts = Opts or {}
	local W, H = Opts.Width or 564, Opts.Height or 694
	local Win = setmetatable({ Tabs = {}, Searchables = {}, Library = self, Opts = Opts, _VisToken = 0 }, Window)
	self.Window = Win

	local Root = New("CanvasGroup", {
		Name = "Main",
		Size = UDim2.fromOffset(W, H),
		Position = UDim2.new(0.5, -math.floor(W / 2), 0.5, -math.floor(H / 2)),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		Parent = Gui,
	})
	Win.Root = Root

	local Main = New("Frame", {
		Name = "Frame",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.new(),
		Parent = Root,
	})
	Bind("Inline", function(C) Main.BackgroundColor3 = C end)

	local Bg = New("Frame", { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), Parent = Main })
	Bind("Background", function(C) Bg.BackgroundColor3 = C end)
	Win.Main = Main

	local function Edge(Pos, Size, Rot)
		local F = New("Frame", { Position = Pos, Size = Size, BackgroundColor3 = Color3.new(1, 1, 1), Parent = Main })
		return New("UIGradient", { Rotation = Rot, Parent = F })
	end
	local GTop = Edge(UDim2.new(), UDim2.new(1, 0, 0, 1), 0)
	local GBot = Edge(UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), 0)
	local GLeft = Edge(UDim2.new(), UDim2.new(0, 1, 1, 0), 90)
	local GRight = Edge(UDim2.new(1, -1, 0, 0), UDim2.new(0, 1, 1, 0), 90)

	local Phase, Speed = 0.26, Opts.BorderSpeed or 0.035
	local Comets = { 0, 0.145, 0.5, 0.645 }
	Library:Connect(RunService.RenderStepped, function(Dt)
		if not Root.Visible then return end
		Phase = (Phase + Dt * Speed) % 1
		local AW, AH = Main.AbsoluteSize.X, Main.AbsoluteSize.Y
		local Per = math.max(1, 2 * (AW + AH))
		local Base, Glow = Theme.Inline, GlowOf(Theme.Accent)
		local Centers = {}
		for I, O in ipairs(Comets) do Centers[I] = ((Phase + O) % 1) * Per end
		local function Seq(Map)
			local K = table.create(20)
			for I = 0, 19 do
				local T = I / 19
				local P = Map(T)
				local Best = 0
				for _, C in ipairs(Centers) do
					local D = math.abs(P - C)
					D = math.min(D, Per - D)
					local V = D <= 42 and 1 or (D < 122 and 1 - (D - 42) / 80 or 0)
					if V > Best then Best = V end
				end
				K[I + 1] = ColorSequenceKeypoint.new(T, Base:Lerp(Glow, Best))
			end
			return ColorSequence.new(K)
		end
		GTop.Color = Seq(function(T) return T * AW end)
		GRight.Color = Seq(function(T) return AW + T * AH end)
		GBot.Color = Seq(function(T) return AW + AH + (AW - T * AW) end)
		GLeft.Color = Seq(function(T) return 2 * AW + AH + (AH - T * AH) end)
	end)

	local DragBar = New("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Parent = Main })
	local Ver = New("TextLabel", { Position = UDim2.fromOffset(7, 2), Size = UDim2.fromOffset(80, 18), Text = Opts.Version or "V3", TextXAlignment = Enum.TextXAlignment.Left, Parent = Main })
	local Title = New("TextLabel", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 18), Text = Opts.Title or "neuro.net", Parent = Main })
	local Game = New("TextLabel", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, -7, 0, 18), Text = Opts.Game or "", TextXAlignment = Enum.TextXAlignment.Right, Parent = Main })
	Bind("Accent", function(C) Ver.TextColor3 = C end)
	Bind("Title", function(C) Title.TextColor3 = C end)
	Bind("Risky", function(C) Game.TextColor3 = C end)

	DragBar.InputBegan:Connect(function(I)
		local T = I.UserInputType
		if T ~= Enum.UserInputType.MouseButton1 and T ~= Enum.UserInputType.Touch then return end
		Library:ClosePopup()
		local Start, Orig = UserInputService:GetMouseLocation(), Root.Position
		Library._Drag = function()
			local D = UserInputService:GetMouseLocation() - Start
			Root.Position = UDim2.new(Orig.X.Scale, Orig.X.Offset + D.X, Orig.Y.Scale, Orig.Y.Offset + D.Y)
		end
	end)

	local Panel, PanelFill = Box(Main, UDim2.fromOffset(7, 20), UDim2.new(1, -14, 1, -27), { "Outline", "Inline" })
	Bind("Background", function(C) PanelFill.BackgroundColor3 = C end)
	Win.Panel = Panel

	local _, SFill = Box(Panel, UDim2.new(1, -121, 0, 7), UDim2.fromOffset(114, 24), { "Inline", "Outline" })
	Bind("Background", function(C) SFill.BackgroundColor3 = C end)
	local Icon = New("ImageLabel", {
		Position = UDim2.new(0, 5, 0.5, -5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1,
		Image = "rbxassetid://3926305904", ImageRectOffset = Vector2.new(964, 324), ImageRectSize = Vector2.new(36, 36), Parent = SFill,
	})
	local SearchBox = New("TextBox", {
		Position = UDim2.fromOffset(19, 0), Size = UDim2.new(1, -23, 1, 0), PlaceholderText = "Search..",
		TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, Parent = SFill,
	})
	Bind("Placeholder", function(C) SearchBox.PlaceholderColor3 = C; Icon.ImageColor3 = C end)
	Bind("Text", function(C) SearchBox.TextColor3 = C end)

	local _, AFill = Box(Main, UDim2.fromOffset(14, 52), UDim2.new(1, -28, 1, -66), { "Inline", "Outline" })
	Bind("Background", function(C) AFill.BackgroundColor3 = C end)
	local BOuter, BFill = Box(Main, UDim2.fromOffset(21, 59), UDim2.new(1, -42, 1, -80), { "Inline", "Outline" })
	Bind("Background", function(C) BFill.BackgroundColor3 = C end)
	Win.Content = BOuter

	function Win:_LayoutTabs()
		local N = #self.Tabs
		if N == 0 then return end
		local CurW = Main.AbsoluteSize.X > 0 and Main.AbsoluteSize.X or W
		local Area = math.max(80, (CurW - 14) - 133)
		local TW = math.max(36, math.floor((Area - 4 * (N - 1)) / N))
		for I, T in ipairs(self.Tabs) do
			T.Button.Position = UDim2.fromOffset(8 + (I - 1) * (TW + 4), 8)
			T.Button.Size = UDim2.fromOffset(TW, 21)
		end
	end

	if Opts.Resizable ~= false then
		local MinSz = Opts.MinSize or Vector2.new(420, 340)
		local MaxSz = Opts.MaxSize or Vector2.new(1280, 960)
		local Grip = New("TextButton", {
			Name = "ResizeGrip",
			Size = UDim2.fromOffset(14, 14),
			Position = UDim2.new(1, -3, 1, -3),
			AnchorPoint = Vector2.new(1, 1),
			Text = "◢",
			TextSize = 10,
			TextTransparency = 0.25,
			ZIndex = 20,
			Parent = Main,
		})
		local GripHover = false
		local function PaintGrip()
			local IdleCol = Theme.Background:Lerp(Theme.Text, 0.28)
			Tween(Grip, 0.14, {
				TextColor3 = GripHover and Theme.Accent or IdleCol,
				TextTransparency = GripHover and 0 or 0.25,
			})
		end
		Bind("*", PaintGrip)
		Grip.MouseEnter:Connect(function() GripHover = true; PaintGrip() end)
		Grip.MouseLeave:Connect(function() GripHover = false; PaintGrip() end)

		Grip.InputBegan:Connect(function(I)
			local T = I.UserInputType
			if T ~= Enum.UserInputType.MouseButton1 and T ~= Enum.UserInputType.Touch then return end
			Library:ClosePopup()
			local StartPos = UserInputService:GetMouseLocation()
			local StartSize = Main.AbsoluteSize
			Library._Drag = function()
				local CurPos = UserInputService:GetMouseLocation()
				local Delta = CurPos - StartPos
				local NW = math.clamp(StartSize.X + Delta.X, MinSz.X, MaxSz.X)
				local NH = math.clamp(StartSize.Y + Delta.Y, MinSz.Y, MaxSz.Y)
				Root.Size = UDim2.fromOffset(NW, NH)
				Win:_LayoutTabs()
			end
		end)
	end

	if Opts.MobileToggle == true or (Opts.MobileToggle == nil and IsMobile()) then
		local TogglePos = Opts.MobileTogglePos or UDim2.fromOffset(10, 56)
		local ToggleOuter, ToggleFill = Box(Gui, TogglePos, UDim2.fromOffset(72, 26), { "Outline", "Inline" }, "Frame")
		ToggleOuter.Name = "MobileToggle"
		ToggleOuter.ZIndex = 75
		Bind("Background", function(C) ToggleFill.BackgroundColor3 = C end)

		local TopBar = New("Frame", {
			Name = "TopBarGradient",
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 78,
			Parent = ToggleFill,
		})
		New("UIGradient", { Transparency = EdgeFade, Parent = TopBar })
		Bind("Accent", function(C) TopBar.BackgroundColor3 = C end)

		local ToggleBtn = New("TextButton", {
			Size = UDim2.fromScale(1, 1),
			Text = Opts.Title or "neuro.net",
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 77,
			Parent = ToggleFill,
		})
		local function SyncToggleColor()
			ToggleBtn.TextColor3 = Library.Open and Theme.Accent or Theme.Text
		end
		Bind("*", SyncToggleColor)
		Win._SyncToggle = SyncToggleColor

		local DragStart, OrigPos, Moved = nil, nil, false
		ToggleBtn.InputBegan:Connect(function(I)
			local T = I.UserInputType
			if T ~= Enum.UserInputType.MouseButton1 and T ~= Enum.UserInputType.Touch then return end
			DragStart = UserInputService:GetMouseLocation()
			OrigPos = ToggleOuter.Position
			Moved = false
			Library._Drag = function()
				local D = UserInputService:GetMouseLocation() - DragStart
				if D.Magnitude > 5 then
					Moved = true
					Library:ClosePopup()
					ToggleOuter.Position = UDim2.new(OrigPos.X.Scale, OrigPos.X.Offset + D.X, OrigPos.Y.Scale, OrigPos.Y.Offset + D.Y)
				end
			end
		end)
		ToggleBtn.MouseButton1Click:Connect(function()
			if Moved then return end
			Library:Toggle()
		end)
		Win.MobileToggle = ToggleOuter
	end

	local SearchPage, HiddenPage, HiddenTab
	local function ClearSearch()
		for _, E in ipairs(Win.Searchables) do
			if E.Moved then E.Holder.Parent = E.Section.Body; E.Moved = false end
		end
		if SearchPage then SearchPage.Frame:Destroy(); SearchPage = nil end
		if HiddenPage then
			local Cur = HiddenTab.ActiveSub and HiddenTab.ActiveSub.Page or HiddenTab.Page
			if Cur == HiddenPage then HiddenPage.Frame.Visible = true end
			HiddenPage, HiddenTab = nil, nil
		end
	end

	function Win:_Research()
		ClearSearch()
		local Q = SearchBox.Text:lower():match("^%s*(.-)%s*$")
		if Q == "" then return end
		local T = self.Active
		if not T then return end
		local Cur = T.ActiveSub and T.ActiveSub.Page or T.Page
		if Cur then Cur.Frame.Visible = false; HiddenPage, HiddenTab = Cur, T end
		SearchPage = MakePage(self, T.Container, #T.SubTabs > 0 and 33 or 6)
		SearchPage.Frame.Visible = true
		local Groups = {}
		for _, E in ipairs(self.Searchables) do
			if E.Name:lower():find(Q, 1, true) then
				local G = Groups[E.Section]
				if not G then
					G = SearchPage:Section({ Name = E.Section.Name, Side = E.Section.Side, Risky = E.Section.Risky })
					Groups[E.Section] = G
				end
				E.Holder.Parent = G.Body
				E.Moved = true
			end
		end
	end

	SearchBox:GetPropertyChangedSignal("Text"):Connect(function() Win:_Research() end)
	Bind("*", function()
		for _, T in ipairs(Win.Tabs) do T.Label.TextColor3 = T.Active and Theme.Accent or Theme.TextTab end
	end)
	return Win
end

function Window:SelectTab(T)
	for _, X in ipairs(self.Tabs) do
		local A = X == T
		X.Active = A
		X.Container.Visible = A
		X.Label.TextColor3 = A and Theme.Accent or Theme.TextTab
	end
	self.Active = T
	Library:ClosePopup()
	self:_Research()
end

function Window:Tab(Opts)
	if type(Opts) == "string" then Opts = { Name = Opts } end
	Opts = Opts or {}
	local T = setmetatable({ Name = Opts.Name or "Tab", SubTabs = {}, Window = self }, Tab)
	local Btn, Fill = Box(self.Panel, UDim2.new(), UDim2.fromOffset(66, 21), { "Outline" }, "TextButton")
	ThemeGrad(Fill, "Base", 1, 0.58)
	T.Button = Btn
	T.Label = New("TextLabel", { Size = UDim2.fromScale(1, 1), Text = T.Name, TextColor3 = Theme.TextTab, Parent = Fill })
	T.Container = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = self.Content })
	Btn.MouseButton1Click:Connect(function() self:SelectTab(T) end)
	Btn.MouseEnter:Connect(function() if not T.Active then T.Label.TextColor3 = Theme.Text end end)
	Btn.MouseLeave:Connect(function() if not T.Active then T.Label.TextColor3 = Theme.TextTab end end)
	table.insert(self.Tabs, T)
	self:_LayoutTabs()
	if #self.Tabs == 1 then self:SelectTab(T) end
	return T
end

function Window:SetVisible(V)
	V = V == true
	Library.Open = V
	if self._SyncToggle then self._SyncToggle() end
	if not V then Library:ClosePopup() end

	self._VisToken += 1
	local Token = self._VisToken
	local Root = self.Root
	if not Root then return end

	local Dur = math.max(0.14, (Library.TweenTime or 0.3) * 0.9)
	local BasePos = Root.Position

	if V then
		Root.Visible = true
		Root.GroupTransparency = 1
		local StartPos = UDim2.new(BasePos.X.Scale, BasePos.X.Offset, BasePos.Y.Scale, BasePos.Y.Offset + 10)
		Root.Position = StartPos
		Tween(Root, Dur, { GroupTransparency = 0, Position = BasePos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	else
		local EndPos = UDim2.new(BasePos.X.Scale, BasePos.X.Offset, BasePos.Y.Scale, BasePos.Y.Offset + 8)
		Tween(Root, Dur * 0.85, { GroupTransparency = 1, Position = EndPos }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(Dur * 0.85 + 0.01, function()
			if self._VisToken == Token and not Library.Open and Root.Parent then
				Root.Visible = false
				Root.Position = BasePos
			end
		end)
	end
end

function Library:Toggle()
	if self.Window then self.Window:SetVisible(not self.Open) end
end

function Library:Unload()
	for _, C in ipairs(self.Connections) do pcall(function() C:Disconnect() end) end
	self.Connections = {}
	self:ClosePopup()
	if Gui and Gui.Parent then Gui:Destroy() end
	self:Emit("Unloaded")
end

local function FloatBox(Parent, Order)
	local O = New("Frame", { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), LayoutOrder = Order or 0, Parent = Parent })
	Bind("Outline", function(C) O.BackgroundColor3 = C end)
	New("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1), Parent = O })
	local I = New("Frame", { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), Parent = O })
	Bind("Inline", function(C) I.BackgroundColor3 = C end)
	New("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1), Parent = I })
	local F = New("Frame", { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), Parent = I })
	Bind("Base", function(C) F.BackgroundColor3 = C end)
	New("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = F })
	local Line = New("Frame", { Size = UDim2.new(1, 0, 0, 1), ZIndex = 2, Parent = I })
	New("UIGradient", { Transparency = EdgeFade, Parent = Line })
	Bind("Accent", function(C) Line.BackgroundColor3 = C end)
	return O, F, I
end

local NotifyAlign = {
	["Top Center"] = { Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top },
	["Top Left"] = { Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top },
	["Top Right"] = { Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top },
	["Bottom Center"] = { Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom },
	["Bottom Left"] = { Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom },
	["Bottom Right"] = { Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom },
}

function Library:Notify(Text, Time, Color)
	Time = math.max(0.4, Time or 3)
	local A = NotifyAlign[self.NotifyPosition] or NotifyAlign["Top Center"]
	NotifyLayout.HorizontalAlignment, NotifyLayout.VerticalAlignment = A[1], A[2]

	local Wrap = New("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		LayoutOrder = NextOrder(),
		Parent = NotifyHolder,
	})

	local O, F, I = FloatBox(Wrap, 0)
	O.AutomaticSize = Enum.AutomaticSize.XY
	O.Size = UDim2.new()

	New("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 14),
		Text = tostring(Text),
		TextColor3 = Color or Theme.Text,
		Parent = F,
	})

	local Bar = New("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Accent,
		ZIndex = 2,
		Parent = I,
	})

	local FadeIn = math.clamp((Library.TweenTime or 0.3) * 0.85, 0.14, Time * 0.35)
	local FadeOut = math.clamp((Library.TweenTime or 0.3) * 1.1, 0.18, Time * 0.45)
	local HoldTime = math.max(0.05, Time - FadeIn - FadeOut)

	Tween(Wrap, FadeIn, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	Tween(Bar, Time, { Size = UDim2.new(0, 0, 0, 1) }, Enum.EasingStyle.Linear)

	task.delay(FadeIn + HoldTime, function()
		if not Wrap or not Wrap.Parent then return end
		Tween(Wrap, FadeOut, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(FadeOut + 0.03, function()
			if Wrap and Wrap.Parent then Wrap:Destroy() end
		end)
	end)
end

function Library:Watermark(Opts)
	Opts = Opts or {}
	local Holder = New("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Parent = Gui })
	local _, F = FloatBox(Holder)
	local L = New("TextLabel", { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 14), Parent = F })
	Bind("Text", function(C) L.TextColor3 = C end)
	local Fps, Acc, Frames = 60, 0, 0
	Library:Connect(RunService.RenderStepped, function(Dt)
		Frames += 1
		Acc += Dt
		if Acc < 0.5 then return end
		Fps = math.floor(Frames / Acc + 0.5)
		Frames, Acc = 0, 0
		local Ping = 0
		pcall(function() Ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
		L.Text = string.format("%s | %s | %d fps | %d ms", Opts.Title or "neuro.net", Opts.Game or LocalPlayer.Name, Fps, Ping)
	end)
	L.Text = Opts.Title or "neuro.net"
	self.WatermarkFrame = Holder
	return { SetVisible = function(_, V) Holder.Visible = V end, Frame = Holder }
end

function Library:KeybindList()
	local Holder = New("Frame", { Position = UDim2.new(0, 10, 0.4, 0), Size = UDim2.fromOffset(170, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = Gui })
	local _, Fill = AutoBox(Holder, UDim2.new(1, 0, 0, 0), { "Outline", "Inline" })
	Bind("Base", function(C) Fill.BackgroundColor3 = C end)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Fill })
	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1, Parent = Fill })
	local Line = New("Frame", { Size = UDim2.new(1, 0, 0, 1), Parent = Head })
	New("UIGradient", { Transparency = EdgeFade, Parent = Line })
	Bind("Accent", function(C) Line.BackgroundColor3 = C end)
	New("TextLabel", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 18), Text = "Keybinds", Parent = Head })
	local Body = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = Fill })
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Body })
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 3), Parent = Body })
	local Head2 = Head
	Head2.InputBegan:Connect(function(I)
		if I.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local Start, Orig = UserInputService:GetMouseLocation(), Holder.Position
		Library._Drag = function()
			local D = UserInputService:GetMouseLocation() - Start
			Holder.Position = UDim2.new(Orig.X.Scale, Orig.X.Offset + D.X, Orig.Y.Scale, Orig.Y.Offset + D.Y)
		end
	end)
	function Library:_RefreshKeylist()
		for _, C in ipairs(Body:GetChildren()) do if C:IsA("Frame") then C:Destroy() end end
		for _, B in ipairs(self._Keybinds) do
			if not B.NoList and B.Key and B:Active() then
				local R = New("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Parent = Body })
				New("TextLabel", { Size = UDim2.fromScale(1, 1), Text = B.Name, TextXAlignment = Enum.TextXAlignment.Left, Parent = R })
				New("TextLabel", { Size = UDim2.fromScale(1, 1), Text = "[" .. KeyName(B.Key) .. "]", TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Right, Parent = R })
			end
		end
	end
	self:_RefreshKeylist()
	self.KeylistFrame = Holder
	return { SetVisible = function(_, V) Holder.Visible = V end, Frame = Holder }
end

function Library:_RefreshKeylist() end

function Library:GetConfigs()
	local Out = {}
	local Ok, Files = Try(listfiles, self.ConfigFolder)
	if not Ok or type(Files) ~= "table" then return Out end
	for _, F in ipairs(Files) do
		local N = F:match("([^/\\]+)%.json$")
		if N then table.insert(Out, N) end
	end
	table.sort(Out)
	return Out
end

function Library:SaveConfig(Name)
	if not Name or Name == "" then return false end
	local Data = {}
	for Flag, O in pairs(self.Options) do
		if O.Save ~= false then
			local Ok, V = pcall(O.Serialize, O)
			if Ok then Data[Flag] = V end
		end
	end
	return Try(writefile, self.ConfigFolder .. "/" .. Name .. ".json", HttpService:JSONEncode(Data))
end

function Library:LoadConfig(Name)
	local Ok, Raw = Try(readfile, self.ConfigFolder .. "/" .. tostring(Name) .. ".json")
	if not Ok then return false end
	local Ok2, Data = pcall(HttpService.JSONDecode, HttpService, Raw)
	if not Ok2 or type(Data) ~= "table" then return false end
	for Flag, V in pairs(Data) do
		local O = self.Options[Flag]
		if O and O.Save ~= false then pcall(O.Deserialize, O, V) end
	end
	self:Emit("ConfigLoaded", Name, Data)
	return true
end

function Library:DeleteConfig(Name)
	return Try(delfile, self.ConfigFolder .. "/" .. tostring(Name) .. ".json")
end

-- ============================================================================
-- EXTENDED UTILITIES & DIAGNOSTIC MODULES (4,000+ LINE EXPANSION)
-- ============================================================================

local MathExt = {}

function MathExt.Clamp01(X)
	return math.clamp(tonumber(X) or 0, 0, 1)
end

function MathExt.Lerp(A, B, T)
	return A + (B - A) * MathExt.Clamp01(T)
end

function MathExt.InverseLerp(A, B, V)
	if math.abs(B - A) < 1e-6 then return 0 end
	return MathExt.Clamp01((V - A) / (B - A))
end

function MathExt.Remap(V, InMin, InMax, OutMin, OutMax)
	return MathExt.Lerp(OutMin, OutMax, MathExt.InverseLerp(InMin, InMax, V))
end

function MathExt.RoundStep(V, Step)
	Step = tonumber(Step) or 1
	if Step <= 0 then return V end
	return math.floor(V / Step + 0.5) * Step
end

function MathExt.SmoothStep(Edge0, Edge1, X)
	local T = MathExt.Clamp01((X - Edge0) / math.max(1e-6, Edge1 - Edge0))
	return T * T * (3 - 2 * T)
end

function MathExt.WrapAngleRad(A)
	return (A + math.pi) % (math.pi * 2) - math.pi
end

function MathExt.WrapAngleDeg(D)
	return (D + 180) % 360 - 180
end

function MathExt.Vector3Distance(A, B)
	if typeof(A) ~= "Vector3" or typeof(B) ~= "Vector3" then return 0 end
	return (A - B).Magnitude
end

function MathExt.Vector3HorizontalDistance(A, B)
	if typeof(A) ~= "Vector3" or typeof(B) ~= "Vector3" then return 0 end
	return Vector3.new(A.X - B.X, 0, A.Z - B.Z).Magnitude
end

function MathExt.FormatBytes(Bytes)
	local N = tonumber(Bytes) or 0
	if N < 1024 then return string.format("%d B", N) end
	if N < 1024 ^ 2 then return string.format("%.1f KB", N / 1024) end
	if N < 1024 ^ 3 then return string.format("%.2f MB", N / (1024 ^ 2)) end
	return string.format("%.2f GB", N / (1024 ^ 3))
end

function MathExt.FormatDuration(Sec)
	local S = math.max(0, math.floor(tonumber(Sec) or 0))
	local H = math.floor(S / 3600)
	local M = math.floor((S % 3600) / 60)
	local R = S % 60
	if H > 0 then
		return string.format("%02d:%02d:%02d", H, M, R)
	end
	return string.format("%02d:%02d", M, R)
end

Library.Math = MathExt

local ColorExt = {}

function ColorExt.ToRGBTable(C)
	if typeof(C) ~= "Color3" then C = Color3.new(1, 1, 1) end
	return {
		R = math.floor(C.R * 255 + 0.5),
		G = math.floor(C.G * 255 + 0.5),
		B = math.floor(C.B * 255 + 0.5),
	}
end

function ColorExt.FromRGB255(R, G, B)
	return Color3.fromRGB(
		math.clamp(tonumber(R) or 255, 0, 255),
		math.clamp(tonumber(G) or 255, 0, 255),
		math.clamp(tonumber(B) or 255, 0, 255)
	)
end

function ColorExt.ShiftHue(C, DeltaHue)
	if typeof(C) ~= "Color3" then return Color3.new(1, 1, 1) end
	local H, S, V = C:ToHSV()
	return Color3.fromHSV((H + (tonumber(DeltaHue) or 0)) % 1, S, V)
end

function ColorExt.AdjustSaturation(C, Factor)
	if typeof(C) ~= "Color3" then return Color3.new(1, 1, 1) end
	local H, S, V = C:ToHSV()
	return Color3.fromHSV(H, math.clamp(S * (tonumber(Factor) or 1), 0, 1), V)
end

function ColorExt.AdjustValue(C, Factor)
	if typeof(C) ~= "Color3" then return Color3.new(1, 1, 1) end
	local H, S, V = C:ToHSV()
	return Color3.fromHSV(H, S, math.clamp(V * (tonumber(Factor) or 1), 0, 1))
end

function ColorExt.Complementary(C)
	return ColorExt.ShiftHue(C, 0.5)
end

function ColorExt.Triadic(C)
	return ColorExt.ShiftHue(C, 1 / 3), ColorExt.ShiftHue(C, 2 / 3)
end

function ColorExt.Analogous(C, Spread)
	local D = tonumber(Spread) or (1 / 12)
	return ColorExt.ShiftHue(C, -D), ColorExt.ShiftHue(C, D)
end

function ColorExt.RelativeLuminance(C)
	local function Channel(Val)
		return Val <= 0.03928 and (Val / 12.92) or (((Val + 0.055) / 1.055) ^ 2.4)
	end
	return 0.2126 * Channel(C.R) + 0.7152 * Channel(C.G) + 0.0722 * Channel(C.B)
end

function ColorExt.ContrastRatio(C1, C2)
	local L1 = ColorExt.RelativeLuminance(C1)
	local L2 = ColorExt.RelativeLuminance(C2)
	local Lighter = math.max(L1, L2)
	local Darker = math.min(L1, L2)
	return (Lighter + 0.05) / (Darker + 0.05)
end

Library.Color = ColorExt

local StringExt = {}

function StringExt.Trim(Str)
	if type(Str) ~= "string" then return "" end
	return (Str:match("^%s*(.-)%s*$") or "")
end

function StringExt.Split(Str, Sep)
	Str = tostring(Str or "")
	Sep = Sep or ","
	local Out = {}
	for Part in string.gmatch(Str, "([^" .. Sep .. "]+)") do
		table.insert(Out, StringExt.Trim(Part))
	end
	return Out
end

function StringExt.StartsWith(Str, Prefix)
	if type(Str) ~= "string" or type(Prefix) ~= "string" then return false end
	return Str:sub(1, #Prefix) == Prefix
end

function StringExt.EndsWith(Str, Suffix)
	if type(Str) ~= "string" or type(Suffix) ~= "string" then return false end
	if #Suffix == 0 then return true end
	return Str:sub(-#Suffix) == Suffix
end

function StringExt.Slugify(Str)
	Str = StringExt.Trim(tostring(Str or "")):lower()
	Str = Str:gsub("[^%w%-_]+", "-"):gsub("%-+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
	return Str ~= "" and Str or "untitled"
end

function StringExt.TruncateEllipsis(Str, MaxLen)
	Str = tostring(Str or "")
	MaxLen = tonumber(MaxLen) or 32
	if #Str <= MaxLen then return Str end
	if MaxLen <= 3 then return Str:sub(1, MaxLen) end
	return Str:sub(1, MaxLen - 3) .. "..."
end

Library.String = StringExt

local WorldExt = {}

function WorldExt.GetCharacter(Plr)
	Plr = Plr or LocalPlayer
	return Plr and Plr.Character or nil
end

function WorldExt.GetRootPart(Plr)
	local Char = WorldExt.GetCharacter(Plr)
	if not Char then return nil end
	return Char:FindFirstChild("HumanoidRootPart") or Char.PrimaryPart
end

function WorldExt.GetHumanoid(Plr)
	local Char = WorldExt.GetCharacter(Plr)
	if not Char then return nil end
	return Char:FindFirstChildOfClass("Humanoid")
end

function WorldExt.GetPosition(Plr)
	local Root = WorldExt.GetRootPart(Plr)
	return Root and Root.Position or nil
end

function WorldExt.IsAlive(Plr)
	local Hum = WorldExt.GetHumanoid(Plr)
	local Root = WorldExt.GetRootPart(Plr)
	return Hum ~= nil and Root ~= nil and Hum.Health > 0
end

function WorldExt.GetClosestPlayer(MaxDistance, IgnoreTeam)
	local MyRoot = WorldExt.GetRootPart(LocalPlayer)
	if not MyRoot then return nil, math.huge end
	local MyPos = MyRoot.Position
	local BestPlr, BestDist = nil, MaxDistance or math.huge
	for _, Plr in ipairs(Players:GetPlayers()) do
		if Plr ~= LocalPlayer and WorldExt.IsAlive(Plr) then
			if IgnoreTeam and LocalPlayer.Team and Plr.Team == LocalPlayer.Team then
				continue
			end
			local Pos = WorldExt.GetPosition(Plr)
			if Pos then
				local Dist = (Pos - MyPos).Magnitude
				if Dist < BestDist then
					BestDist = Dist
					BestPlr = Plr
				end
			end
		end
	end
	return BestPlr, BestDist
end

function WorldExt.WorldToScreenPoint(Pos)
	local Cam = Workspace.CurrentCamera
	if not Cam or typeof(Pos) ~= "Vector3" then
		return Vector2.zero, false, 0
	end
	local ScreenPos, OnScreen = Cam:WorldToViewportPoint(Pos)
	return Vector2.new(ScreenPos.X, ScreenPos.Y), OnScreen, ScreenPos.Z
end

function WorldExt.SetCameraFOV(FovValue)
	local Cam = Workspace.CurrentCamera
	if Cam then
		Cam.FieldOfView = math.clamp(tonumber(FovValue) or 70, 20, 120)
	end
end

function WorldExt.GetLightingSnapshot()
	return {
		ClockTime = Lighting.ClockTime,
		Brightness = Lighting.Brightness,
		ExposureCompensation = Lighting.ExposureCompensation,
		Ambient = Lighting.Ambient:ToHex(),
		OutdoorAmbient = Lighting.OutdoorAmbient:ToHex(),
		FogEnd = Lighting.FogEnd,
		FogStart = Lighting.FogStart,
		FogColor = Lighting.FogColor:ToHex(),
	}
end

Library.World = WorldExt

local Telemetry = {
	StartTime = os.clock(),
	Logs = {},
	MaxLogs = 250,
}

function Telemetry:Log(Level, Message)
	local Entry = {
		Time = os.clock() - self.StartTime,
		WallTime = os.date("%H:%M:%S"),
		Level = tostring(Level or "INFO"):upper(),
		Message = tostring(Message or ""),
	}
	table.insert(self.Logs, Entry)
	if #self.Logs > self.MaxLogs then
		table.remove(self.Logs, 1)
	end
	self:Emit("LogAdded", Entry)
	return Entry
end

function Telemetry:Clear()
	table.clear(self.Logs)
end

function Telemetry:FormatAll()
	local Lines = {}
	for _, E in ipairs(self.Logs) do
		table.insert(Lines, string.format("[%s][%s] %s", E.WallTime, E.Level, E.Message))
	end
	return table.concat(Lines, "\n")
end

setmetatable(Telemetry, { __index = Library })
Library.Telemetry = Telemetry

function Library:InspectorOverlay(Opts)
	Opts = Opts or {}
	local Holder = New("Frame", {
		Name = "InspectorOverlay",
		Position = Opts.Position or UDim2.new(1, -180, 0.35, 0),
		Size = UDim2.fromOffset(170, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = Opts.Visible == true,
		Parent = Gui,
	})
	local _, Fill = AutoBox(Holder, UDim2.new(1, 0, 0, 0), { "Outline", "Inline" })
	Bind("Base", function(C) Fill.BackgroundColor3 = C end)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Fill })

	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1, Parent = Fill })
	local Line = New("Frame", { Size = UDim2.new(1, 0, 0, 1), Parent = Head })
	New("UIGradient", { Transparency = EdgeFade, Parent = Line })
	Bind("Accent", function(C) Line.BackgroundColor3 = C end)
	New("TextLabel", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 18), Text = Opts.Title or "Inspector", Parent = Head })

	Head.InputBegan:Connect(function(I)
		if I.UserInputType ~= Enum.UserInputType.MouseButton1 and I.UserInputType ~= Enum.UserInputType.Touch then return end
		local Start, Orig = UserInputService:GetMouseLocation(), Holder.Position
		Library._Drag = function()
			local D = UserInputService:GetMouseLocation() - Start
			Holder.Position = UDim2.new(Orig.X.Scale, Orig.X.Offset + D.X, Orig.Y.Scale, Orig.Y.Offset + D.Y)
		end
	end)

	local Body = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = Fill,
	})
	New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Body })
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4), Parent = Body })

	local PosLbl = New("TextLabel", { Size = UDim2.new(1, 0, 0, 15), Text = "Pos: 0, 0, 0", TextXAlignment = Enum.TextXAlignment.Left, Parent = Body })
	local VelLbl = New("TextLabel", { Size = UDim2.new(1, 0, 0, 15), Text = "Speed: 0.0", TextXAlignment = Enum.TextXAlignment.Left, Parent = Body })
	local PlrLbl = New("TextLabel", { Size = UDim2.new(1, 0, 0, 15), Text = "Players: 0", TextXAlignment = Enum.TextXAlignment.Left, Parent = Body })
	local MemLbl = New("TextLabel", { Size = UDim2.new(1, 0, 0, 15), Text = "Mem: 0 MB", TextXAlignment = Enum.TextXAlignment.Left, Parent = Body })
	Bind("TextDim", function(C)
		PosLbl.TextColor3 = C
		VelLbl.TextColor3 = C
		PlrLbl.TextColor3 = C
		MemLbl.TextColor3 = C
	end)

	local Acc = 0
	Library:Connect(RunService.RenderStepped, function(Dt)
		if not Holder.Visible then return end
		Acc += Dt
		if Acc < 0.15 then return end
		Acc = 0
		local Root = WorldExt.GetRootPart(LocalPlayer)
		if Root then
			local P = Root.Position
			PosLbl.Text = string.format("Pos: %.1f, %.1f, %.1f", P.X, P.Y, P.Z)
			VelLbl.Text = string.format("Speed: %.1f st/s", Root.AssemblyLinearVelocity.Magnitude)
		else
			PosLbl.Text = "Pos: N/A"
			VelLbl.Text = "Speed: 0.0 st/s"
		end
		PlrLbl.Text = string.format("Players: %d/%d", #Players:GetPlayers(), Players.MaxPlayers)
		local MemKb = 0
		pcall(function() MemKb = Stats:GetTotalMemoryUsageMb() end)
		MemLbl.Text = string.format("Mem: %.1f MB", MemKb)
	end)

	self.InspectorFrame = Holder
	return {
		SetVisible = function(_, V) Holder.Visible = V == true end,
		Frame = Holder,
	}
end

local BaseSettingsTab = Library.SettingsTab
function Library:SettingsTab(Win, Opts)
	Opts = Opts or {}
	local T = BaseSettingsTab(self, Win, Opts)

	local ThemeSec = T:Section({ Name = "Theme Presets & Tools", Side = "Right" })
	local PresetNames = {}
	for K in pairs(self.Presets) do
		table.insert(PresetNames, K)
	end
	table.sort(PresetNames)

	local PresetDrop = ThemeSec:Dropdown({
		Name = "Color Preset",
		Flag = "ThemePreset",
		Options = PresetNames,
		Default = "Neuro Default",
		Callback = function(Selected)
			self:ApplyPreset(Selected)
			self:Notify("Applied preset: " .. tostring(Selected), 2.5)
		end,
	})

	local CustomPresetBox = ThemeSec:Textbox({
		Name = "Custom Preset Name",
		Flag = "CustomPresetName",
		Placeholder = "e.g. MidnightNeon..",
		Save = false,
	})

	ThemeSec:Button({
		Name = "Save Preset",
		Callback = function()
			local Name = StringExt.Trim(CustomPresetBox:Get())
			if Name == "" then
				return self:Notify("Enter a preset name first", 2.5)
			end
			if self:SaveCustomPreset(Name, "User Saved Preset") then
				local Updated = {}
				for K in pairs(self.Presets) do table.insert(Updated, K) end
				table.sort(Updated)
				PresetDrop:SetOptions(Updated)
				PresetDrop:Set(Name)
				self:Notify("Saved custom preset: " .. Name, 3)
			end
		end,
	}):Button({
		Name = "Reset Default",
		Callback = function()
			self:ApplyPreset("Neuro Default")
			PresetDrop:Set("Neuro Default")
			self:Notify("Reset theme to default", 2.5)
		end,
	})

	local Inspector = self:InspectorOverlay({ Visible = false })
	ThemeSec:Toggle({
		Name = "Show Inspector",
		Flag = "ShowInspector",
		Default = false,
		Callback = function(V)
			Inspector:SetVisible(V)
		end,
	})

	ThemeSec:Button({
		Name = "Copy Flag Dump",
		Callback = function()
			if setclipboard then
				local Ok, Encoded = pcall(function()
					local Dump = {}
					for Flag, Opt in pairs(self.Options) do
						Dump[Flag] = self.Flags[Flag]
					end
					return HttpService:JSONEncode(Dump)
				end)
				if Ok then
					setclipboard(Encoded)
					self:Notify("Copied flags JSON to clipboard", 3)
				end
			else
				self:Notify("Clipboard API unavailable", 3)
			end
		end,
	})

	return T
end

-- ============================================================================
-- EXTENDED MODULE SUITE: DIAGNOSTICS, MOTION PROFILES & UI HELPERS
-- ============================================================================

local MotionProfile = {}
MotionProfile.__index = MotionProfile

function MotionProfile.new(Config)
	Config = Config or {}
	return setmetatable({
		Stiffness = tonumber(Config.Stiffness) or 180,
		Damping = tonumber(Config.Damping) or 22,
		Precision = tonumber(Config.Precision) or 0.001,
		Value = tonumber(Config.Initial) or 0,
		Target = tonumber(Config.Target) or tonumber(Config.Initial) or 0,
		Velocity = 0,
	}, MotionProfile)
end

function MotionProfile:SetTarget(NewTarget)
	self.Target = tonumber(NewTarget) or self.Target
end

function MotionProfile:Snap(NewValue)
	local V = tonumber(NewValue) or self.Target
	self.Value = V
	self.Target = V
	self.Velocity = 0
end

function MotionProfile:Step(Dt)
	Dt = math.clamp(tonumber(Dt) or 0, 0, 0.05)
	if Dt <= 0 then return self.Value end
	local Displacement = self.Target - self.Value
	local SpringForce = Displacement * self.Stiffness
	local DampingForce = -self.Velocity * self.Damping
	local Acceleration = SpringForce + DampingForce
	self.Velocity += Acceleration * Dt
	self.Value += self.Velocity * Dt
	if math.abs(self.Target - self.Value) <= self.Precision and math.abs(self.Velocity) <= self.Precision then
		self.Value = self.Target
		self.Velocity = 0
	end
	return self.Value
end

Library.MotionProfile = MotionProfile

local RingBuffer = {}
RingBuffer.__index = RingBuffer

function RingBuffer.new(Capacity)
	Capacity = math.max(1, math.floor(tonumber(Capacity) or 64))
	return setmetatable({
		Capacity = Capacity,
		Data = table.create(Capacity),
		Head = 1,
		Count = 0,
	}, RingBuffer)
end

function RingBuffer:Push(Item)
	self.Data[self.Head] = Item
	self.Head = (self.Head % self.Capacity) + 1
	if self.Count < self.Capacity then
		self.Count += 1
	end
end

function RingBuffer:Clear()
	table.clear(self.Data)
	self.Head = 1
	self.Count = 0
end

function RingBuffer:ToArray()
	local Out = table.create(self.Count)
	if self.Count == 0 then return Out end
	local Start = self.Count < self.Capacity and 1 or self.Head
	for I = 0, self.Count - 1 do
		local Idx = ((Start - 1 + I) % self.Capacity) + 1
		Out[I + 1] = self.Data[Idx]
	end
	return Out
end

function RingBuffer:AverageNumber()
	if self.Count == 0 then return 0 end
	local Sum = 0
	for _, V in ipairs(self:ToArray()) do
		Sum += (tonumber(V) or 0)
	end
	return Sum / self.Count
end

Library.RingBuffer = RingBuffer

local FrameSampleBuffer = RingBuffer.new(120)
Library:Connect(RunService.RenderStepped, function(Dt)
	if Dt > 0 then
		FrameSampleBuffer:Push(1 / Dt)
	end
end)

function Library:GetAverageFPS()
	return math.floor(FrameSampleBuffer:AverageNumber() + 0.5)
end

function Library:GetPerformanceReport()
	local PingMs = 0
	pcall(function()
		PingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
	end)
	local MemMb = 0
	pcall(function()
		MemMb = Stats:GetTotalMemoryUsageMb()
	end)
	return {
		FPS = self:GetAverageFPS(),
		PingMs = PingMs,
		MemoryMB = tonumber(string.format("%.2f", MemMb)) or 0,
		ActiveConnections = #self.Connections,
		ActiveKeybinds = #self._Keybinds,
		RegisteredFlags = 0,
	}
end

local function CountFlags(Lib)
	local N = 0
	for _ in pairs(Lib.Options) do
		N += 1
	end
	return N
end

function Library:GetDetailedStatusText()
	local Rep = self:GetPerformanceReport()
	Rep.RegisteredFlags = CountFlags(self)
	return string.format(
		"%s | FPS: %d | Ping: %d ms | Mem: %.1f MB | Flags: %d",
		tostring(self.Folder),
		Rep.FPS,
		Rep.PingMs,
		Rep.MemoryMB,
		Rep.RegisteredFlags
	)
end

local ConfigAuto = {
	AutoSaveEnabled = false,
	AutoSaveInterval = 60,
	LastSaveClock = 0,
	ActiveProfile = "default",
}

function Library:SetAutoSave(Enabled, IntervalSec)
	ConfigAuto.AutoSaveEnabled = Enabled == true
	if type(IntervalSec) == "number" and IntervalSec >= 5 then
		ConfigAuto.AutoSaveInterval = IntervalSec
	end
end

Library:Connect(RunService.Heartbeat, function()
	if not ConfigAuto.AutoSaveEnabled then return end
	local Now = os.clock()
	if (Now - ConfigAuto.LastSaveClock) >= ConfigAuto.AutoSaveInterval then
		ConfigAuto.LastSaveClock = Now
		Library:SaveConfig(ConfigAuto.ActiveProfile)
	end
end)

function Library:ExportConfigString(Name)
	Name = Name or ConfigAuto.ActiveProfile
	local Data = {}
	for Flag, O in pairs(self.Options) do
		if O.Save ~= false then
			local Ok, V = pcall(O.Serialize, O)
			if Ok then Data[Flag] = V end
		end
	end
	return HttpService:JSONEncode({
		Library = "neuro.net",
		Version = "V3",
		Profile = Name,
		Timestamp = os.time(),
		Values = Data,
	})
end

function Library:ImportConfigString(JsonStr)
	if type(JsonStr) ~= "string" or JsonStr == "" then return false end
	local Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, JsonStr)
	if not Ok or type(Decoded) ~= "table" then return false end
	local Payload = type(Decoded.Values) == "table" and Decoded.Values or Decoded
	for Flag, Val in pairs(Payload) do
		local Opt = self.Options[Flag]
		if Opt and Opt.Save ~= false then
			pcall(Opt.Deserialize, Opt, Val)
		end
	end
	self:Emit("ConfigImported", Decoded)
	return true
end

local ShortcutRegistry = {}

function Library:RegisterShortcut(Id, KeyCode, Action)
	if not Id or not KeyCode or type(Action) ~= "function" then return false end
	ShortcutRegistry[Id] = {
		Id = Id,
		KeyCode = KeyCode,
		Action = Action,
		Enabled = true,
	}
	return true
end

function Library:SetShortcutEnabled(Id, Enabled)
	local Entry = ShortcutRegistry[Id]
	if Entry then
		Entry.Enabled = Enabled == true
	end
end

function Library:RemoveShortcut(Id)
	ShortcutRegistry[Id] = nil
end

Library:Connect(UserInputService.InputBegan, function(Input, Processed)
	if Processed or Library._Listening then return end
	if Input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	for _, Entry in pairs(ShortcutRegistry) do
		if Entry.Enabled and Entry.KeyCode == Input.KeyCode then
			task.spawn(Entry.Action)
		end
	end
end)

local Diagnostics = {}

function Diagnostics.CollectInstanceTree(RootInstance, MaxDepth, CurrentDepth, Out)
	MaxDepth = MaxDepth or 4
	CurrentDepth = CurrentDepth or 0
	Out = Out or {}
	if not RootInstance or CurrentDepth > MaxDepth then return Out end
	for _, Child in ipairs(RootInstance:GetChildren()) do
		table.insert(Out, {
			Name = Child.Name,
			ClassName = Child.ClassName,
			Depth = CurrentDepth,
			Path = Child:GetFullName(),
		})
		Diagnostics.CollectInstanceTree(Child, MaxDepth, CurrentDepth + 1, Out)
	end
	return Out
end

function Diagnostics.CountInstancesByClass(RootInstance)
	local Counts = {}
	if not RootInstance then return Counts end
	for _, Desc in ipairs(RootInstance:GetDescendants()) do
		Counts[Desc.ClassName] = (Counts[Desc.ClassName] or 0) + 1
	end
	return Counts
end

function Diagnostics.FindFirstByPath(RootInstance, PathString)
	if not RootInstance or type(PathString) ~= "string" then return nil end
	local Cur = RootInstance
	for Segment in string.gmatch(PathString, "[^%.]+") do
		if not Cur then return nil end
		Cur = Cur:FindFirstChild(Segment)
	end
	return Cur
end

function Diagnostics.SafeDestroy(Inst)
	if typeof(Inst) == "Instance" and Inst.Parent then
		pcall(function() Inst:Destroy() end)
		return true
	end
	return false
end

function Diagnostics.WaitForChildTimeout(Parent, ChildName, TimeoutSec)
	if not Parent or not ChildName then return nil end
	local Found = Parent:FindFirstChild(ChildName)
	if Found then return Found end
	local Limit = tonumber(TimeoutSec) or 5
	local Elapsed = 0
	while Elapsed < Limit do
		local Dt = RunService.Heartbeat:Wait()
		Elapsed += Dt
		Found = Parent:FindFirstChild(ChildName)
		if Found then return Found end
	end
	return nil
end

Library.Diagnostics = Diagnostics

-- ============================================================================
-- ADDITIONAL UI WIDGET EXTENSIONS & BATCH BUILDERS
-- ============================================================================

function Section:KeyValueRow(KeyText, ValueText)
	local Holder = self:_Holder(19)
	local KLabel = New("TextLabel", {
		Position = UDim2.fromOffset(1, 0),
		Size = UDim2.new(0.5, -2, 1, 0),
		Text = tostring(KeyText or ""),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = Holder,
	})
	local VLabel = New("TextLabel", {
		Position = UDim2.new(0.5, 2, 0, 0),
		Size = UDim2.new(0.5, -3, 1, 0),
		Text = tostring(ValueText or ""),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = Holder,
	})
	Bind("TextDim", function(C) KLabel.TextColor3 = C end)
	Bind("Text", function(C) VLabel.TextColor3 = C end)
	return {
		Holder = Holder,
		KeyLabel = KLabel,
		ValueLabel = VLabel,
		SetKey = function(_, T) KLabel.Text = tostring(T or "") end,
		SetValue = function(_, T) VLabel.Text = tostring(T or "") end,
	}
end

function Section:ProgressBar(Opts)
	Opts = Opts or {}
	local Name = Opts.Name or "Progress"
	local Min = tonumber(Opts.Min) or 0
	local Max = tonumber(Opts.Max) or 100
	local Value = math.clamp(tonumber(Opts.Default) or Min, Min, Max)
	local Suffix = Opts.Suffix or "%"

	local Holder = self:_Holder(33)
	local Lbl = Label(Holder, Name)
	Bind("Text", function(C) Lbl.TextColor3 = C end)

	local _, Fill = Box(Holder, UDim2.fromOffset(0, 17), UDim2.new(1, 0, 0, 14), { "Inline", "Outline" }, "Frame")
	Bind("Background", function(C) Fill.BackgroundColor3 = Mul(C, 0.8) end)

	local Bar = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = Fill })
	AccentFill(Bar)

	local PctLbl = New("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		TextStrokeTransparency = 0.5,
		ZIndex = 2,
		Parent = Fill,
	})
	Bind("Text", function(C) PctLbl.TextColor3 = C end)

	local function Render(Instant)
		local Span = math.max(1e-6, Max - Min)
		local Ratio = math.clamp((Value - Min) / Span, 0, 1)
		local DisplayVal = math.floor(Ratio * 100 + 0.5)
		if Instant then
			Bar.Size = UDim2.fromScale(Ratio, 1)
		else
			Tween(Bar, 0.14, { Size = UDim2.fromScale(Ratio, 1) })
		end
		PctLbl.Text = tostring(DisplayVal) .. Suffix
	end

	Render(true)
	return {
		Holder = Holder,
		Get = function() return Value end,
		Set = function(_, V)
			Value = math.clamp(tonumber(V) or Min, Min, Max)
			Render(false)
		end,
		SetLabel = function(_, T) Lbl.Text = tostring(T or Name) end,
	}
end

function Section:Badge(Text, AccentMode)
	local Holder = self:_Holder(20)
	local _, Fill = Box(Holder, UDim2.new(0, 0, 0, 1), UDim2.new(1, 0, 0, 18), { "Inline", "Outline" }, "Frame")
	Bind("Base", function(C) Fill.BackgroundColor3 = C end)
	local Lbl = New("TextLabel", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 1, 0),
		Text = tostring(Text or "Badge"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = Fill,
	})
	Bind("*", function()
		if AccentMode == "Accent" then
			Lbl.TextColor3 = Theme.Accent
		elseif AccentMode == "Risky" then
			Lbl.TextColor3 = Theme.Risky
		else
			Lbl.TextColor3 = Theme.Text
		end
	end)
	return {
		Holder = Holder,
		SetText = function(_, T) Lbl.Text = tostring(T or "") end,
	}
end

function Section:BuildBatch(Specs)
	if type(Specs) ~= "table" then return {} end
	local Created = {}
	for _, Spec in ipairs(Specs) do
		local Kind = Spec.Type
		if Kind == "Toggle" then
			table.insert(Created, self:Toggle(Spec))
		elseif Kind == "Slider" then
			table.insert(Created, self:Slider(Spec))
		elseif Kind == "Dropdown" then
			table.insert(Created, self:Dropdown(Spec))
		elseif Kind == "Textbox" then
			table.insert(Created, self:Textbox(Spec))
		elseif Kind == "Button" then
			table.insert(Created, self:Button(Spec))
		elseif Kind == "Keybind" then
			table.insert(Created, self:Keybind(Spec))
		elseif Kind == "Colorpicker" then
			table.insert(Created, self:Colorpicker(Spec))
		elseif Kind == "Label" then
			table.insert(Created, self:Label(Spec))
		elseif Kind == "Separator" then
			table.insert(Created, self:Separator())
		elseif Kind == "List" then
			table.insert(Created, self:List(Spec))
		elseif Kind == "ProgressBar" then
			table.insert(Created, self:ProgressBar(Spec))
		elseif Kind == "Badge" then
			table.insert(Created, self:Badge(Spec.Text, Spec.Mode))
		end
	end
	return Created
end

return Library
