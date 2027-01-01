-- Mets ta NOUVELLE clé ici, avant tout le reste (ne la partage à personne) :
getgenv().GROQ_API_KEY = "gsk_TA_NOUVELLE_CLE"
-- =====================================================================
--  CODE REDEEMER · GUI dorée (style Saint)
--  Détection PlayerGui · saisie · redeem · résultat · webhook · son
-- =====================================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
local MaterialService = game:GetService("MaterialService")
local StarterGui = game:GetService("StarterGui")
local PlayerGui = LP:WaitForChild("PlayerGui")
local request = request or http_request or (syn and syn.request)
local getconns = getconnections or (debug and debug.getconnections)

-- ============ CONFIG ============
local CONFIG = {
	webhook = "",                                     -- URL webhook Discord (vide = pas de notif)
	successSound = "rbxassetid://139648217303522",
	customSound = "noxis success.mp3",                -- fichier local prioritaire s'il existe
	autoRedeem = true,
	autoStart = true,
	keybind = Enum.KeyCode.F,
	combinative = true,                               -- assemble les morceaux avant de valider
	submitAfter = 5,                                  -- secondes avant la validation (0-30)
	riddle = true,                                    -- met en pause si une énigme est détectée
	safeRiddle = true,                                -- ne redeem pas les codes liés à une énigme
	maxCodes = 5,                                     -- s'arrête après ce nombre de redeem réussis
	maxParts = 4,
	apiKey = (getgenv and getgenv().GROQ_API_KEY) or "",
	source = "remote", -- "top" = TopNotification, "remote" = OnClientEvent (Notify)
	workerUrl = "https://royal-frog-1c3d.demirhan-baran3005.workers.dev", -- proxy IA (remplace la clé directe)
	aiModel = "llama-3.3-70b-versatile",
}
local SENT_FILE = "saint_redeemer_sent.json"
local SETTINGS_FILE = "saint_redeemer_settings.json"
pcall(function()
	if isfile and isfile(SETTINGS_FILE) then
		local saved = HttpService:JSONDecode(readfile(SETTINGS_FILE))
		if type(saved.autoStart) == "boolean" then CONFIG.autoStart = saved.autoStart end
	end
end)

-- ============ COULEURS ============
local GOLD = Color3.fromRGB(226, 184, 62)
local GOLD_DIM = Color3.fromRGB(120, 96, 36)
local BG = Color3.fromRGB(18, 18, 20)
local BG2 = Color3.fromRGB(28, 28, 32)
local TXT = Color3.fromRGB(235, 232, 222)
local MUTED = Color3.fromRGB(150, 148, 140)
local ON = Color3.fromRGB(77, 214, 102)
local OFF = Color3.fromRGB(70, 70, 76)
local RED = Color3.fromRGB(232, 92, 92)

-- ============ BOOST FPS (extrait de BRN_Code_fixed) ============
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local lp = LP
local Workspace = workspace
local fpsFlags = {
	{"DFFlagTextureQualityOverrideEnabled","True"},
	{"DFIntTextureQualityOverride","0"},
	{"FIntDebugTextureManagerSkipMips","7"},
	{"DFIntDebugFRMQualityLevelOverride","1"},
	{"FIntDebugForceMSAASamples","1"},
	{"FIntFRMMaxGrassDistance","0"},
	{"FIntFRMMinGrassDistance","0"},
	{"FIntRobloxGuiBlurIntensity","0"},
	{"FIntRenderLocalLightFadeInMs","0"},
	{"DFIntAnimationLodFacsDistanceMin","0"},
	{"DFIntAnimationLodFacsDistanceMax","0"},
	{"DFIntAnimationLodFacsVisibilityDenominator","0"},
	{"FFlagFastGPULightCulling3","True"},
	{"FFlagCacheTextBoundsInGuiText","True"},
	{"FFlagDisablePostFx","True"},
	{"FIntRenderShadowIntensity","0"},
	{"FIntRenderShadowmapBias","0"},
	{"FIntRenderMaxShadowAtlasUsageBeforeDownscale","80"},
	{"FIntRenderShadowMapDepthCacheMemLimit","192"},
	{"FFlagRenderAllocateShadowMapResourcesOnDemand","True"},
	{"FIntRenderLocalLightUpdatesMax","1"},
	{"FIntRenderLocalLightUpdatesMin","1"},
	{"DFFlagDebugPauseVoxelizer","True"},
	{"FFlagDebugForceFSMCPULightCulling","True"},
	{"FFlagGlobalWindRendering","False"},
	{"FFlagGlobalWindActivated","False"},
	{"FIntRenderGrassDetailStrands","0"},
	{"FIntGrassMovementReducedMotionFactor","0"},
	{"DFIntCSGLevelOfDetailSwitchingDistance","0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL12","0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL23","0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL34","0"},
	{"TextureQualityOverrideEnabled","True"},
	{"TextureQualityOverride","1"},
	{"FIntUITextureMaxRenderTextureSize","1024"},
	{"FIntTerrainOTAMaxTextureSize","1024"},
	{"FIntDefaultMeshCacheSizeMB","256"},
	{"DFIntDebugRestrictGCDistance","1"},
	{"DFFlagOptimizePartsInPart","True"},
	{"DFFlagDebugPerfMode","True"},
	{"DFIntTaskSchedulerTargetFps","240"},
	{"FFlagTaskSchedulerLimitTargetFpsTo2402","False"},
	{"FFlagGameBasicSettingsFramerateCap5","False"},
	{"FFlagBaseThreadPoolUseRuntime2","True"},
	{"FIntTaskSchedulerAutoThreadLimit","6"},
	{"FIntTaskSchedulerAsyncTasksMinimumThreadCount","2"},
	{"FIntOcclusionWorkerThreadCount","5"},
	{"FFlagRenderGpuTextureCompressor","True"},
	{"DFIntRenderingEngineMaxFrameTimeMs","0"},
	{"DFFlagSkipHighResolutiontextureMipsOnLowMemoryDevices","True"},
	{"DFFlagSkipHighResolutiontextureMipsOnLowMemoryDevices2","True"},
	{"DFFlagDebugRenderForceTechnologyVoxel","True"},
	{"FFlagDebugSkyGray","True"},
	{"FFlagDebugDisableOTAMaterialTexture","True"},
	{"FFlagDebugRenderingSetDeterministic","False"},
	{"FIntRenderGrassHeightScaler","0"},
	{"FFlagSkyUseTextureCompression","True"},
	{"FFlagRenderSkipSkyLightingUpdate","True"},
	{"DFIntTextureCompositorActiveJobs","1"},
	{"FIntMeshContentProviderForceCacheSize","268435456"},
	{"FFlagDisableDynamicHeads","True"},
	{"FFlagEnableAvatarDetailReduction","True"},
	{"FFlagMaterialManagerSkipLoad","True"},
	{"FFlagUseNewPlayerListFrameLimiter","True"},
	{"FIntEmotesMenuUpdateRateMs","1000"},
	{"FIntAnimationClipCacheLifetimeSec","30"},
	{"FFlagDisableAnimationsFromOffScreen","True"},
	{"DFIntPhysicsDecompForceUpgradeVersion","0"},
	{"DFIntSimBroadPhaseCacheSize","2048"},
	{"FFlagAdaptiveStreamingOptimization","True"},
	{"DFIntGraphicsOptimizationModeMaxFrameTimeTargetMs","6"},
	{"DFIntGraphicsOptimizationModeMinFrameTimeTargetMs","4"},
	{"FIntGraphicsOptimizationModeFRMFrameRateTarget","240"},
	{"FFlagGraphicsOptimizationMode","True"},
	{"DFIntPerformanceControlFrameTimeMax","99999"},
	{"FIntFramerateTargetFloor","240"},
}

----------------------------------------------------------------------
-- PERFORMANCE FONCTIONS
----------------------------------------------------------------------
local PERF = {}
local jumps, speed, setJumps, setSpeed

do
local flagOriginal = {}
local function applyFlags(list, on)
	local setter = (typeof(setfflag) == "function" and setfflag) or (typeof(setfflags) == "function" and setfflags) or nil
	if not setter then return false end
	local count = 0
	for _, f in ipairs(list) do
		local name, value = f[1], f[2]
		if on then
			if flagOriginal[name] == nil and typeof(getfflag) == "function" then
				local ok, v = pcall(getfflag, name)
				if ok and v ~= nil then flagOriginal[name] = tostring(v) end
			end
			if pcall(setter, name, value) then count += 1 end
		else
			local o = flagOriginal[name]
			if o ~= nil and pcall(setter, name, o) then count += 1 end
		end
	end
	return count > 0
end
PERF.applyFlags = applyFlags

local function isEffect(d)
	return d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")
end

local fps = {on=false, saved={}, conn=nil}
local function setFpsBoost(on)
	fps.on = on
	if on then
		pcall(function()
			fps.quality = settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		pcall(function()
			fps.shadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
		end)
		pcall(function()
			fps.decoration = workspace.Terrain.Decoration
			workspace.Terrain.Decoration = false
		end)
		if typeof(setfpscap) == "function" then
			if typeof(getfpscap) == "function" then pcall(function() fps.cap = getfpscap() end) end
			pcall(setfpscap, 240)
		end
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") then fps.saved[v] = v.Enabled; v.Enabled = false end
		end
		fps.conn = workspace.DescendantAdded:Connect(function(d)
			if fps.on and isEffect(d) then d.Enabled = false end
		end)
		task.spawn(function()
			local n = 0
			for _, d in ipairs(workspace:GetDescendants()) do
				if not fps.on then break end
				if isEffect(d) then
					if fps.saved[d] == nil then fps.saved[d] = d.Enabled end
					d.Enabled = false
				end
				n += 1
				if n % 400 == 0 then task.wait(0.001) end
			end
		end)
	else
		if fps.conn then fps.conn:Disconnect(); fps.conn = nil end
		if fps.cap and typeof(setfpscap) == "function" then pcall(setfpscap, fps.cap); fps.cap = nil end
		pcall(function()
			if fps.quality then settings().Rendering.QualityLevel = fps.quality end
			if fps.shadows ~= nil then Lighting.GlobalShadows = fps.shadows end
			if fps.decoration ~= nil then workspace.Terrain.Decoration = fps.decoration end
		end)
		for inst, was in pairs(fps.saved) do
			pcall(function() inst.Enabled = was end)
		end
		fps.saved = {}
	end
	return applyFlags(fpsFlags, on)
end
PERF.fps = fps
PERF.setFpsBoost = setFpsBoost

local lag = {on=false, orig=setmetatable({},{__mode="k"}), conn=nil, env={}, token=0}
local function lagStrip(d)
	if d:IsA("BasePart") then
		if d:IsA("Terrain") then return end
		if lag.orig[d] == nil then lag.orig[d] = {Material=d.Material, Reflectance=d.Reflectance, CastShadow=d.CastShadow} end
		d.Material = Enum.Material.SmoothPlastic
		d.Reflectance = 0
		d.CastShadow = false
	elseif d:IsA("Decal") or d:IsA("Texture") then
		if lag.orig[d] == nil then lag.orig[d] = {Transparency=d.Transparency} end
		d.Transparency = 1
	elseif d:IsA("Light") or isEffect(d) then
		if lag.orig[d] == nil then lag.orig[d] = {Enabled=d.Enabled} end
		d.Enabled = false
	end
end
local function lagSweep(token)
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if not lag.on or token ~= lag.token then return end
		pcall(lagStrip, d)
		n += 1
		if n % 300 == 0 then task.wait() end
	end
end
local function setExtremeAntiLag(on)
	lag.on = on; lag.token += 1
	if on then
		local token = lag.token
		pcall(function()
			lag.env.quality = settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		pcall(function()
			lag.env.shadows = Lighting.GlobalShadows
			lag.env.fogEnd = Lighting.FogEnd
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e8
		end)
		pcall(function()
			local t = workspace.Terrain
			lag.env.water = {t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency}
			lag.env.decoration = t.Decoration
			t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency = 0,0,0,1
			t.Decoration = false
		end)
		for _, v in ipairs(Lighting:GetChildren()) do
			pcall(function()
				if v:IsA("PostEffect") then
					if lag.orig[v] == nil then lag.orig[v] = {Enabled=v.Enabled} end
					v.Enabled = false
				elseif v:IsA("Atmosphere") then
					if lag.orig[v] == nil then lag.orig[v] = {Density=v.Density, Haze=v.Haze} end
					v.Density, v.Haze = 0, 0
				end
			end)
		end
		pcall(function()
			if typeof(sethiddenproperty) == "function" and typeof(gethiddenproperty) == "function" then
				lag.env.tech = gethiddenproperty(Lighting, "Technology")
				sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
			end
		end)
		pcall(function()
			lag.env.meshDetail = settings().Rendering.MeshPartDetailLevel
			settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
		end)
		pcall(function()
			if workspace.StreamingEnabled then
				lag.env.streamRadius = workspace.StreamingTargetRadius
				workspace.StreamingTargetRadius = math.min(workspace.StreamingTargetRadius, 128)
			end
		end)
		pcall(function()
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= lp and pl.Character then
					local hum = pl.Character:FindFirstChildOfClass("Humanoid")
					if hum then hum.NameDisplayDistance = 0; hum.HealthDisplayDistance = 0 end
				end
			end
		end)
		if typeof(setfpscap) == "function" then pcall(setfpscap, 240) end
		lag.conn = workspace.DescendantAdded:Connect(function(d)
			if lag.on then pcall(lagStrip, d) end
		end)
		task.spawn(lagSweep, token)
	else
		if lag.conn then lag.conn:Disconnect(); lag.conn = nil end
		pcall(function()
			if lag.env.quality then settings().Rendering.QualityLevel = lag.env.quality end
			if lag.env.shadows ~= nil then Lighting.GlobalShadows = lag.env.shadows end
			if lag.env.fogEnd ~= nil then Lighting.FogEnd = lag.env.fogEnd end
			local t, w = workspace.Terrain, lag.env.water
			if w then t.WaterWaveSize,t.WaterWaveSpeed,t.WaterReflectance,t.WaterTransparency = w[1],w[2],w[3],w[4] end
			if lag.env.decoration ~= nil then t.Decoration = lag.env.decoration end
		end)
		pcall(function()
			if lag.env.tech ~= nil then sethiddenproperty(Lighting, "Technology", lag.env.tech) end
			if lag.env.meshDetail then settings().Rendering.MeshPartDetailLevel = lag.env.meshDetail end
			if lag.env.streamRadius then workspace.StreamingTargetRadius = lag.env.streamRadius end
		end)
		pcall(function()
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= lp and pl.Character then
					local hum = pl.Character:FindFirstChildOfClass("Humanoid")
					if hum then hum.NameDisplayDistance = 100; hum.HealthDisplayDistance = 100 end
				end
			end
		end)
		task.spawn(function()
			local n = 0
			for inst, props in pairs(lag.orig) do
				for k, v in pairs(props) do pcall(function() inst[k] = v end) end
				lag.orig[inst] = nil
				n += 1
				if n % 300 == 0 then task.wait() end
			end
		end)
		lag.env = {}
	end
	return applyFlags(fpsFlags, on)
end
PERF.lag = lag
PERF.setExtremeAntiLag = setExtremeAntiLag

-- 3D OFF fiable : certains jeux/éléments remettent Set3dRenderingEnabled(true) tout seuls
-- après un court instant (c'est ce qui causait le flash noir 0.5s puis retour du ciel).
-- On force le flag à chaque frame ET on pose un vrai cache GUI noir par-dessus, qui lui
-- ne dépend d'aucun flag moteur et ne peut pas être "remis" par le jeu.
local blackScreen = {on=false, gui=nil, frame=nil, conn=nil}
local function ensureBlackScreenGui()
	if blackScreen.gui and blackScreen.gui.Parent then return blackScreen.gui, blackScreen.frame end
	local parent = game:GetService("CoreGui")
	pcall(function() if typeof(gethui) == "function" then parent = gethui() end end)
	local old = parent:FindFirstChild("BRN782K_BlackScreen")
	if old then pcall(old.Destroy, old) end
	local gui = Instance.new("ScreenGui")
	gui.Name = "BRN782K_BlackScreen"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	gui.Enabled = false
	local frame = Instance.new("Frame")
	frame.Name = "Black"
	frame.Size = UDim2.fromScale(1, 1)
	frame.Position = UDim2.fromScale(0, 0)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.ZIndex = 10
	frame.Parent = gui
	local tag = Instance.new("TextLabel")
	tag.Name = "Tag"
	tag.BackgroundTransparency = 1
	tag.AnchorPoint = Vector2.new(1, 1)
	tag.Position = UDim2.new(1, -8, 1, -6)
	tag.Size = UDim2.fromOffset(170, 18)
	tag.Font = Enum.Font.GothamBlack
	tag.TextSize = 12
	tag.TextColor3 = Color3.fromRGB(40, 40, 40)
	tag.TextXAlignment = Enum.TextXAlignment.Right
	tag.Text = "BRN Code — 3D OFF"
	tag.ZIndex = 11
	tag.Parent = frame
	pcall(function() gui.Parent = parent end)
	blackScreen.gui, blackScreen.frame = gui, frame
	return gui, frame
end
local function set3dRender(off)
	local ok = pcall(function() RunService:Set3dRenderingEnabled(not off) end)
	if not ok then return false end
	blackScreen.on = off
	if off then
		local gui, frame = ensureBlackScreenGui()
		gui.Enabled = true
		frame.BackgroundTransparency = 0
		if blackScreen.conn then blackScreen.conn:Disconnect() end
		blackScreen.conn = RunService.Heartbeat:Connect(function()
			if not blackScreen.on then return end
			-- reforce le flag + le cache à chaque frame, au cas où le jeu les remette
			pcall(function() RunService:Set3dRenderingEnabled(false) end)
			if blackScreen.gui and not blackScreen.gui.Enabled then blackScreen.gui.Enabled = true end
			if blackScreen.frame and blackScreen.frame.BackgroundTransparency ~= 0 then
				blackScreen.frame.BackgroundTransparency = 0
			end
		end)
	else
		if blackScreen.conn then blackScreen.conn:Disconnect(); blackScreen.conn = nil end
		if blackScreen.gui then blackScreen.gui.Enabled = false end
	end
	return true
end
PERF.set3dRender = set3dRender

local ex = {on=false, hidden={}, saved={}, conns={}, loop=0, core={}}
local function isCosmetic(d)
	return d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh")
end
local function hideCosmetic(d)
	if ex.on and ex.hidden[d] == nil and isCosmetic(d) then
		ex.hidden[d] = d.Parent; d.Parent = nil
	end
end
local function exWatchChar(char)
	for _, d in ipairs(char:GetDescendants()) do pcall(hideCosmetic, d) end
	ex.conns[#ex.conns+1] = char.DescendantAdded:Connect(function(d)
		task.defer(pcall, hideCosmetic, d)
	end)
end
local function exWatchPlayer(pl)
	if pl == lp then return end
	if pl.Character then task.spawn(pcall, exWatchChar, pl.Character) end
	ex.conns[#ex.conns+1] = pl.CharacterAdded:Connect(function(c)
		task.wait(0.5)
		if ex.on then pcall(exWatchChar, c) end
	end)
end
local function extremePlus(on)
	ex.on = on; ex.loop += 1
	if on then
		local token = ex.loop
		pcall(function()
			ex.saved.diffuse, ex.saved.specular, ex.saved.soft = Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness
			Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = 0,0,0
		end)
		pcall(function()
			if typeof(sethiddenproperty) == "function" and typeof(gethiddenproperty) == "function" then
				ex.saved.tech = gethiddenproperty(Lighting, "Technology")
				sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
			end
		end)
		pcall(function()
			ex.saved.mat2022 = MaterialService.Use2022Materials
			MaterialService.Use2022Materials = false
		end)
		pcall(function()
			for _, t in ipairs({Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health}) do
				ex.core[t] = StarterGui:GetCoreGuiEnabled(t)
				StarterGui:SetCoreGuiEnabled(t, false)
			end
		end)
		for _, pl in ipairs(Players:GetPlayers()) do exWatchPlayer(pl) end
		ex.conns[#ex.conns+1] = Players.PlayerAdded:Connect(exWatchPlayer)
		task.spawn(function()
			while ex.on and token == ex.loop do
				for _, pl in ipairs(Players:GetPlayers()) do
					local hum = pl ~= lp and pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					if animator then
						for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(tr.Stop, tr, 0) end
					end
				end
				task.wait(1.5)
			end
		end)
		pcall(collectgarbage, "collect")
	else
		for _, c in ipairs(ex.conns) do pcall(c.Disconnect, c) end
		ex.conns = {}
		pcall(function()
			if ex.saved.diffuse ~= nil then
				Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = ex.saved.diffuse, ex.saved.specular, ex.saved.soft
			end
			if ex.saved.tech ~= nil then sethiddenproperty(Lighting, "Technology", ex.saved.tech) end
			if ex.saved.mat2022 ~= nil then MaterialService.Use2022Materials = ex.saved.mat2022 end
		end)
		for t, was in pairs(ex.core) do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, was) end
		for d, parent in pairs(ex.hidden) do pcall(function() d.Parent = parent end) end
		ex.hidden, ex.saved, ex.core = {},{},{}
	end
end
PERF.extremePlus = extremePlus
PERF.ex = ex

-- FX détaillé
local fx = {}
local function restoreEnabled(inst, v) inst.Enabled = v end
local function fxMake(match, apply, undo)
	local c = {on=false, saved={}, conn=nil, token=0}
	local function matches(d) local ok, m = pcall(match, d); return ok and m end
	c.set = function(on)
		c.on = on; c.token += 1
		if c.conn then c.conn:Disconnect(); c.conn = nil end
		if on then
			local tk = c.token
			-- File d'attente pour les objets détectés en live : traités par petits paquets
			-- au lieu d'un seul coup. Un gros burst synchrone peut geler le client assez
			-- longtemps pour que le serveur le considère déconnecté (timeout réseau).
			local queue, queued = {}, false
			local function flushQueue()
				if queued then return end
				queued = true
				task.spawn(function()
					local n = 0
					while #queue > 0 do
						if not c.on or tk ~= c.token then queue = {}; break end
						local d = table.remove(queue, 1)
						if c.saved[d] == nil and matches(d) then pcall(apply, c, d) end
						n += 1
						if n % 20 == 0 then RunService.Heartbeat:Wait() end
					end
					queued = false
				end)
			end
			c.conn = workspace.DescendantAdded:Connect(function(d)
				if c.on and tk == c.token then
					queue[#queue+1] = d
					flushQueue()
				end
			end)
			task.spawn(function()
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					if not c.on or tk ~= c.token then return end
					if c.saved[d] == nil and matches(d) then pcall(apply, c, d) end
					n += 1
					if n % 60 == 0 then RunService.Heartbeat:Wait() end
				end
			end)
		else
			if c.conn then c.conn:Disconnect(); c.conn = nil end
			local saved = c.saved; c.saved = {}
			task.spawn(function()
				local n = 0
				for inst, st in pairs(saved) do
					pcall(undo, inst, st)
					n += 1
					if n % 60 == 0 then RunService.Heartbeat:Wait() end
				end
			end)
		end
	end
	return c
end

fx.particles = fxMake(isEffect, function(c, d) c.saved[d] = d.Enabled; d.Enabled = false end, restoreEnabled)
fx.lights    = fxMake(function(d) return d:IsA("Light") end, function(c, d) c.saved[d] = d.Enabled; d.Enabled = false end, restoreEnabled)
fx.textures  = fxMake(function(d)
	return d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance") or (d:IsA("MeshPart") and d.TextureID ~= "")
end, function(c, d)
	if d:IsA("SurfaceAppearance") then
		c.saved[d] = {"parent", d.Parent}; d.Parent = nil
	elseif d:IsA("MeshPart") then
		c.saved[d] = {"tex", d.TextureID}; d.TextureID = ""
	else
		c.saved[d] = {"tr", d.Transparency}; d.Transparency = 1
	end
end, function(inst, st)
	if st[1] == "parent" then inst.Parent = st[2]
	elseif st[1] == "tex" then inst.TextureID = st[2]
	else inst.Transparency = st[2] end
end)
local soundSaved = nil
fx.sound = {on=false, set=function(on)
	fx.sound.on = on
	pcall(function()
		local ugs = UserSettings():GetService("UserGameSettings")
		if on then soundSaved = ugs.MasterVolume; ugs.MasterVolume = 0
		elseif soundSaved ~= nil then ugs.MasterVolume = soundSaved; soundSaved = nil end
	end)
end}

----------------------------------------------------------------------
-- HIDE EVERYTHING : décors/plots + texte du jeu (snapshot) + ciel plat,
-- tout en gardant les animaux/brainrot visibles et sans faire tomber le joueur.
----------------------------------------------------------------------
local PLOT_KEYWORDS = {"brainrot", "animal", "pet"}
local function matchesKeyword(name)
	name = tostring(name or ""):lower()
	for _, kw in ipairs(PLOT_KEYWORDS) do
		if name:find("%f[%w]" .. kw .. "%f[%W]") then return true end
	end
	return false
end
local function isWhitelisted(d)
	local node = d
	for _ = 1, 6 do -- remonte quelques niveaux d'ancêtres (part -> modèle -> dossier...)
		if not node or node == workspace then break end
		if matchesKeyword(node.Name) then return true end
		node = node.Parent
	end
	return false
end
local function isPlotPart(d)
	if d:IsA("Terrain") then return false end
	if d:IsA("BasePart") then
		-- ne jamais toucher aux joueurs (perso = Model avec Humanoid)
		local model = d:FindFirstAncestorOfClass("Model")
		if model and model:FindFirstChildOfClass("Humanoid") then return false end
		return not isWhitelisted(d)
	end
	if d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance")
	or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
	or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
	or d:IsA("Light") or d:IsA("Highlight") then
		return not isWhitelisted(d)
	end
	return false
end
fx.plots = fxMake(isPlotPart, function(c, d)
	-- Jamais de CanCollide touché, sinon le joueur tombe à travers le sol/les plateformes.
	if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
		c.saved[d] = {"tr", d.Transparency}
		d.Transparency = 1
	elseif d:IsA("SurfaceAppearance") then
		c.saved[d] = {"parent", d.Parent}
		d.Parent = nil
	else
		c.saved[d] = {"enabled", d.Enabled}
		d.Enabled = false
	end
end, function(inst, st)
	if st == nil then return end
	if st[1] == "tr" then inst.Transparency = st[2]
	elseif st[1] == "parent" then inst.Parent = st[2]
	elseif st[1] == "enabled" then inst.Enabled = st[2]
	end
end)

-- Texte du jeu : snapshot UNE FOIS à l'activation (pas de hook live), pour ne jamais
-- masquer une annonce du créateur ou un texte qui apparaît après coup (TopNotification
-- vit dans PlayerGui, jamais touché ici : seul workspace est balayé).
local hiddenText = {}
local hideTextToken = 0
local function hideGameTextOnce()
	hideTextToken += 1
	local tk = hideTextToken
	task.spawn(function()
		local n = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			if tk ~= hideTextToken then return end -- coupé entre-temps
			if hiddenText[d] == nil then
				if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
					hiddenText[d] = {"visible", d.Visible}
					d.Visible = false
				elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
					hiddenText[d] = {"enabled", d.Enabled}
					d.Enabled = false
				end
			end
			n += 1
			if n % 60 == 0 then RunService.Heartbeat:Wait() end
		end
	end)
end
local function restoreGameText()
	hideTextToken += 1 -- arrête un balayage encore en cours
	for inst, st in pairs(hiddenText) do
		pcall(function()
			if st[1] == "visible" then inst.Visible = st[2]
			else inst.Enabled = st[2] end
		end)
	end
	hiddenText = {}
end

-- Ciel : remplace le skybox texturé par un rendu plat (moins de texture sampling = plus de FPS).
local skyInstance, skyParent = nil, nil
local skySaved = {}
local function flattenSky(on)
	pcall(function()
		if on then
			local sky = Lighting:FindFirstChildOfClass("Sky")
			if sky then
				skyInstance, skyParent = sky, sky.Parent
				sky.Parent = nil
			end
			skySaved.clock = Lighting.ClockTime
			skySaved.amb = Lighting.Ambient
			skySaved.outAmb = Lighting.OutdoorAmbient
			skySaved.fogC = Lighting.FogColor
			skySaved.bright = Lighting.Brightness
			-- Le ciel est retiré juste au-dessus (sky.Parent = nil) : c'est ÇA qui donne
			-- le fond noir, pas besoin de couper l'ambiance en plus. Avant, Ambient/
			-- OutdoorAmbient à 0 + ClockTime à minuit rendaient aussi les Animal/Pet/
			-- Brainrot encore visibles trop sombres. On garde le fond noir mais on
			-- rallume une ambiance neutre pour qu'ils restent bien visibles/colorés.
			Lighting.ClockTime = 14
			Lighting.Ambient = Color3.fromRGB(200, 200, 200)
			Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
			Lighting.FogColor = Color3.fromRGB(0,0,0)
			Lighting.Brightness = math.max(Lighting.Brightness, 2)

			-- Boost FPS additionnel pendant Hide Everything (collision jamais touchée,
			-- uniquement rendu) : ombres off + décor terrain off + qualité rendu basse.
			skySaved.shadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
			local ok, terr = pcall(function() return workspace.Terrain end)
			if ok and terr then
				skySaved.decoration = terr.Decoration
				terr.Decoration = false
				skySaved.waterWaveSize = terr.WaterWaveSize
				skySaved.waterWaveSpeed = terr.WaterWaveSpeed
				skySaved.waterReflect = terr.WaterReflectance
				skySaved.waterTransp = terr.WaterTransparency
				terr.WaterWaveSize, terr.WaterWaveSpeed, terr.WaterReflectance, terr.WaterTransparency = 0, 0, 0, 1
			end
			pcall(function()
				skySaved.quality = settings().Rendering.QualityLevel
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
			if typeof(setfpscap) == "function" then
				if typeof(getfpscap) == "function" then pcall(function() skySaved.fpscap = getfpscap() end) end
				pcall(setfpscap, 240)
			end
		else
			if skyInstance then skyInstance.Parent = skyParent end
			skyInstance, skyParent = nil, nil
			if skySaved.clock then
				Lighting.ClockTime = skySaved.clock
				Lighting.Ambient = skySaved.amb
				Lighting.OutdoorAmbient = skySaved.outAmb
				Lighting.FogColor = skySaved.fogC
				if skySaved.bright then Lighting.Brightness = skySaved.bright end
			end
			if skySaved.shadows ~= nil then Lighting.GlobalShadows = skySaved.shadows end
			local ok, terr = pcall(function() return workspace.Terrain end)
			if ok and terr and skySaved.decoration ~= nil then
				terr.Decoration = skySaved.decoration
				terr.WaterWaveSize, terr.WaterWaveSpeed, terr.WaterReflectance, terr.WaterTransparency =
					skySaved.waterWaveSize, skySaved.waterWaveSpeed, skySaved.waterReflect, skySaved.waterTransp
			end
			pcall(function()
				if skySaved.quality then settings().Rendering.QualityLevel = skySaved.quality end
			end)
			if skySaved.fpscap and typeof(setfpscap) == "function" then pcall(setfpscap, skySaved.fpscap) end
			skySaved = {}
		end
	end)
end

local hideEverything = {on = false}
function hideEverything.set(on)
	hideEverything.on = on
	pcall(fx.plots.set, on)
	flattenSky(on)
	if on then
		pcall(hideGameTextOnce)
	else
		pcall(restoreGameText)
	end
end
PERF.hideEverything = hideEverything

PERF.fx = fx

jumps = {on=false, conn=nil}
function setJumps(on)
	jumps.on = on
	if jumps.conn then jumps.conn:Disconnect(); jumps.conn = nil end
	if on then
		local last = 0
		jumps.conn = RunService.Heartbeat:Connect(function()
			local c = lp.Character
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if not hrp or not hum or hum.Health <= 0 then return end
			if not (UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump) then return end
			local now = tick()
			if now - last < 0.1 then return end
			last = now
			local v = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(v.X, 55, v.Z)
		end)
	end
end

speed = {on=false, conn=nil, value=140}
function setSpeed(on)
	speed.on = on
	if speed.conn then speed.conn:Disconnect(); speed.conn = nil end
	if on then
		local last = 0
		speed.conn = RunService.Heartbeat:Connect(function()
			local now = tick()
			if now - last < 0.066 then return end
			last = now
			local c = lp.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then return end
			local tool = c:FindFirstChild("Waverider")
			if not tool then
				local bp = lp:FindFirstChildOfClass("Backpack")
				local tb = bp and bp:FindFirstChild("Waverider")
				if tb then pcall(function() hum:EquipTool(tb) end) end
				return
			end
			local md = hum.MoveDirection
			local v = hrp.AssemblyLinearVelocity
			if md.Magnitude > 0 then
				hrp.AssemblyLinearVelocity = Vector3.new(md.X * speed.value, v.Y, md.Z * speed.value)
			else
				hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
			end
		end)
	end
end

PERF.shutdown = function()
	if jumps.on then pcall(setJumps, false) end
	if speed.on then pcall(setSpeed, false) end
	if fps.conn then pcall(function() fps.conn:Disconnect() end) end
	if hideEverything.on then pcall(hideEverything.set, false) end
	if lag.on then pcall(setExtremeAntiLag, false) end
	if ex.on then pcall(extremePlus, false) end
	for _, cat in pairs(fx) do if cat.on then pcall(cat.set, false) end end
end
end


-- ============ ÉTAT ============
local state = {
	running = false,
	redeemed = 0,
	paused = false,
	submissionNumber = 0,
	busy = false,
}
local pendingParts, captureQueue = {}, {}
local expectedLength, multiWord = nil, false
local retryPending = false -- garde le préfixe après un refus et ajoute le prochain morceau
local partsCount = 1
local lastText, lastTime = nil, 0
local sentKeys = {}

do
	local ok, data = pcall(function()
		if isfile and isfile(SENT_FILE) then return HttpService:JSONDecode(readfile(SENT_FILE)) end
	end)
	if ok and type(data) == "table" then for _, k in ipairs(data) do sentKeys[k] = true end end
end
local function rememberSent(key)
	sentKeys[key] = true
	pcall(function()
		if writefile then
			local list = {}
			for k in pairs(sentKeys) do table.insert(list, k) end
			writefile(SENT_FILE, HttpService:JSONEncode(list))
		end
	end)
end

-- ============ UTILS ============
local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function stripTags(s) return (tostring(s or ""):gsub("<[^>]*>", "")) end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function isOurs(inst)
	local p = inst
	for _ = 1, 15 do
		if not p then break end
		if p.Name == "SaintRedeemerGui" then return true end
		p = p.Parent
	end
	return false
end

local function isVisible(inst)
	local c = inst
	while c do
		if c:IsA("GuiObject") and not c.Visible then return false end
		if c:IsA("ScreenGui") then return c.Enabled end
		c = c.Parent
	end
	return true
end

local function clickButton(btn)
	if not btn then return false end
	local any = false
	pcall(function() btn.MouseButton1Click:Fire(); any = true end)
	pcall(function() btn.Activated:Fire(); any = true end)
	if typeof(firesignal) == "function" then
		pcall(function() firesignal(btn.MouseButton1Click); any = true end)
		pcall(function() firesignal(btn.Activated); any = true end)
	end
	if typeof(getconns) == "function" then
		pcall(function()
			for _, c in ipairs(getconns(btn.MouseButton1Click)) do pcall(function() c:Fire() end) end
			any = true
		end)
	end
	return any
end

-- ============ GUI COMPACT ============
local oldGui = PlayerGui:FindFirstChild("SaintRedeemerGui")
if oldGui then oldGui:Destroy() end
local gui = make("ScreenGui", {Name = "SaintRedeemerGui", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50}, PlayerGui)
local main = make("Frame", {Name = "Main", Size = UDim2.fromOffset(300, 450),
    Position = UDim2.fromOffset(16, 90), BackgroundColor3 = BG,
    BorderSizePixel = 0, Active = true, ClipsDescendants = true}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
make("UIStroke", {Color = GOLD_DIM, Thickness = 1}, main)
local uiScale = make("UIScale", {Scale = 0.75}, main)
local scaleVal = 0.75
local function setScale(v)
    scaleVal = math.clamp(math.floor(v * 20 + 0.5) / 20, 0.45, 1.2)
    uiScale.Scale = scaleVal
end
local header = make("Frame", {Name = "Header", Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = BG2, BorderSizePixel = 0}, main)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, header)
make("TextLabel", {Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -130, 0, 23),
    BackgroundTransparency = 1, Text = "SAINT REDEEMER", TextColor3 = GOLD,
    Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left}, header)
make("TextLabel", {Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -130, 0, 15),
    BackgroundTransparency = 1, Text = "CODE SCANNER  •  UI MODE", TextColor3 = MUTED,
    Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left}, header)
local minimizeBtn = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6),
    Size = UDim2.fromOffset(25, 25), BackgroundTransparency = 1, Text = "–", TextColor3 = GOLD,
    Font = Enum.Font.GothamBold, TextSize = 18}, header)
-- ============ ONGLETS ============
local function tabFrame(name)
    return make("Frame", {Name = name, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Visible = false}, main)
end
local tabRedeem = tabFrame("TabRedeemer")
local tabFps = tabFrame("TabFps")
local tabFunc = tabFrame("TabFonctionnality")
local tabLogs = tabFrame("TabLogs")
local tabFramesList = {tabRedeem, tabFps, tabFunc, tabLogs}
local tabNames = {"Redeemer", "Fps Boost", "Fonctionnality", "Logs"}
local tabBtns = {}
local function selectTab(i)
    for k, f in ipairs(tabFramesList) do f.Visible = (k == i) end
    for k, b in ipairs(tabBtns) do
        b.BackgroundColor3 = (k == i) and GOLD or BG2
        b.TextColor3 = (k == i) and BG or TXT
    end
end
for i, name in ipairs(tabNames) do
    local b = make("TextButton", {Position = UDim2.fromOffset(12 + (i - 1) * 68, 60), Size = UDim2.fromOffset(64, 20),
        BackgroundColor3 = BG2, BorderSizePixel = 0, Text = name, TextColor3 = TXT,
        Font = Enum.Font.GothamBold, TextSize = 8}, main)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, b)
    tabBtns[i] = b
    b.MouseButton1Click:Connect(function() selectTab(i) end)
end

local shrinkBtn = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -94, 0, 6),
    Size = UDim2.fromOffset(25, 25), BackgroundTransparency = 1, Text = "A-", TextColor3 = TXT,
    Font = Enum.Font.GothamBold, TextSize = 11}, header)
shrinkBtn.MouseButton1Click:Connect(function() setScale(scaleVal - 0.05) end)
local growBtn = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 6),
    Size = UDim2.fromOffset(25, 25), BackgroundTransparency = 1, Text = "A+", TextColor3 = TXT,
    Font = Enum.Font.GothamBold, TextSize = 11}, header)
growBtn.MouseButton1Click:Connect(function() setScale(scaleVal + 0.05) end)
local fpsOn = false
local fpsToggle = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 33),
    Size = UDim2.fromOffset(72, 18), BackgroundColor3 = OFF, BorderSizePixel = 0,
    Text = "FPS  OFF", TextColor3 = TXT, Font = Enum.Font.GothamBold, TextSize = 9}, header)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, fpsToggle)
local log
fpsToggle.MouseButton1Click:Connect(function()
    fpsOn = not fpsOn
    fpsToggle.Text = fpsOn and "FPS  ON" or "FPS  OFF"
    fpsToggle.BackgroundColor3 = fpsOn and ON or OFF
    local ok, result = pcall(PERF.setFpsBoost, fpsOn)
    if log then log(ok and ("FPS boost " .. (fpsOn and "activé" or "désactivé")) or ("FPS erreur: " .. tostring(result)), ok and ON or RED) end
end)
-- Drag on mouse/touch.
do
    local dragging, startPos, startMouse = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startPos, startMouse = true, main.Position, i.Position
        end
    end)
    header.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end
local statusLabel = make("TextLabel", {Position = UDim2.fromOffset(12, 92), Size = UDim2.new(0.7, 0, 0, 18),
    BackgroundTransparency = 1, Text = "● IDLE", TextColor3 = MUTED, Font = Enum.Font.GothamBold,
    TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, main)
local counterLabel = make("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 92),
    Size = UDim2.fromOffset(58, 18), BackgroundTransparency = 1, Text = "0/" .. CONFIG.maxCodes,
    TextColor3 = MUTED, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right}, main)
local function setStatus(text, color)
    statusLabel.Text = "● " .. tostring(text)
    statusLabel.TextColor3 = color or MUTED
end
local function setCounter() counterLabel.Text = state.redeemed .. "/" .. CONFIG.maxCodes end
local rows = make("Frame", {Position = UDim2.fromOffset(12, 116), Size = UDim2.new(1, -24, 0, 142),
    BackgroundTransparency = 1}, main)
local function switch(parent, x, y, labelText, initial, onChange)
    local l = make("TextLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(82, 22),
        BackgroundTransparency = 1, Text = labelText, TextColor3 = TXT, Font = Enum.Font.Gotham,
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, parent)
    local b = make("TextButton", {Position = UDim2.fromOffset(x + 84, y + 1), Size = UDim2.fromOffset(42, 20),
        BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 9}, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, b)
    local value = initial
    local function paint()
        b.Text = value and "ON" or "OFF"
        b.BackgroundColor3 = value and ON or OFF
        b.TextColor3 = value and BG or TXT
    end
    b.MouseButton1Click:Connect(function()
        value = not value; paint()
        if onChange then onChange(value) end
    end)
    paint()
    return function() return value end
end
local getAutoRedeem = switch(rows, 0, 0, "Auto Redeem", CONFIG.autoRedeem, function(v) CONFIG.autoRedeem = v end)
local getAutoStart = switch(rows, 140, 0, "Auto Start", CONFIG.autoStart, function(v)
    CONFIG.autoStart = v
    pcall(function() if writefile then writefile(SETTINGS_FILE, HttpService:JSONEncode({autoStart = v})) end end)
end)
local getCombi = switch(rows, 0, 27, "Combinative", CONFIG.combinative, function(v) CONFIG.combinative = v end)
local getRiddle = switch(rows, 140, 27, "Riddle AI", CONFIG.riddle, function(v) CONFIG.riddle = v end)
local getSafeRiddle = switch(rows, 0, 54, "Safe Riddle", CONFIG.safeRiddle, function(v) CONFIG.safeRiddle = v end)
local getJumpToggle = switch(tabFunc, 12, 92, "Unlimited Jump", false, function(v)
    local ok, err = pcall(setJumps, v)
    if log then log(ok and ("Unlimited Jumps " .. (v and "ON" or "OFF")) or ("Jump erreur: " .. tostring(err)), ok and ON or RED) end
end)
local keyLabel = make("TextLabel", {Position = UDim2.fromOffset(140, 81), Size = UDim2.fromOffset(52, 22),
    BackgroundTransparency = 1, Text = "Keybind", TextColor3 = TXT, Font = Enum.Font.Gotham,
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, rows)
local keyBtn = make("TextButton", {Position = UDim2.fromOffset(194, 82), Size = UDim2.fromOffset(72, 20),
    BackgroundColor3 = BG2, Text = CONFIG.keybind.Name, TextColor3 = GOLD,
    Font = Enum.Font.GothamBold, TextSize = 10, BorderSizePixel = 0}, rows)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, keyBtn)
local waitingKey = false
keyBtn.MouseButton1Click:Connect(function() waitingKey = true; keyBtn.Text = "PRESS KEY" end)
local delayLabel = make("TextLabel", {Position = UDim2.fromOffset(0, 110), Size = UDim2.fromOffset(78, 20),
    BackgroundTransparency = 1, Text = "Submit delay", TextColor3 = TXT, Font = Enum.Font.Gotham,
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, rows)
local delayVal = make("TextLabel", {Position = UDim2.fromOffset(82, 110), Size = UDim2.fromOffset(28, 20),
    BackgroundColor3 = BG2, Text = tostring(CONFIG.submitAfter), TextColor3 = GOLD,
    Font = Enum.Font.GothamBold, TextSize = 10}, rows)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, delayVal)
local function stepper(x, text, d)
    local b = make("TextButton", {Position = UDim2.fromOffset(x, 110), Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1, Text = text, TextColor3 = GOLD, Font = Enum.Font.GothamBold, TextSize = 14}, rows)
    b.MouseButton1Click:Connect(function() CONFIG.submitAfter = math.clamp(CONFIG.submitAfter + d, 0, 30); delayVal.Text = tostring(CONFIG.submitAfter) end)
end
stepper(112, "−", -1); stepper(134, "+", 1)
local testBox = make("TextBox", {Position = UDim2.fromOffset(0, 136), Size = UDim2.new(1, -58, 0, 22),
    BackgroundColor3 = BG2, BorderSizePixel = 0, PlaceholderText = "Message test / code",
    Text = "", TextColor3 = TXT, PlaceholderColor3 = MUTED, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, rows)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, testBox)
local sendBtn = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 136),
    Size = UDim2.fromOffset(52, 22), BackgroundColor3 = GOLD_DIM, Text = "TEST", TextColor3 = TXT,
    Font = Enum.Font.GothamBold, TextSize = 9, BorderSizePixel = 0}, rows)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, sendBtn)
local startBtn = make("TextButton", {Position = UDim2.fromOffset(12, 268), Size = UDim2.new(1, -24, 0, 38),
    BackgroundColor3 = GOLD, Text = "START SCANNER", TextColor3 = BG, Font = Enum.Font.GothamBold,
    TextSize = 13, BorderSizePixel = 0}, main)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, startBtn)
local logBox = make("ScrollingFrame", {Position = UDim2.fromOffset(12, 92), Size = UDim2.new(1, -24, 1, -104),
    BackgroundColor3 = BG2, BorderSizePixel = 0, ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0)}, main)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, logBox)
make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}, logBox)
make("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, logBox)
local logOrder, logLines = 0, {}
function log(msg, color)
    logOrder += 1
    local l = make("TextLabel", {LayoutOrder = logOrder, Size = UDim2.new(1, -8, 0, 12),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = tostring(msg),
        TextColor3 = color or TXT, Font = Enum.Font.Code, TextSize = 10, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left}, logBox)
    table.insert(logLines, l)
    if #logLines > 60 then table.remove(logLines, 1):Destroy() end
    logBox.CanvasPosition = Vector2.new(0, 100000)
    setStatus(msg, color)
end
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, c in ipairs(main:GetChildren()) do if c ~= header and c:IsA("GuiObject") then c.Visible = not minimized end end
    minimizeBtn.Text = minimized and "+" or "–"
    main.Size = minimized and UDim2.fromOffset(300, 58) or UDim2.fromOffset(300, 450)
    main.ClipsDescendants = true
end)

-- Répartition dans les onglets
rows.Parent = tabRedeem
statusLabel.Parent = tabRedeem
counterLabel.Parent = tabRedeem
startBtn.Parent = tabRedeem
fpsToggle.Parent = tabFps
fpsToggle.AnchorPoint = Vector2.new(0, 0)
fpsToggle.Position = UDim2.fromOffset(12, 96)
fpsToggle.Size = UDim2.fromOffset(200, 28)
fpsToggle.TextSize = 11
logBox.Parent = tabLogs
selectTab(1)

-- ============ WEBHOOK ============
local HOOK_STYLE = {
	success = {"Code redeem", 5763719},
	invalid = {"Code refusé", 15548997},
	captured = {"Code capturé", 5793266},
	failed = {"Échec", 9807270},
}
local function sendWebhook(kind, code, detail, image)
	local st = HOOK_STYLE[kind]
	if not st or not request then return end
	if not CONFIG.webhook:match("^https://[%w%.]*discord[%w%.]*/api/webhooks/%d+/") then return end
	local embed = {
		title = st[1], color = st[2],
		fields = {
			{name = "Code", value = "```text\n" .. tostring(code) .. "\n```", inline = false},
			{name = "Joueur", value = LP.Name, inline = true},
			{name = "Détail", value = tostring(detail or "-"), inline = false},
		},
		timestamp = DateTime.now():ToIsoDate(),
	}
	if image and image:match("^https?://") then embed.image = {url = image} end
	task.spawn(function()
		pcall(request, {Url = CONFIG.webhook, Method = "POST",
			Headers = {["Content-Type"] = "application/json"},
			Body = HttpService:JSONEncode({username = "Saint Code-Redeemer", embeds = {embed}})})
	end)
end

-- ============ SON ============
local function playSuccess()
	local s = Instance.new("Sound")
	s.SoundId = CONFIG.successSound
	pcall(function()
		local loader = getcustomasset or getsynasset
		if loader and isfile and isfile(CONFIG.customSound) then s.SoundId = loader(CONFIG.customSound) end
	end)
	s.Volume = 1
	s.Parent = SoundService
	s.Ended:Connect(function() s:Destroy() end)
	s:Play()
end

-- ============ DÉTECTION DES BRAINROTS (liste) ============
local BRAINROT_NAMES_BY_RARITY = {
    ["Common"] = [[Noobini Pizzanini|Lirilì Larilà|Tim Cheese|Fluriflura|Talpa Di Fero|Svinina Bombardino|Pipi Kiwi|Noobini Santanini|Raccooni Jandelini|Tartaragno|Pipi Corni|Holy Arepa]],
    ["Rare"] = [[Trippi Troppi|Gangster Footera|Bandito Bobritto|Boneca Ambalabu|Cacto Hipopotamo|Ta Ta Ta Ta Sahur|Tric Trac Baraboom|Cupcake Koala|Frogo Elfo|Pipi Avocado|Pengolino Nuvoletto|Pinealotto Fruttarino]],
    ["Epic"] = [[Cappuccino Assassino|Brr Brr Patapim|Avocadini Antilopini|Trulimero Trulicina|Bambini Crostini|Bananita Dolphinita|Perochello Lemonchello|Brri Brri Bicus Dicus Bombicus|Avocadini Guffo|Salamino Penguino|Wombo Rollo|Malame Amarele|Ti Ti Ti Sahur|Mangolini Parrocini|Penguino Pumpkino|Frogato Pirato|Gato Celesto|Doi Doi Do|Penguin Tree|Penguino Cocosino|Mummio Rappitto]],
    ["Legendary"] = [[Burbaloni Loliloli|Chimpanzini Bananini|Ballerina Cappuccina|Chef Crabracadabra|Lionel Cactuseli|Glorbo Fruttodrillo|Quivioli Ameleonni|Blueberrinni Octopusini|Pipi Potato|Strawberrelli Flamingelli|Pandaccini Bananini|Sigma Boy|Clickerino Crabo|Caramello Filtrello|Cocosini Mama|Bandito Axolito|Quackula|Pipi Watermelon|Buho del Cielo|Chocco Bunny|Puffaball|Sigma Girl|Sealo Regalo|Buho de Fuego|Seraphino Gruyero|Electro Quacko]],
    ["Mythic"] = [[Frigo Camelo|Orangutini Ananassini|Rhino Toasterino|Bombardiro Crocodilo|Bombombini Gusini|Cavallo Virtuoso|Gorillo Watermelondrillo|Lerulerulerule|Te Te Te Sahur|Tracoducotulu Delapeladustuz|Cachorrito Melonito|Toiletto Focaccino|Brutto Gialutto|Spioniro Golubiro|Zibra Zubra Zibralini|Tigrilini Watermelini|Avocadorilla|Gorillo Subwoofero|Stoppo Luminino|Tob Tobi Tobi|Ganganzelli Trulala|Rhino Helicopterino|Magi Ribbitini|Jingle Jingle Sahur|Los Noobinis|Spongini Quackini|Carloo|Harpuccino|Carrotini Brainini|Centrucci Nuclucci|Jacko Spaventosa|Cocoteddy|Bananito Bandito|Tree Tree Tree Sahur|Fizzy Soda|Berenjello Angello|Frostino Vampiro|Orbi Mochi|Bee Loco|Bucketoro|Tic Tic Ribbit]],
    ["Brainrot God"] = [[Cocofanto Elefanto|Girafa Celestre|Tralalero Tralala|Odin Din Din Dun|Tralalita Tralala|Trenostruzzo Turbo 3000|Trippi Troppi Troppa Trippa|Ballerino Lololo|Pakrahmatmamat|Piccione Macchina|Tractoro Dinosauro|Cacasito Satalito|Aquanaut|Appelini|Gattatino Nyanino|Chihuanini Taconini|Matteo|Los Crocodillitos|Tigroligre Frutonni|Money Money Man|Alessio|Tipi Topi Taco|Unclito Samito|Tukanno Bananno|Extinct Ballerina|Vampira Cappucina|Espresso Signora|Orcalero Orcala|Jacko Jack Jack|Urubini Flamenguini|Capi Taco|Divino Platypio|Los Chihuaninis|Gattito Tacoto|Las Capuchinas|Vampi Ribbitini|Sundrilla Sundae|Pineaplino|Koala Parabala|Bulbito Bandito Traktorito|Los Tungtungtungcitos|Ballerina Peppermintina|Brr es Teh Patipum|Pakrahmatmatina|Los Bombinitos|Los Orcalitos|Orcalita Orcala|Corn Corn Corn Sahur|Mummy Ambalabu|Snailenzo|Squalanana|Tartaruga Cisterna|Trenotubo Axolotrico 9000|Lazy Ducky|Ginger Globo|Yeti Claus|Crabbo Limonetta|Granchiello Spiritell|Tootini Shrimpini|Los Tipi Tacos|Frio Ninja|Lumaca Malefica|Quackalena|Buho de Noelo|Piccionetta Machina|Boba Panda|Mastodontico Telepiedone|Los Gattitos|Bambu Bambu Sahur|Chrismasmamat|Anpali Babel|Astrolero Cervalero|Lemonita Splashita|Luv Luv Luv|Cappuccino Clownino|Bombardini Tortinii|Brasilini Berimbini|Mummelo Bandello|Patteo|Belula Beluga|Krupuk Pagi Pagi|Skull Skull Skull|Cocoa Assassino|Tentacolo Tecnico|Ginger Cisterna|Pandanini Frostini|Dolphini Jetskini|Pop Pop Sahur|Bunny Tralala|Noo La Polizia|Karkerheart Luvkur|Clovkur Kurkur|Eggdin Egg Egg Dun|Dumborino Miracello|Beavo Potto|Flippo Marino|Robo Grafito|Tortuginni Sandcastlini|Pretzo Robo|Tenini Ballini|Candi Corni|Hippo Jacuzzo|Cola Cat|Mortaruga]],
    ["Secret"] = [[La Vacca Saturno Saturnita|Los Tralaleritos|Las Tralaleritas|Job Job Job Sahur|Fishboard|Graipuss Medussi|Berryno|To to to Sahur|Chicleteira Bicicleteira|Chicleteirina Bicicleteirina|Gub|Strawberrita|Sir Mangus|La Grande Combinasion|Bananito|Nuclearo Dinossauro|DJ Panda|Money Money Puggy|Noodle Noodle Poodle|Tang Tang Keletang|Ketupat Kepat|Tictac Sahur|Ketchuru and Musturu|Lavadorito Spinito|Garama and Madundung|Ventoliero Pavonero|Cangurato Gelato|Cash or Card|Pizza and Ranch|Burguro And Fryuro|Capitano Moby|Cerberus|Hydra Serpent|Dragon Cannelloni|Los Matteos|Bisonte Giuppitere|Karkerkar Kurkur|Trenostruzzo Turbo 4000|Blackhole Goat|Jackorilla|Sammyni Spyderini|Torrtuginni Dragonfrutini|Chachechi|Agarrini la Palini|Los Spyderinis|La Cucaracha|Los Tortus|Vulturino Skeletono|Boatito Auratito|Guerriro Digitale|Extinct Tralalero|Zombie Tralala|Yess my Examen|Reindeer Tralala|Extinct Matteo|Dul Dul Dul|Rocco Disco|La Karkerkar Combinasion|La Vacca Prese Presente|Pumpkini Spyderini|Frankentteo|Los Trios|Karker Sahur|Las Vaquitas Saturnitas|Los Karkeritos|Santteo|Buntteo|La Vacca Jacko Linterino|Triplito Tralaleritos|Trickolino|Paradiso Axolottino|Honey Honey Narwhal|Ranito Pepito|Giftini Spyderini|GOAT|Perrito Burrito|Love Love Love Sahur|Bombardiro Vaccariro|1x1x1x1|La Vacca Lepre Lepreino|Ski Ski Skunki|Capibaro Celestino|Los Cucarachas|Easter Easter Easter Sahur|Hippo Golazo|Craburger|Please my Present|Cuadramat and Pakrahmatmamat|Gelato Lumacho|Bunnyman|Nooo My Hotspot|Pelican Pachetto|Los Jobcitos|Los Treaters|Grim Cheese|La Sahur Combinasion|List List List Sahur|Yess my Resume|Rexino Ramino|Toro Españolo|Bunny Bunny Bunny Sahur|Los Sigmas|Pin Pin Pengu|Gelatina Volatina|25|Glaciator|Pot Hotspot|Pirulitoita Bicicleteira|Santa Hotspot|Horegini Boom|Ref Ref Ref Sahur|Rocketini Frostini|Buho de Volto|Naughty Naughty|Telemorte|Quesadilla Crocodila|Bunito Bunito Spinito|Pot Pumpkin|Rockarino Rockara|Los Cornis|Rosatops Triceratino|Cupid Cupid Sahur|Ho Ho Ho Sahur|Mi Gatito|Octoball|Qamar Camelamp|Quesadillo Vampiro|Brunito Marsito|Cupid Hotspot|Eid Eid Eid Sahur|Marino Submarino|Luck Luck Luck Sahur|4th Bros|Flancito|Burrito Bandito|Chill Puppy|Granny|Los Bunitos|Aquarino|Futbolini Skatini|Los Quesadillas|Zombie Bowl|Noo my Candy|Arcadopus|Los Nooo My Hotspotsitos|Serafinna Medusella|Var Var Var|Flipa Sandala|Rang Ring Bus|Noo my Present|Ombrello Topolino|Syrup Samurai|Los Chicleteiras|Noo my Eggs|Los Mi Gatitos|67|Zebrino Pianino|Fangaro Lupino|Donkeyturbo Express|Sushi Inu|Bananito Skelito|John Doe|Burrito Bat|Los Burritos|Los 25|Conetto Morsetto|Mariachi Corazoni|Tacorillo Crocodillo|Pogo Pogo Penguin|Swag Soda|Noo my Heart|Noo my Gold|Chimnino|Gattino Hydrantino|Los Combinasionas|Chicleteira Noelteira|Baskito|Chicleteira Surfeiteira|Tacorita Bicicleta|Los Sweethearts|Motorino Bumbino|Camera Ramena|Spinny Hammy|Las Sis|Deputy Leopard|Girafini Raftini|Chicleteira Cupideira|Los Planitos|Snailo Clovero|Peschito Machito|Chicleteira Champeona|Los Hotspotsitos|Frullato Framingo|Los Spooky Combinasionas|Los Jolly Combinasionas|Cigno Fulgoro|Churrito Bunnito|Capitano Gullini|Los Mobilis|Celularcini Viciosini|Bat-in-the-Box|Los 67|Los Candies|Los Fruits|La Extinct Grande|Los Bros|Bacuru and Egguru|La Spooky Grande|Chipso and Queso|Chillin Chili|Money Money Reindeer|Mieteteira Bicicleteira|Tacoturbo Tacorito|Tuff Toucan|Oni Oni Panda|Tralaledon|Gobblino Uniciclino|Globa Steppa|Lavamanta|Esok Sekolah|Los Cupids|Sand Sand Sand|W or L|La Jolly Grande|Los Mariachis|Los Primos|Puffino Builderino|Eviledon|Bufalino Boomberino|Los Tacoritas|Esok Goala|Noo my Resume|Noo my Examen|Lovin Rose|Fragola La La La|Abyssaloco|Coco and Mango|Honey Honey Bear|Dug dug dug|La Taco Combinasion|Boo Boo Rocket|Orcaledon|Los Puggies|Swaggy Bros|La Lucky Grande|La Romantic Grande|Los Tangcitos|Tirilikalika Tirilikalako|Rico Dinero|Gym Bros|Jolly Jolly Sahur|Gold Gold Gold|Money Money Bros|Chicli Chicla|Scorpino Coasterino|La Anniversary Grande|Nachorilla|Rosetti Tualetti|Nacho Spyder|La Easter Grande|Hopilikalika Hopilikalako|Steakini Fattini|Caylusaurus|Polaroidini|Candini Fluffini|Lionello Casarello|Cloverat Clapat|Los Tictacs|Spaghetti Tualetti|Grabatron|Pop Pop Petalini|Quackini Snackini|Queen Bee|Guest 666|Panda Popanda|Festive 67|Los Spaghettis|Examen Bros|Bearito Cabinito|Capitano Americano|Rubrikiko|Sammyni Fattini|Rubiko and Kubiko|Los Chillis|La Craft Machine|Ginger Gerat|La Ginger Sekolah|Los Hackers|Spooky and Pumpky|Boppin Bunny|Sammyni Spookyni|Sammyni Cakini|Gold and Diamond|S'more Serat|Yetimatic|Duggy Bros|La Food Combinasion|Flying Dutchman|Los Admins|La Fuse Machine|Fragrama and Chocrama|La Casa Boo|Los Sekolahs|Sammyni Truckini|Foxini Lanternini|Kalika Bros|Fishino Clownino|Draculino|Pancake and Syrup|La Secret Combinasion|Antonio|Los Amigos|Fortunu and Cashuru|Reinito Sleighito|Ketupat Bros|Los Secret Combinasionas|Orchidox|Cooki and Milki|Rosey and Teddy|La Breakfast Combinasion|Popcuru and Fizzuru|Bunny and Eggy|Celestial Pegasus|Bumbatron|Venuspino|Jelly Moby|Hydra Bunny|Kraken|La Supreme Combinasion|Digi Narwhal|Arcadragon|Moby Bros|Love Love Bear|Signore Carapace|Dragon Gingerini|Plant Bros|Dragon Skeletonini|Hydra Dragon Cannelloni|Dragon Aquanini|Griffin|Los Dragons|Phoenix]],
    ["OG"] = [[Skibidi Toilet|John Pork|Meowl|Strawberry Elephant|Headless Horseman|Spyder Elephant]],
}

_G.NoxisPlain = (function()
    -- fancy "fonts" are really special symbols: turn them back into plain letters so they can be read
    local SYMBOLS = {[0x210A]="g",[0x210B]="H",[0x210C]="H",[0x210D]="H",[0x210E]="h",[0x2110]="I",
        [0x2111]="I",[0x2112]="L",[0x2113]="l",[0x2115]="N",[0x2119]="P",[0x211A]="Q",[0x211B]="R",
        [0x211C]="R",[0x211D]="R",[0x2124]="Z",[0x2128]="Z",[0x212C]="B",[0x212D]="C",[0x212F]="e",
        [0x2130]="E",[0x2131]="F",[0x2133]="M",[0x2134]="o"}
    local smallCaps = "ᴀʙᴄᴅᴇꜰɢʜɪᴊᴋʟᴍɴᴏᴘʀꜱᴛᴜᴠᴡʏᴢ"
    local smallPlain = "ABCDEFGHIJKLMNOPRSTUVWYZ"
    local index = 0
    for _, code in utf8.codes(smallCaps) do
        index = index + 1
        SYMBOLS[code] = smallPlain:sub(index, index)
    end
    local function addPairs(into, list)
        for _, pair in ipairs(list) do
            local i = 0
            for _, code in utf8.codes(pair[1]) do
                i = i + 1
                into[code] = pair[2]:sub(i, i)
            end
        end
    end
    addPairs(SYMBOLS, {
        {"ᵃᵇᶜᵈᵉᶠᵍʰⁱʲᵏˡᵐⁿᵒᵖʳˢᵗᵘᵛʷˣʸᶻ", "abcdefghijklmnoprstuvwxyz"},
        {"ᴬᴮᴰᴱᴳᴴᴵᴶᴷᴸᴹᴺᴼᴾᴿᵀᵁⱽᵂ", "ABDEGHIJKLMNOPRTUVW"},
        {"ₐₑₒₓₕₖₗₘₙₚₛₜᵢᵣᵤᵥⱼ", "aeoxhklmnpstiruvj"},
        {"⁰¹²³⁴⁵⁶⁷⁸⁹₀₁₂₃₄₅₆₇₈₉", "01234567890123456789"},
        {"①②③④⑤⑥⑦⑧⑨⓪", "1234567890"},
        {"ǫ", "Q"}
    })
    -- letters from other alphabets that look like English ones
    local byCode, LOOKALIKE = {}, {}
    addPairs(byCode, {
        {"АВЕКМНОРСТУХаеорсухіјѕ", "ABEKMHOPCTYXaeopcyxijs"},
        {"ΑΒΕΖΗΙΚΜΝΟΡΤΥΧανορ", "ABEZHIKMNOPTYXavop"},
        {"₳฿₵ĐɆ₣₲Ⱨł₭Ⱡ₥₦Ø₱Ɽ₴₮Ʉ₩ӾɎⱫ", "ABCDEFGHIKLMNOPRSTUWXYZ"}
    })
    for code, letter in pairs(byCode) do LOOKALIKE[utf8.char(code)] = letter end

    return function(text)
        local ok, result = pcall(function()
            local out = {}
            for _, c in utf8.codes(text) do
                local letter = SYMBOLS[c]
                if (c >= 0x200B and c <= 0x200D) or c == 0x2060 or c == 0xFEFF -- invisible characters
                    or (c >= 0x0300 and c <= 0x036F) or (c >= 0x1AB0 and c <= 0x1AFF) -- marks stacked on letters
                    or (c >= 0x1DC0 and c <= 0x1DFF) or (c >= 0x20D0 and c <= 0x20FF)
                    or (c >= 0xFE00 and c <= 0xFE2F) then
                    letter = ""
                elseif c == 0x3000 then
                    letter = " "
                end
                if not letter then
                    if c >= 0x1D400 and c <= 0x1D6A3 then
                        local n = (c - 0x1D400) % 52
                        letter = string.char(n < 26 and 65 + n or 97 + n - 26)
                    elseif c >= 0x1D7CE and c <= 0x1D7FF then
                        letter = tostring((c - 0x1D7CE) % 10)
                    elseif c >= 0xFF01 and c <= 0xFF5E then
                        letter = string.char(c - 0xFEE0)
                    elseif c >= 0x24B6 and c <= 0x24CF then
                        letter = string.char(65 + c - 0x24B6)
                    elseif c >= 0x24D0 and c <= 0x24E9 then
                        letter = string.char(97 + c - 0x24D0)
                    elseif (c >= 0x1F130 and c <= 0x1F149) or (c >= 0x1F150 and c <= 0x1F169)
                        or (c >= 0x1F170 and c <= 0x1F189) then
                        letter = string.char(65 + (c - 0x1F130) % 32)
                    elseif c >= 0x249C and c <= 0x24B5 then -- letters in brackets
                        letter = string.char(97 + c - 0x249C)
                    elseif c >= 0x1F110 and c <= 0x1F129 then
                        letter = string.char(65 + c - 0x1F110)
                    elseif c >= 0x1F1E6 and c <= 0x1F1FF then -- flag letters
                        letter = string.char(65 + c - 0x1F1E6)
                    else
                        letter = utf8.char(c)
                    end
                end
                out[#out + 1] = letter
            end
            return (table.concat(out):gsub("%S+", function(word)
                if word:find("[A-Za-z]") then
                    return (word:gsub(utf8.charpattern, LOOKALIKE))
                end
            end))
        end)
        return ok and result or text
    end
end)()

local function cleanRichText(value)
    -- Some games expose Roblox RichText markup as literal text, e.g.
    -- <font color="#92FF67">Lovin Rose spawned!</font>. Remove tags BEFORE
    -- searching names so numbers inside color codes (like 67) cannot be misread
    -- as a Brainrot name.
    local text = tostring(value or "")
    text = text:gsub("<[^>]->", " ")
    text = text:gsub("&nbsp;", " "):gsub("&amp;", "&")
    text = text:gsub("&lt;", "<"):gsub("&gt;", ">")
    text = text:gsub("&quot;", '"'):gsub("&#39;", "'")
    return _G.NoxisPlain(text):gsub("%s+", " "):match("^%s*(.-)%s*$")
end

local function normalizeBrainrotText(value)
    -- Ignore punctuation and spacing while comparing the CLEAN visible message.
    value = string.lower(cleanRichText(value))
    return value:gsub("[^%w]", "")
end

local brainrotIndex = {}
for rarity, packed in pairs(BRAINROT_NAMES_BY_RARITY) do
	for name in string.gmatch(packed, "[^|]+") do
		brainrotIndex[string.lower(trim(name))] = {trim(name), rarity}
	end
end
local function findBrainrot(text)
	local low = string.lower(stripTags(text))
	local best, bestLen = nil, 0
	for key, info in pairs(brainrotIndex) do
		if #key > bestLen and low:find(key, 1, true) then best, bestLen = info, #key end
	end
	if best then return best[1], best[2] end
end

-- Try to find an image associated with the result toast. If the game exposes an
-- rbxassetid image, ask Roblox's public thumbnail endpoint for an HTTP(S) URL that
-- Discord can render. This may fail for private, unsupported, or non-image assets.
local function getBrainrotImageUrl(textObject)
    -- Never use unrelated GUI decoration/background images as brainrot pictures.
    -- A notification's image must be explicitly marked as a brainrot/icon/portrait.
    local httpRequest = request or http_request
    if not httpRequest and syn then httpRequest = syn.request end
    if type(httpRequest) ~= "function" then return nil end
    local function convertImage(value)
        value = tostring(value or "")
        if value:match("^https://") then return value end
        local id = value:match("rbxassetid://(%d+)") or value:match("[?&]id=(%d+)")
        if not id then return nil end
        local ok, response = pcall(function()
            return httpRequest({Url = "https://thumbnails.roblox.com/v1/assets?assetIds=" .. id .. "&size=420x420&format=Png&isCircular=false", Method = "GET"})
        end)
        if not ok or not response or type(response.Body or response.body) ~= "string" then return nil end
        local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(response.Body or response.body) end)
        local item = decodedOk and decoded and decoded.data and decoded.data[1]
        if item and item.state == "Completed" and type(item.imageUrl) == "string" then
            return item.imageUrl
        end
        return nil
    end
    local node = textObject.Parent
    for _ = 1, 3 do
        if not node or node:IsA("ScreenGui") then break end
        for _, child in ipairs(node:GetDescendants()) do
            if child:IsA("ImageLabel") or child:IsA("ImageButton") then
                local name = child.Name:lower()
                if name:find("brainrot", 1, true) or name:find("portrait", 1, true)
                    or name:find("character", 1, true) or name:find("spawnicon", 1, true) then
                    local result = convertImage(child.Image)
                    if result then return result end
                end
            end
        end
        node = node.Parent
    end
    return nil
end

-- Find a character portrait from a game-specific wiki first, then Commons.
-- Search results are NOT proof of identity: require an exact page title match.
-- HTTP endpoints can block requests; when no trustworthy match exists, omit image.
local webImageCache = {}
local function searchBrainrotImageOnWeb(brainrotName)
    if type(brainrotName) ~= "string" or brainrotName == "" then return nil end
    local cacheKey = normalizeBrainrotText(brainrotName)
    if webImageCache[cacheKey] ~= nil then return webImageCache[cacheKey] or nil end
    local httpRequest = request or http_request
    if not httpRequest and syn then httpRequest = syn.request end
    if type(httpRequest) ~= "function" then return nil end

    local function fetchJson(url)
        local ok, response = pcall(function()
            return httpRequest({Url = url, Method = "GET", Headers = {Accept = "application/json"}})
        end)
        if not ok or not response then return nil end
        local status = tonumber(response.StatusCode or response.Status or response.status_code)
        if status and (status < 200 or status >= 300) then return nil end
        local body = response.Body or response.body
        if type(body) ~= "string" then return nil end
        local parsed, result = pcall(function() return HttpService:JSONDecode(body) end)
        if parsed then return result end
        return nil
    end

    local function validImage(url)
        if type(url) ~= "string" or not url:match("^https://") then return false end
        local lower = url:lower()
        if lower:find("placeholder", 1, true) or lower:find("no_image", 1, true)
            or lower:find("noimage", 1, true) or lower:find("default_avatar", 1, true) then
            return false
        end
        return true
    end

    -- Fandom MediaWiki API: request pageimages for the exact brainrot page.
    -- A missing page, missing thumbnail or blocked API is handled gracefully.
    local wikiHosts = {
        "stealabrainrot.fandom.com",
        "steal-a-brainrot.fandom.com"
    }
    for _, host in ipairs(wikiHosts) do
        local url = "https://" .. host .. "/api.php?action=query&format=json&redirects=1" ..
            "&prop=pageimages&piprop=thumbnail&pithumbsize=600&titles=" .. HttpService:UrlEncode(brainrotName)
        local data = fetchJson(url)
        if data and data.query and type(data.query.pages) == "table" then
            for _, page in pairs(data.query.pages) do
                local title = tostring(page.title or "")
                local thumb = page.thumbnail and page.thumbnail.source
                if not page.missing and normalizeBrainrotText(title) == cacheKey and validImage(thumb) then
                    webImageCache[cacheKey] = thumb
                    return thumb
                end
            end
        end
    end

    -- Wikimedia Commons fallback: match the FULL name in the file title.
    local commonsUrl = "https://commons.wikimedia.org/w/api.php?action=query&generator=search" ..
        "&gsrsearch=" .. HttpService:UrlEncode('filetype:bitmap "' .. brainrotName .. '"') ..
        "&gsrnamespace=6&gsrlimit=10&prop=imageinfo&iiprop=url&iiurlwidth=600&format=json"
    local data = fetchJson(commonsUrl)
    if data and data.query and type(data.query.pages) == "table" then
        for _, page in pairs(data.query.pages) do
            local title = normalizeBrainrotText(tostring(page.title or ""):gsub("^File:", ""))
            local info = page.imageinfo and page.imageinfo[1]
            local imageUrl = info and (info.thumburl or info.url)
            if #cacheKey >= 4 and title:find(cacheKey, 1, true) and validImage(imageUrl) then
                webImageCache[cacheKey] = imageUrl
                return imageUrl
            end
        end
    end
    webImageCache[cacheKey] = false
    return nil
end


-- ============ SUCCESS SOUND (EZ Easy) ============
-- The mp3 is stored below and saved as "noxis success.mp3" when the script starts.
task.spawn(function()
    if not writefile then return end
    local data = ([==[
//vgZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASW5mbwAAAA8AAACeAAKI+QADBggLDBATFRgZHR4iJSYqKy4yMzc4Oz1AREVISk1PUlVXWlxfYmRnaWxucXR2eXt+gYOGiIuMkJOVmJmdnqKlpqqrrrKzt7i7vcDExcjKzc/S1dfa3N/i5Ofp7O7x9Pb5
+/4AAAA5TEFNRTMuMTAwAc0AAAAAAAAAADT/JATATQABQAACiPli5AkZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//vgZAAP
8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAA
AAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAAN
IAAAAQAAAaQUAAAgAAA0goAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVXsBl9AAbSEGm4GqzqBhszbJgZYT4HK1f/94YjYB5gjBw//594Y0IfJjSglmDAJH//+f/mZEIpZkliGmGUJ8YbAIH///zPn+aQg0RjThcmOEK0ZXQ9RhemS////
/Zt0n+Z5pCZjXlKmOORYaAxORgPswGro9z/////YrI4csz9IfGMaJ1DtvmGadkZzA0Ro6F5GKkIUYsAaH//////O4f///mS4HYYXIN5hRBCGEoBcYBoABglAVGD4BgYBoDa6v//////////////MAUBEiAWAQCghAXGgPzAWAIGgOw4AgteYEYAYMAI/////////////
///////EgAB4DQtcYDgBAGBkHgCjAWAIFgIBkAQwHgBgcAsHAKmA6ASYLYFIIAc/////////////////////////////////////wgCQeARLlGAwAIBgbCgA4wFABjA6AKAIAb0KwNLgcmAAV+xABAgAUAdGslBsqJigYCAYCgH/++JkuIALNIuuBlfAAAAADSDAAAA/
ggsLub8ACAAANIMAAAAAAAAxAAEYSLdAUNgHKG3ICI8CGUihkw2AjsyEzVvjRgoEYwRmrTxkxWrMAgAAKAUPBDmBmBCAASDAkASMM8KMweQSRAAsXuMAQGIwMAbjAwAgMFUAswAQFDBgCuMGIIkxBQnQKAQKAPmBWAyYGoAxgqACGGEEIYIwYxgwhFAkA0wEgHgaAaYH
QABgBAZGGsFcYAYF5gJgPmCmBiYDIGhgdBMigIZEAaYN4RQ8FMYYARxjHEiGYIZQZJQaRkTmimg2aCYEgRZgIALGBkEYPCrGMSHOYzhiBgggemE8COYkoHpibBkmOKNkYiwpJgVCPG0GoOZyZXpkqiemDAB4YBAI5g/gkhcVQwuxGzAZIHMv0FowqQ0zAZCLCAhjAmO6
MTIdsxBTtjDnHkMeMIcwcwZTBABCEgBF2TqdEHQ+0B25G/ZgHgHsBBAAidDEXPLmmAOAGTCXmA4BqnWgMBgABgEACo8iMANS5xI+/aDiuKKk59PTmASAanKPAOAgBQeA5Z+iBDmEcbsyYVAdBwBoXAnMAIA9pKmCwecvjme6e3LMP3csZ26S/hLIfp7cSeVicNsmeRs9
NYtSly4bcqGXdj8AL6QlJ7sAhqWTNvnP//z5r///w/+f//////V/Les/yz/8u/rHPHX/////9Rla/ecZPkVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVRoAAAO+GTHA1DwwEaHo5YgKDVmoJhkGS7Fi4ADIGNQQAJlmPCwKeigCzBIGguBBg8GpgaAA0TBh2NpikFpjEUJgqF5i0HCHYxDBEwuGgxIKQwoMIvQYiDOY8CaZhBoYgF2TAiYxA0BkEMPxxFhXMuirFhJMQidFkaMOwXMXQGMHhZ
BonmDoKmIYRmQYSGRxGmD5CmIRMAxLTFISDBgFDC0kgoM7+mEgVmHBeGNhTmAIXgJETE8LjHA2jH0IDDtDTSIxzW9/THBnDJRfzFyUDGdfhAVxpUH5o/vRq9ShvDSB1y/R4ORRxqFppWABpmjBpY0xx4PQHZw5VVUzOOAzzAsmQkCguYqAgBhMEASmEwHmEYthwfiMFg
YAZhEBgOBIwGBswgCFPkgAVjbKVUEfBwDFbRINJWuZAtW9h44ALgg0BWMhcAioBqgKhqXYqERgIBhgCCxgcBZEFpWBiA0BACAQFJgpDBAMDwHFQDVY28xBUNU79MzbM5Ob640D2YvXDb+w38NxSkmZVVgqnnZdKH3tyV//viZMmD/gdnQkdvoAAAAA0g4AABOIIJBo53
XEAAADSAAAAE+pHLWsw28K6WStMjcSXYupV7WPitDK787T2aadsGLWuBa95Rh45UYwsXO3XE2gEkwAASjLjsHZ6IgGYOB4cFDA4CdIhCIsUmAjwUMQCUwCPAUGxIBAYLCMErRMSgQUAYJAgIAooJQwViEJA46mbCMYPCxgEAmZlEYrEaFxk9CGLwcYGGhlKRGtVsJLo1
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
UQUbMSCzGgM3VTMADjBw4WcTU1UmcDHx4DLRmgIVQcxVBcEyNSSDMONQsLJGKRMdSjNyZRYwIDAaJiiZpDsAX02AiwWcM4hACFx3zlkYn4u5oQeh0FmWtmkECokqUxTJGDggxYGgmuACvVLBlA1AQUGHOBiSPQlek6o+/AWFCzgMVmi8BeFiS1mMl34QYIICALSKsjWK
1UxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVaAAAAAYCgGxgUgGAoEAwSxHjSnEVAQ+Q0ICYBINBithAmBoEQDAWDAfBAMFsDocAnayYBADxg7gTmAwAWYVhKYMhEYK
jEAQXMChMJjOIAeAAbGLQ8GEA/G69SBcMjI4NzCIhzQ2GACB5g4I5lAu5kzmR1jrJo6ExhgdJnJR5mQaBkWOBgwSxlnAhtUZxkuFwciI4DhMF5hCCBgeI6bpiWABgiEJbYwSDkFJyAjCawYRhKYphoPCSYBg8YhB6YnB2oiYhAMY2kqYdiQZDEqY2gWZgnUZah8AiFMF
ApMVQVAwWmKQimGQcmB4ZGMuHVgjiY0gE5B02kowaEEkyAsGSSoXHk4dWM0bA34taCk9MYEUYJsZIiFR4hBmOAmAHBYgDi5wkhhhi/BlAJAiLIADBk5JXJOofMKjOaAMYrDCZs0Z8j5pxpukIKUA2GVjzYMRUWGPDElgSISQb0HGSQoZksNFBwwBDYOYplGgBs4UZJhx
oARcUxiIeagYkCA5EZAAYVLJxJaL+SNUrMgSbqYIyjaAVhQWhsLhjOMwgqICwsOHVoWAFQ2jIhaJAofbk2f/++Jk1wf+fGbLI93T8AAADSAAAAE59Z0qru9agAAANIAAAARSb2FrkH0ykAYCRILPAoIBQblDIF6zKAAwkSB1A4okW+HJAKBhgmIpgOIRg4jZyTwRi2HZ
gkAhiuGZkoYhk0Dw8DJgGEpgaTpj8MwKHQqBkJHgYvBELD4YchKBgSMOwiFiwDguHjPM2SwMLjzNwBtMcUKMW3OMsShMgiSM8i2NLSkNXUWNTE2MfA+Os3kMY6+MBH1NPUoMcAcMqEWMay3N0UQN00mM6w8MwxHMLQ0MLgfMLhGMVCSMJhhMPg6MNwVM0OzfxI0o3MsQ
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
Mtg46DpmN9JWAx1jjmOeI2SFBzIZOS07LTVMTDMhc4JzmlNo1KwyWDjsN6E1i1IGGkb8x0yG6cmyBETTeOOA3UCYICHm5Kc05wLhiogHNaM5pzgVFiQaYbch12HPAEEhco24jpmONgOSCxZuTnVibbAccFiTWhOac4mQhUQjGrIbUZvLg5UdCNN455jlcM8BHcx1jhkO
Nw0QEXzQdOSk6IzaNVvMps5KTmhNQVLQz3DnsO2o0CUjDNaOOY54DXGSrM505LzfeNURTMyFzgnOaM2CVNDDWNSE4nzYNT4MVQ35jnkN1IeGBpRsxHPIbqCMYARN6c6qzkdFggQebkp0Tm8mPCgVA36DtwNhUiFAphtxHPMcKxEUYTJyWmqYmdd5TEFNRTMuMTAwLjFV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++BkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7
4mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++BkAA/w
AABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAA
CAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0g
AAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAA
AaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAA
IAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSA
AAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExB
TUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4x
MDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++BkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
TEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUz
LjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAu
MVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++BkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQA
D/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++BkAA/wAABp
AAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAA
DSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAAB
AAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQA
AAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAA
NIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAE
TEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUz
LjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAu
MVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74GQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFN
RTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEw
MC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74GQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//vi
ZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74GQAD/AA
AGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAI
AAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAA
AAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAAB
pAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAg
AAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAA
AARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFN
RTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEw
MC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74GQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVM
QU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMu
MTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4x
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74GQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/
++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//vgZAAP
8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAA
AAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAAN
IAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEA
AAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAA
ACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0
gAAABExBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARM
QU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//viZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMu
MTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwLjFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/74mQAD/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0gAAABExBTUUzLjEwMC4x
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMC4xVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/++JkAA/wAABpAAAACAAADSAAAAEAAAGkAAAAIAAANIAAAARMQU1FMy4xMDAuMVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//vgZAAP8AAAaQAAAAgAAA0gAAABAAABpAAAACAAADSAAAAETEFNRTMuMTAwLjFVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDAuMVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
]==]):gsub("%s", "")
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local value = {}
    for i = 1, #alphabet do value[alphabet:byte(i)] = i - 1 end
    local out = {}
    for i = 1, #data, 4 do
        local a, b, c, d = data:byte(i, i + 3)
        local n = value[a] * 262144 + value[b] * 4096 + (value[c] or 0) * 64 + (value[d] or 0)
        out[#out + 1] = string.char(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256)
    end
    local _, padding = data:sub(-2):gsub("=", "")
    local file = table.concat(out)
    pcall(writefile, "noxis success.mp3", file:sub(1, #file - padding))
end)

-- ============ CASE DE SAISIE ============
local function findCodesBox()
    local candidates = {}
    local function addBox(box, root, score)
        if not box:IsA("TextBox") or isOurs(box) then return end
        local hint = (box.Name .. " " .. (box.Parent and box.Parent.Name or "") .. " " .. tostring(box.PlaceholderText or "")):lower()
        if hint:find("code") then score += 100 elseif hint:find("redeem") then score += 80 elseif hint:find("input") then score += 30 end
        if isVisible(box) then score += 15 end
        table.insert(candidates, {box = box, root = root or box.Parent, score = score})
    end
    local codesRoot = PlayerGui:FindFirstChild("Codes", true)
    if codesRoot then
        local screen = codesRoot:FindFirstAncestorOfClass("ScreenGui")
        if screen then pcall(function() screen.Enabled = true end) end
        local parent = codesRoot
        while parent and parent ~= PlayerGui do
            if parent:IsA("GuiObject") then pcall(function() parent.Visible = true end) end
            parent = parent.Parent
        end
        addBox(codesRoot, codesRoot, 200)
        for _, d in ipairs(codesRoot:GetDescendants()) do addBox(d, codesRoot, 150) end
    end
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextBox") and not isOurs(d) then
            local root = d:FindFirstAncestorOfClass("ScreenGui") or d.Parent
            local base = (root and root.Name:lower():find("code")) and 100 or 0
            addBox(d, root, base)
        end
    end
    table.sort(candidates, function(a, b) return a.score > b.score end)
    for _, item in ipairs(candidates) do
        if item.box.Parent then return item.box, item.root end
    end
end

local function findSubmitButton(frame)
	if not frame then return nil end
	local words = {"submit", "redeem", "claim", "confirm", "enter", "apply", "ok"}
	for _, d in ipairs(frame:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurs(d) and isVisible(d) then
			local n, t = d.Name:lower(), ""
			pcall(function() t = d.Text:lower() end)
			for _, w in ipairs(words) do
				if w == "ok" then -- mot exact : évite "Book", "Token"...
					if n == "ok" or n == "okbutton" or n == "okbtn" or t:match("^%s*ok%s*$") then return d end
				elseif n:find(w) or t:find(w) then return d end
			end
		end
	end
end

-- Chemin exact trouvé avec le logger : PlayerGui/Codes/.../CodeRedeem/TextBox
local function findCodeBoxNow()
	local codesGui = PlayerGui:FindFirstChild("Codes")
	local redeem = codesGui and codesGui:FindFirstChild("CodeRedeem", true)
	local box = redeem and redeem:FindFirstChild("TextBox")
	if box and box:IsA("TextBox") then return box end
	return nil
end

local function getCodeBox()
	local box = findCodeBoxNow()
	if box and box.Visible then return box end
	-- fenêtre Codes fermée : on ouvre le bouton Codes (chemin vu dans le logger)
	local leftCenter = PlayerGui:FindFirstChild("LeftCenter", true)
	local codesBtn = leftCenter and leftCenter:FindFirstChild("Codes", true)
	if codesBtn and codesBtn:IsA("GuiButton") then
		clickButton(codesBtn)
		task.wait(0.4)
		box = findCodeBoxNow()
		if box then return box end
	end
	return findCodesBox()
end

local function typeInBox(code, submitNow)
	local box = getCodeBox()
	if not box then return false, "case Codes/CodeRedeem/TextBox introuvable" end
	local frame = box.Parent and box.Parent.Parent
	pcall(function()
		box:CaptureFocus(); task.wait(); box.Text = code; task.wait(); box:ReleaseFocus(false)
	end)
	if box.Text ~= code then return false, "la case n'a pas gardé le texte" end
	if submitNow then
		-- validation par Entrée, comme le jeu (FocusLost enter=true)
		pcall(function()
			box:CaptureFocus(); task.wait(); box:ReleaseFocus(true)
		end)
		task.wait(0.15)
		-- si la case n'a pas été vidée, l'Entrée n'a pas marché : clic sur Confirm
		if box.Text == code then
			local confirm = frame and frame:FindFirstChild("Confirm", true)
			if confirm then clickButton(confirm) end
		end
	end
	return true, submitNow and "soumis" or "écrit"
end

-- ============ RÉSULTAT ============
local function colorOf(o)
	local ok, c = pcall(function() return o.TextColor3 end)
	return ok and c or nil
end
local function isGreenText(o)
	local c = colorOf(o)
	return c and c.G > 0.55 and c.G > c.R + 0.15 and c.G > c.B + 0.1
end
local function isRedText(o)
	local c = colorOf(o)
	return c and c.R > 0.7 and c.G < 0.45 and c.B < 0.45
end
local function snapshot()
	local snap = {}
	for _, root in ipairs({PlayerGui, game:GetService("CoreGui")}) do
		local ok, list = pcall(function() return root:GetDescendants() end)
		if ok then
			for _, o in ipairs(list) do
				if o:IsA("TextLabel") or o:IsA("TextButton") then snap[o] = tostring(o.Text) end
			end
		end
	end
	return snap
end

local pendingOutcomes = {} -- codes soumis en attente de réponse, dans l'ordre

local function watchOutcome(code, entry)
	local snap = entry.snap
	local deadline = os.clock() + 12
	local success, rejected, brainrot, rarity, greenText = false, false, nil, nil, nil
	local toastObj = nil
	local playedSound = false
	repeat
		if pendingOutcomes[1] == entry then -- le plus ancien code lit les réponses en premier
		for _, root in ipairs({PlayerGui, game:GetService("CoreGui")}) do
			local ok, list = pcall(function() return root:GetDescendants() end)
			if ok then
				for _, o in ipairs(list) do
					if (o:IsA("TextLabel") or o:IsA("TextButton")) and not isOurs(o) and isVisible(o) then
						local txt = tostring(o.Text)
						if txt ~= "" and snap[o] ~= txt then
							local low = string.lower(stripTags(txt))
							local invalidMessage = low:find("the code is invalid", 1, true)
								or low:find("code is invalid", 1, true)
								or low:find("invalid code", 1, true)
								or low:find("code is wrong", 1, true)
								or low:find("code has expired", 1, true)
								or low:find("expired code", 1, true)
								or low:find("not a valid code", 1, true)
							if invalidMessage or (isRedText(o) and (low:find("invalid") or low:find("expired") or low:find("wrong") or low:find("cannot"))) then
								rejected = true
								entry.seen[o] = txt
							elseif isGreenText(o) and (low:find("spawn") or low:find("redeem") or low:find("success") or low:find("reward")) then
								if not success then deadline = math.min(deadline, os.clock() + 2) end
								success = true
								entry.seen[o] = txt
								greenText = stripTags(txt)
								toastObj = o
								local n, r = findBrainrot(txt)
								if n then brainrot, rarity = n, r end
							end
						end
					end
				end
			end
		end
		if rejected and not success then break end
		if success and not playedSound then playedSound = true; playSuccess() end
		if success and brainrot then break end
		end
		task.wait(0.25)
	until os.clock() >= deadline

	local index = table.find(pendingOutcomes, entry)
	if index then table.remove(pendingOutcomes, index) end
	-- les messages déjà attribués à ce code ne comptent pas pour les suivants
	for _, other in ipairs(pendingOutcomes) do
		for o, txt in pairs(entry.seen) do other.snap[o] = txt end
	end

	local key = string.lower(code):gsub("%s", "")
	if success then
		partsCount = 1
		retryPending = false
		local info = brainrot and (brainrot .. " (" .. tostring(rarity) .. ")") or "Aucun Brainrot détecté"
		log("REDEEM OK : " .. code, ON)
		state.redeemed += 1
		setCounter()
		if not sentKeys[key] then
			rememberSent(key)
			sendWebhook("success", code, info .. (greenText and ("\n" .. greenText) or ""), (toastObj and getBrainrotImageUrl(toastObj)) or (brainrot and searchBrainrotImageOnWeb(brainrot)) or nil)
		end
		if state.redeemed >= CONFIG.maxCodes then
			log("LIMITE ATTEINTE (" .. CONFIG.maxCodes .. ")", GOLD)
			state.running = false
			startBtn.Text = "START"
			startBtn.BackgroundColor3 = GOLD
		end
	elseif rejected then
		log("REFUSÉ : " .. code, RED)
		sendWebhook("invalid", code, "Le jeu a refusé ce code")
		if entry.onRejected then task.spawn(entry.onRejected) end
	else
		log("PAS DE RÉPONSE : " .. code, MUTED)
		sendWebhook("failed", code, "Aucun message de résultat dans le délai")
	end
end

local function redeem(code, instant, onRejected)
	state.submissionNumber += 1
	if CONFIG.submitAfter > 0 and not instant then
		log("ATTENTE " .. CONFIG.submitAfter .. "s avant validation")
		task.wait(CONFIG.submitAfter)
	end
	local snap = snapshot() -- juste avant de valider
	local ok, how = typeInBox(code, true)
	if not ok then
		log("ÉCHEC SAISIE : " .. tostring(how), RED)
		return
	end
	log("SOUMIS : " .. code .. " (" .. how .. ")")
	local entry = {snap = snap, seen = {}, onRejected = onRejected}
	table.insert(pendingOutcomes, entry)
	task.spawn(watchOutcome, code, entry)
end

-- ============ CAPTURE (PlayerGui) ============
local TRIGGERS = {"use%s+the%s+codes?", "use%s+codes?", "redeem%s+the%s+codes?", "redeem%s+codes?",
	"try%s+this%s+codes?", "put%s+the%s+codes?", "write%s+the%s+codes?", "new%s+codes?",
	"codes?%s+is%f[%W]", "codes?%s*:", "the%s+codes?%s+is%f[%W]"}
local NOT_CODES = {["is"]=true, ["in"]=true, ["at"]=true, ["on"]=true, ["the"]=true, ["a"]=true, ["an"]=true,
	["to"]=true, ["for"]=true, ["soon"]=true, ["coming"]=true, ["will"]=true, ["when"]=true,
	["invalid"]=true, ["expired"]=true, ["wrong"]=true, ["incorrect"]=true, ["valid"]=true, ["not"]=true}
local WORDS = {three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8, nine = 9, ten = 10}

local function isRiddle(text)
	local low = string.lower(stripTags(text))
	return low:find("riddle") ~= nil
end

local function findCode(text)
	local clean = stripTags(text)
	local low = clean:lower()
	for _, t in ipairs(TRIGGERS) do
		local s, e = low:find(t)
		if s then
			local rest = clean:sub(e + 1):gsub("^%s*:", "")
			rest = rest:gsub("^%s+[Ii][Ss]%f[%W]", "")
			local word = rest:match("^%s*:?%s*([%w]+)")
			if word and #word <= 32 and not NOT_CODES[word:lower()] then
				word = word:upper():gsub("[^A-Z0-9]", "")
				if word ~= "" then return word end
			end
		end
	end
end

local function findLength(text)
	local low = stripTags(text):lower()
	local n = low:match("(%d+)%s+letter") or low:match("(%d+)%s+character")
	if n then return tonumber(n) end
	for w, v in pairs(WORDS) do
		if low:find(w .. "%s+letter") or low:find(w .. "%s+character") then return v end
	end
end

local function findWords(text)
	local low = stripTags(text):lower()
	-- Le jeu peut annoncer le nombre de fragments comme "3 parts", "3 words" ou "3 pieces".
	local n = low:match("(%d+)%s+words?") or low:match("(%d+)%s+parts?") or low:match("(%d+)%s+pieces?")
	if n then return tonumber(n) end
	for w, v in pairs(WORDS) do
		if low:find(w .. "%s+words?") or low:find(w .. "%s+parts?") or low:find(w .. "%s+pieces?") then return v end
	end
end

-- ============ RIDDLE SOLVER ============



-- renvoie le code seulement si TOUS les morceaux sont connus
local function solveRiddle(text)
	return nil -- désactivé : tout passe par l'IA (SpyderSammy uniquement)
end

local solved = {}
local asked = {}

local function askAI(question)
	if not request or (CONFIG.apiKey == "" and CONFIG.workerUrl == "") then return nil, "IA absente (ni worker ni clé) ou request() indisponible" end
	local PAYLOAD = {
			model = CONFIG.aiModel,
			temperature = 0,
			max_tokens = 80,
			messages = {
				{role = "system", content = "Solve Roblox Steal a Brainrot code riddles. Answer ONLY about SpyderSammy, the creator of the game. Every question is about SpyderSammy. Solve every part in order and concatenate answers. Reply with ONLY uppercase A-Z letters and digits, no spaces or punctuation. If uncertain, reply ?."},
				{role = "user", content = (question:gsub("%f[%w][Mm][Yy]%f[%W]", "SpyderSammy's"):gsub("%f[%w][Yy][Oo][Uu][Rr]%f[%W]", "SpyderSammy's"))},
			},
		}
	local PAYLOAD_TEXT = PAYLOAD.messages[1].content .. "\n\n" .. PAYLOAD.messages[2].content
	local ok, res = pcall(request, {
		Url = (CONFIG.workerUrl ~= "" and CONFIG.workerUrl) or "https://api.groq.com/openai/v1/chat/completions",
		Method = "POST",
		Headers = {
			["content-type"] = "application/json",
			["Authorization"] = (CONFIG.apiKey ~= "" and ("Bearer " .. CONFIG.apiKey)) or nil,
		},
		Body = HttpService:JSONEncode(CONFIG.workerUrl ~= "" and {message = PAYLOAD_TEXT} or PAYLOAD),
	})
	if not ok or not res then return nil, "requête Groq impossible" end
	local status = tonumber(res.StatusCode or res.Status or res.status_code)
	local body = res.Body or res.body or ""
	if status ~= 200 then
		local detail = tostring(body):gsub("[%r%n]", " "):sub(1, 180)
		return nil, "Groq HTTP " .. tostring(status) .. (detail ~= "" and (" : " .. detail) or "")
	end
	local decoded, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not decoded or type(data) ~= "table" then return nil, "réponse Groq illisible" end
	local choice = data.choices and data.choices[1]
	local raw = choice and choice.message and choice.message.content
	if type(raw) ~= "string" then return nil, "réponse Groq vide" end
	raw = trim(raw)
	local code = raw:upper():gsub("[^A-Z0-9]", "")
	if not raw:find("?", 1, true) and code ~= "" and #code <= 32 then return code end
	return nil, "Groq n'est pas sûr de la réponse"
end

local MAX_TRIES = 3

local function submitAnswer(answer, question, tried)
	if not tried then
		if solved[answer] then return end
		tried = {}
	end
	solved[answer] = true
	table.insert(tried, answer)
	log("ÉNIGME : essai " .. #tried .. " : " .. answer, GOLD)
	if not CONFIG.autoRedeem then
		typeInBox(answer, false)
		return
	end
	redeem(answer, true, function() -- appelé seulement si le jeu refuse
		if not state.running or #tried >= MAX_TRIES then return end
		local code, err = askAI(question .. "\nThese codes were rejected: " .. table.concat(tried, ", ")
			.. ". Give your next best guess, different from those.")
		if not code then log("IA : " .. err, RED) return end
		if table.find(tried, code) then log("IA : même réponse, abandon", RED) return end
		submitAnswer(code, question, tried)
	end)
end

-- ============ ACCUMULATION (logique BRN) ============
-- Chaque morceau est ajouté au précédent et soumis : invalid -> on garde tout et on attend la suite.
-- Arrêt seulement sur redeemed / Spawned / sold out (géré dans onAnnouncement).
local accumCode = ""
local function feedFragment(frag)
	accumCode = accumCode .. frag
	if not CONFIG.autoRedeem then
		log("ÉCRIT : " .. accumCode, GOLD)
		typeInBox(accumCode, false)
		return
	end
	log("PARTIE : " .. frag .. " → essai " .. accumCode, GOLD)
	redeem(accumCode, false, function()
		log("INVALID → je garde " .. accumCode .. ", j'attends le prochain morceau", GOLD)
	end)
end

local lastAIcall = 0
local function onAnnouncement(text)
	local clean = trim(stripTags(text))
	if clean ~= "" then log("REÇU : " .. clean, MUTED) end
	if not state.running then return end
	local lowClean = clean:lower()
	-- Arrêt : code redeemed, spawned ou sold out (le scanner s'arrête sans rien envoyer)
	if lowClean:find("code%s+is%s+redeemed") or lowClean:find("spawned!") or lowClean:find("code%s+is%s+sold%s*out") then
		log("ARRÊT : " .. clean, RED)
		accumCode = ""
		state.running = false
		startBtn.Text = "START SCANNER"
		startBtn.BackgroundColor3 = GOLD
		return
	end
	local now = os.clock()
	if clean == lastText and now - lastTime < 1 then return end
	lastText, lastTime = clean, now

	if CONFIG.riddle then
		local answer = solveRiddle(text)
		if answer then
			task.spawn(submitAnswer, answer, clean)
			return
		end
		local low = clean:lower()
		local isStatus = lowClean:find("invalid") or lowClean:find("redeemed") or lowClean:find("spawned")
			or lowClean:find("sold%s*out") or lowClean:find("expired") or lowClean:find("does not exist")
		local isQuestion = clean:find("?", 1, true) or lowClean:match("^%s*what") or lowClean:match("^%s*who") or lowClean:match("^%s*how") or lowClean:match("^%s*where") or lowClean:match("^%s*when") or lowClean:match("^%s*which") or lowClean:find("%f[%w]my%f[%W]") or lowClean:find("%f[%w]your%f[%W]")
		if (CONFIG.apiKey ~= "" or CONFIG.workerUrl ~= "") and isQuestion and not isStatus and not findCode(text) and os.clock() - lastAIcall > 4 then
			lastAIcall = os.clock()
			if asked[clean] then return end
			asked[clean] = true
			log("IA : réflexion...", GOLD)
			task.spawn(function()
				local code, err = askAI(clean)
				if not state.running then return end
				if code then submitAnswer(code, clean) else log("IA : " .. err, RED) end
			end)
			return
		end
	end

	if CONFIG.riddle and isRiddle(text) then
		if CONFIG.safeRiddle then
			log("RIDDLE ignoré (pipeline continue)", GOLD)
			return
		end
	end

	local len = findLength(text)
	if len then expectedLength = len end
	local words = findWords(text)
	if words then
		multiWord = words > 1
		partsCount = math.clamp(words, 1, CONFIG.maxParts)
	end

	local code = findCode(text)
	if not code then return end
	log("CAPTURÉ : " .. code, GOLD)
	sendWebhook("captured", code, "Morceau reçu")
	feedFragment(code)
end

-- UI-only announcement detection: no RemoteEvent is accessed or connected.
local watched = setmetatable({}, {__mode = "k"})
local lastObserved = setmetatable({}, {__mode = "k"})
local notificationRoots = {PlayerGui}
pcall(function() table.insert(notificationRoots, game:GetService("CoreGui")) end)
local function inspectAnnouncement(o)
    if not o or not o.Parent or isOurs(o) then return end
    if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
    if not isVisible(o) then lastObserved[o] = nil; return end
    local text = tostring(o.Text or "")
    if text:gsub("%s", "") == "" or lastObserved[o] == text then return end
    lastObserved[o] = text

    -- Les annonces serveur sont lues dans le toast visible en haut de l'écran.
    -- On accepte aussi les messages de code/riddle, même si le jeu réutilise un label générique.
    local low = stripTags(text):lower()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    local atTop = viewport and o.AbsolutePosition.Y <= math.max(180, viewport.Y * 0.38)
    local node, namedToast = o, false
    while node and node ~= PlayerGui do
        local n = node.Name:lower()
        if n:find("notif") or n:find("toast") or n:find("announce") or n:find("broadcast") or n:find("topbar") then
            namedToast = true
            break
        end
        node = node.Parent
    end
    local relevant = namedToast or atTop or low:find("code", 1, true) or low:find("riddle", 1, true)
        or low:find("invalid", 1, true) or low:find("expired", 1, true)
    if relevant then onAnnouncement(text) end
end
local function watchLabel(o)
    if watched[o] or isOurs(o) then return end
    if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
    watched[o] = true
    o:GetPropertyChangedSignal("Text"):Connect(function() inspectAnnouncement(o) end)
    o:GetPropertyChangedSignal("Visible"):Connect(function() inspectAnnouncement(o) end)
    -- Some games reuse a label and only toggle an ancestor; periodic visible scan below catches it.
    task.defer(inspectAnnouncement, o)
end
local function scanVisibleAnnouncementText()
    for _, root in ipairs(notificationRoots) do
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, o in ipairs(descendants) do
                if (o:IsA("TextLabel") or o:IsA("TextButton")) and not isOurs(o) then
                    inspectAnnouncement(o)
                end
            end
        end
    end
end
for _, root in ipairs(notificationRoots) do
    local ok, descendants = pcall(function() return root:GetDescendants() end)
    if ok then for _, d in ipairs(descendants) do watchLabel(d) end end
    pcall(function() root.DescendantAdded:Connect(function(d) task.defer(watchLabel, d) end) end)
end
-- Polling covers top toasts whose text or visibility is updated by the game UI.
task.spawn(function()
    while gui.Parent do
        if state.running then scanVisibleAnnouncementText() end
        task.wait(0.35)
    end
end)

-- ============ START / STOP ============
local function setRunning(on)
	state.running = on
	startBtn.Text = on and "STOP SCANNER" or "START SCANNER"
	startBtn.BackgroundColor3 = on and RED or GOLD
	if on then log("Démarré", ON) else setStatus("IDLE", MUTED) end
end
startBtn.MouseButton1Click:Connect(function() setRunning(not state.running) end)

UIS.InputBegan:Connect(function(input, processed)
	if waitingKey and input.UserInputType == Enum.UserInputType.Keyboard then
		waitingKey = false
		CONFIG.keybind = input.KeyCode
		keyBtn.Text = input.KeyCode.Name
		return
	end
	if processed then return end
	if input.KeyCode == CONFIG.keybind then setRunning(not state.running) end
end)

-- SEND : envoie le texte du champ dans le pipeline comme si le jeu l'avait affiché
sendBtn.MouseButton1Click:Connect(function()
	local msg = testBox.Text
	if msg == "" then return end
	log("TEST : " .. msg)
	onAnnouncement(msg)
end)

setCounter()
if CONFIG.autoStart then setRunning(true) end
log("Prêt — mets ton webhook dans CONFIG.webhook")

-- ============ TOP NOTIFICATION (listener direct, comme le BRN) ============
-- Écoute les TextLabel de PlayerGui.TopNotification : chaque changement de texte
-- est envoyé à onAnnouncement (le filtre de doublons est déjà dans onAnnouncement).
local topHooked = setmetatable({}, {__mode = "k"})
local function hookTopLabel(label, isNew)
	if topHooked[label] then return end
	topHooked[label] = true
	label:GetPropertyChangedSignal("Text"):Connect(function()
		local t = label.Text
		if t and t ~= "" and CONFIG.source == "top" then onAnnouncement(t) end
	end)
	-- un label qui vient d'apparaître : son texte est neuf, on le traite tout de suite
	if isNew and label.Text ~= "" and CONFIG.source == "top" then onAnnouncement(label.Text) end
end
local function hookTopNotification(top)
	for _, d in ipairs(top:GetDescendants()) do
		if d:IsA("TextLabel") then hookTopLabel(d, false) end
	end
	top.DescendantAdded:Connect(function(d)
		if d:IsA("TextLabel") then hookTopLabel(d, true) end
	end)
end
local existingTop = PlayerGui:FindFirstChild("TopNotification")
if existingTop then
	hookTopNotification(existingTop)
else
	local waitConn
	waitConn = PlayerGui.ChildAdded:Connect(function(c)
		if c.Name == "TopNotification" then
			waitConn:Disconnect()
			hookTopNotification(c)
		end
	end)
end
log("Écoute TopNotification active", GOLD)

-- ============ SOURCE : REMOTE (OnClientEvent) ============
local function resolveNotifyRemote()
	if _G.PhiNotifyRemote then return _G.PhiNotifyRemote end
	-- chemin trouvé avec le logger : ReplicatedStorage.Packages.Net.RE/NotificationService/Notify
	local direct = game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
	local netDirect = direct and direct:FindFirstChild("Net")
	local notifyDirect = netDirect and netDirect:FindFirstChild("RE/NotificationService/Notify", true)
	if notifyDirect and notifyDirect:IsA("RemoteEvent") then return notifyDirect end
	local packages = game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
	local Net = packages and packages:FindFirstChild("Net")
	if not Net then return nil end
	local getinfo = debug and (debug.getinfo or debug.info)
	if getgc and getinfo and getconnections then
		for _, d in ipairs(Net:GetDescendants()) do
			if d:IsA("RemoteEvent") then
				local ok, cs = pcall(getconnections, d.OnClientEvent)
				if ok then
					for _, c in ipairs(cs) do
						local f, fn = pcall(function() return c.Function end)
						if f and type(fn) == "function" then
							local i, info = pcall(getinfo, fn)
							if i and tostring(info.short_src or info.source or ""):find("NotificationController", 1, true) then
								return d
							end
						end
					end
				end
			end
		end
	end
	return nil
end
local remoteConn = nil
local function startRemote()
	if remoteConn then return true end
	local r = resolveNotifyRemote()
	if not r then return false end
	remoteConn = r.OnClientEvent:Connect(function(txt)
		if CONFIG.source == "remote" and type(txt) == "string" then onAnnouncement(txt) end
	end)
	return true
end
if not startRemote() then CONFIG.source = "top" end

-- ============ BOUTON SOURCE (onglet Redeemer) ============
local sourceBtn = make("TextButton", {Position = UDim2.fromOffset(12, 312), Size = UDim2.new(1, -24, 0, 24),
	BackgroundColor3 = BG2, BorderSizePixel = 0, Text = (CONFIG.source == "remote") and "SOURCE : REMOTE (Notify)" or "SOURCE : TOP NOTIFICATION", TextColor3 = GOLD,
	Font = Enum.Font.GothamBold, TextSize = 10}, tabRedeem)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, sourceBtn)
sourceBtn.MouseButton1Click:Connect(function()
	if CONFIG.source == "top" then
		if startRemote() then
			CONFIG.source = "remote"
			sourceBtn.Text = "SOURCE : REMOTE (OnClientEvent)"
			log("Source : OnClientEvent", GOLD)
		else
			log("Remote introuvable (getconnections absent) : reste sur TopNotification", RED)
		end
	else
		CONFIG.source = "top"
		sourceBtn.Text = "SOURCE : TOP NOTIFICATION"
		log("Source : TopNotification", GOLD)
	end
end)
