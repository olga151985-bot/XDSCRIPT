local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local isEspEnabled = false
local isPlayerLockEnabled = false
local isFastestLockEnabled = false
local isLockToggled = false
local isStretchEnabled = false
local isCollapsed = false
local activeTargets = {}

local isTripActive = false
local tripEndTime = 0
local tripResetTween = nil

local COLOR_VISIBLE = Color3.fromRGB(255, 150, 220)
local COLOR_HIDDEN  = Color3.fromRGB(180, 120, 255)
local COLOR_BG      = Color3.fromRGB(45, 25, 60)
local COLOR_BG_ON   = Color3.fromRGB(90, 40, 110)
local COLOR_STROKE  = Color3.fromRGB(255, 180, 230)
local COLOR_TEXT    = Color3.fromRGB(255, 240, 255)
local FONT          = Enum.Font.FredokaOne

local STUDS_TO_METERS = 0.28
local BASE_FOV = 70
local STRETCH_FOV = 110

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NyashkaGui :3"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local tracerGui = Instance.new("ScreenGui")
tracerGui.Name = "NyashkaTracers :3"
tracerGui.IgnoreGuiInset = true
tracerGui.ResetOnSpawn = false
tracerGui.Parent = playerGui

local container = Instance.new("Frame")
container.Name = "MainContainer"
container.Size = UDim2.new(0, 195, 0, 240)
container.AnchorPoint = Vector2.new(1, 0)
container.Position = UDim2.new(1, -15, 0, 15)
container.BackgroundTransparency = 1
container.Parent = screenGui

local collapseButton = Instance.new("TextButton")
collapseButton.Name = "CollapseButton"
collapseButton.Size = UDim2.new(0, 30, 0, 240)
collapseButton.Position = UDim2.new(0, 0, 0, 0)
collapseButton.BackgroundColor3 = COLOR_BG
collapseButton.TextColor3 = COLOR_TEXT
collapseButton.Font = FONT
collapseButton.TextSize = 16
collapseButton.Text = ">"
collapseButton.Parent = container

local collapseCorner = Instance.new("UICorner")
collapseCorner.CornerRadius = UDim.new(0, 10)
collapseCorner.Parent = collapseButton

local collapseStroke = Instance.new("UIStroke")
collapseStroke.Color = COLOR_STROKE
collapseStroke.Thickness = 2
collapseStroke.Parent = collapseButton

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 160, 0, 40)
toggleButton.Position = UDim2.new(0, 35, 0, 0)
toggleButton.BackgroundColor3 = COLOR_BG
toggleButton.TextColor3 = COLOR_TEXT
toggleButton.Font = FONT
toggleButton.TextSize = 14
toggleButton.Text = "Смотреть связь :3"
toggleButton.Parent = container

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = toggleButton

local buttonStroke = Instance.new("UIStroke")
buttonStroke.Color = COLOR_HIDDEN
buttonStroke.Thickness = 2
buttonStroke.Parent = toggleButton

local lockButton = Instance.new("TextButton")
lockButton.Name = "PlayerLockButton"
lockButton.Size = UDim2.new(0, 160, 0, 40)
lockButton.Position = UDim2.new(0, 35, 0, 45)
lockButton.BackgroundColor3 = COLOR_BG
lockButton.TextColor3 = COLOR_TEXT
lockButton.Font = FONT
lockButton.TextSize = 14
lockButton.Text = "Няшный лок (ближний): выкл"
lockButton.Parent = container

local lockCorner = Instance.new("UICorner")
lockCorner.CornerRadius = UDim.new(0, 10)
lockCorner.Parent = lockButton

local lockStroke = Instance.new("UIStroke")
lockStroke.Color = COLOR_HIDDEN
lockStroke.Thickness = 2
lockStroke.Parent = lockButton

local fastestButton = Instance.new("TextButton")
fastestButton.Name = "FastestLockButton"
fastestButton.Size = UDim2.new(0, 160, 0, 40)
fastestButton.Position = UDim2.new(0, 35, 0, 90)
fastestButton.BackgroundColor3 = COLOR_BG
fastestButton.TextColor3 = COLOR_TEXT
fastestButton.Font = FONT
fastestButton.TextSize = 14
fastestButton.Text = "Няшный лок (быстрый): выкл"
fastestButton.Parent = container

local fastestCorner = Instance.new("UICorner")
fastestCorner.CornerRadius = UDim.new(0, 10)
fastestCorner.Parent = fastestButton

local fastestStroke = Instance.new("UIStroke")
fastestStroke.Color = COLOR_HIDDEN
fastestStroke.Thickness = 2
fastestStroke.Parent = fastestButton

local tripButton = Instance.new("TextButton")
tripButton.Name = "TripButton"
tripButton.Size = UDim2.new(0, 160, 0, 40)
tripButton.Position = UDim2.new(0, 35, 0, 135)
tripButton.BackgroundColor3 = COLOR_BG
tripButton.TextColor3 = COLOR_TEXT
tripButton.Font = FONT
tripButton.TextSize = 14
tripButton.Text = "Ня~ трип :3"
tripButton.Parent = container

local tripCorner = Instance.new("UICorner")
tripCorner.CornerRadius = UDim.new(0, 10)
tripCorner.Parent = tripButton

local tripStroke = Instance.new("UIStroke")
tripStroke.Color = COLOR_HIDDEN
tripStroke.Thickness = 2
tripStroke.Parent = tripButton

local stretchButton = Instance.new("TextButton")
stretchButton.Name = "StretchButton"
stretchButton.Size = UDim2.new(0, 160, 0, 40)
stretchButton.Position = UDim2.new(0, 35, 0, 180)
stretchButton.BackgroundColor3 = COLOR_BG
stretchButton.TextColor3 = COLOR_TEXT
stretchButton.Font = FONT
stretchButton.TextSize = 14
stretchButton.Text = "Ня~ растяг :3"
stretchButton.Parent = container

local stretchCorner = Instance.new("UICorner")
stretchCorner.CornerRadius = UDim.new(0, 10)
stretchCorner.Parent = stretchButton

local stretchStroke = Instance.new("UIStroke")
stretchStroke.Color = COLOR_HIDDEN
stretchStroke.Thickness = 2
stretchStroke.Parent = stretchButton

local creditLabel = Instance.new("TextLabel")
creditLabel.Name = "CreditLabel"
creditLabel.Size = UDim2.new(0, 160, 0, 16)
creditLabel.Position = UDim2.new(0, 35, 0, 223)
creditLabel.BackgroundTransparency = 1
creditLabel.Text = "создано Астольфо и DeepSeek :3"
creditLabel.TextColor3 = COLOR_STROKE
creditLabel.TextStrokeTransparency = 0.6
creditLabel.Font = FONT
creditLabel.TextSize = 10
creditLabel.TextScaled = true
creditLabel.Parent = container

local lockCircle = Instance.new("TextButton")
lockCircle.Name = "LockCircle"
lockCircle.Size = UDim2.new(0, 70, 0, 70)
lockCircle.AnchorPoint = Vector2.new(0.5, 0.5)
lockCircle.Position = UDim2.new(1, -70, 1, -120)
lockCircle.BackgroundColor3 = COLOR_BG
lockCircle.BackgroundTransparency = 0.15
lockCircle.TextColor3 = COLOR_TEXT
lockCircle.Font = FONT
lockCircle.TextSize = 10
lockCircle.TextScaled = true
lockCircle.Text = "ня~ :3"
lockCircle.AutoButtonColor = false
lockCircle.Parent = screenGui

local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(0.5, 0)
circleCorner.Parent = lockCircle

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = COLOR_HIDDEN
circleStroke.Thickness = 2
circleStroke.Parent = lockCircle

local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil
local dragMoved = false

lockCircle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragMoved = false
		dragStart = input.Position
		startPos = lockCircle.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

lockCircle.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		if delta.Magnitude > 5 then
			dragMoved = true
		end
		lockCircle.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

lockCircle.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not dragMoved then
			isLockToggled = not isLockToggled
			circleStroke.Color = isLockToggled and COLOR_VISIBLE or COLOR_HIDDEN
			lockCircle.BackgroundColor3 = isLockToggled and COLOR_BG_ON or COLOR_BG
			lockCircle.Text = isLockToggled and "лок ~ :3" or "ня~ :3"
		end
		dragging = false
	end
end)

local colorCorrection = Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "NyashkaTrip"
colorCorrection.Enabled = false
colorCorrection.Parent = workspace.CurrentCamera

local blurEffect = Instance.new("BlurEffect")
blurEffect.Name = "NyashkaTripBlur"
blurEffect.Enabled = false
blurEffect.Size = 0
blurEffect.Parent = workspace.CurrentCamera

local function startTrip()
	if isTripActive then return end
	if tripResetTween then tripResetTween:Cancel() end
	isTripActive = true
	tripEndTime = os.clock() + 10
	tripButton.Text = "Трип идёт ~ :3"
	tripStroke.Color = COLOR_VISIBLE
	tripButton.BackgroundColor3 = COLOR_BG_ON

	colorCorrection.Enabled = true
	colorCorrection.Negative = true
	colorCorrection.Contrast = 0.75
	colorCorrection.Saturation = 0.8
	colorCorrection.Brightness = 0.1
	colorCorrection.TintColor = Color3.fromRGB(255, 200, 255)

	blurEffect.Enabled = true
	blurEffect.Size = 6
end

local function stopTrip()
	isTripActive = false
	tripButton.Text = "Ня~ трип :3"
	tripStroke.Color = COLOR_HIDDEN
	tripButton.BackgroundColor3 = COLOR_BG

	if tripResetTween then tripResetTween:Cancel() end
	tripResetTween = TweenService:Create(
		colorCorrection,
		TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{Contrast = 0, Saturation = 0, Brightness = 0, TintColor = Color3.fromRGB(255, 255, 255)}
	)
	tripResetTween:Play()

	local blurTween = TweenService:Create(
		blurEffect,
		TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{Size = 0}
	)
	blurTween:Play()
	task.delay(0.5, function()
		if not isTripActive then
			colorCorrection.Negative = false
			colorCorrection.Enabled = false
			blurEffect.Size = 0
			blurEffect.Enabled = false
		end
	end)
end

local function createTargetUI(player, character)
	if not character then return end
	local hrp = character:WaitForChild("HumanoidRootPart", 5)
	if not hrp then return end

	local oldGui = playerGui:FindFirstChild(player.Name .. "_ESP")
	if oldGui then oldGui:Destroy() end
	local oldTracer = tracerGui:FindFirstChild(player.Name .. "_Tracer")
	if oldTracer then oldTracer:Destroy() end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = player.Name .. "_ESP"
	billboard.Adornee = hrp
	billboard.Size = UDim2.fromScale(4.5, 7.2)
	billboard.AlwaysOnTop = true
	billboard.Enabled = isEspEnabled
	billboard.ResetOnSpawn = false
	billboard.Parent = playerGui

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "PlayerName"
	nameLabel.Size = UDim2.new(1, 0, 0.14, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "связь: " .. player.Name
	nameLabel.TextColor3 = COLOR_HIDDEN
	nameLabel.TextStrokeTransparency = 0
	nameLabel.Font = FONT
	nameLabel.TextScaled = true
	nameLabel.Parent = billboard

	local frame = Instance.new("Frame")
	frame.Name = "BoxFrame"
	frame.Size = UDim2.new(0.9, 0, 0.72, 0)
	frame.Position = UDim2.new(0.05, 0, 0.14, 0)
	frame.BackgroundTransparency = 1
	frame.Parent = billboard

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLOR_HIDDEN
	stroke.Thickness = 2
	stroke.Parent = frame

	local distLabel = Instance.new("TextLabel")
	distLabel.Name = "DistanceLabel"
	distLabel.Size = UDim2.new(1, 0, 0.13, 0)
	distLabel.Position = UDim2.new(0, 0, 0.87, 0)
	distLabel.BackgroundTransparency = 1
	distLabel.Text = "0м"
	distLabel.TextColor3 = COLOR_HIDDEN
	distLabel.TextStrokeTransparency = 0
	distLabel.Font = FONT
	distLabel.TextScaled = true
	distLabel.Parent = billboard

	local tracerLine = Instance.new("Frame")
	tracerLine.Name = player.Name .. "_Tracer"
	tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	tracerLine.BorderSizePixel = 0
	tracerLine.BackgroundColor3 = COLOR_HIDDEN
	tracerLine.Visible = false
	tracerLine.Parent = tracerGui

	table.insert(activeTargets, {
		character = character,
		hrp = hrp,
		billboard = billboard,
		stroke = stroke,
		nameLabel = nameLabel,
		distLabel = distLabel,
		tracerLine = tracerLine
	})
end

local function setupPlayer(player)
	if player == localPlayer then return end
	if player.Character then
		task.spawn(createTargetUI, player, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		createTargetUI(player, char)
	end)
end

for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end
Players.PlayerAdded:Connect(setupPlayer)

local visRayParams = RaycastParams.new()
visRayParams.FilterType = Enum.RaycastFilterType.Exclude
visRayParams.IgnoreWater = true

local function isPlayerVisibleAndOnScreen(camera, character, targetPart)
	local origin = camera.CFrame.Position
	local dir = targetPart.Position - origin
	local ignore = {character}
	if localPlayer.Character then
		table.insert(ignore, localPlayer.Character)
	end
	visRayParams.FilterDescendantsInstances = ignore
	local result = workspace:Raycast(origin, dir, visRayParams)
	if result ~= nil then return false end
	local screenPos, onScreen = camera:WorldToViewportPoint(targetPart.Position)
	return onScreen and screenPos.Z > 0
end

local function hasAnyVisiblePlayer(camera)
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			local character = player.Character
			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local targetPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
				if humanoid and humanoid.Health > 0 and targetPart then
					if isPlayerVisibleAndOnScreen(camera, character, targetPart) then
						return true
					end
				end
			end
		end
	end
	return false
end

local function getClosestVisiblePlayer(camera)
	local closestPart = nil
	local shortestDistance = math.huge
	local origin = camera.CFrame.Position
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			local character = player.Character
			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local targetPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
				if humanoid and humanoid.Health > 0 and targetPart then
					if isPlayerVisibleAndOnScreen(camera, character, targetPart) then
						local dist = (targetPart.Position - origin).Magnitude
						if dist < shortestDistance then
							shortestDistance = dist
							closestPart = targetPart
						end
					end
				end
			end
		end
	end
	return closestPart
end

local function getFastestVisiblePlayer(camera)
	local fastestPart = nil
	local highestSpeed = -1
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			local character = player.Character
			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local targetPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
				if humanoid and humanoid.Health > 0 and targetPart then
					if isPlayerVisibleAndOnScreen(camera, character, targetPart) then
						local hrp = character:FindFirstChild("HumanoidRootPart")
						local speed = 0
						if hrp then
							speed = hrp.AssemblyLinearVelocity.Magnitude
						else
							speed = humanoid.WalkSpeed
						end
						if speed > highestSpeed then
							highestSpeed = speed
							fastestPart = targetPart
						end
					end
				end
			end
		end
	end
	return fastestPart
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then return end

	if colorCorrection.Parent ~= camera then
		colorCorrection.Parent = camera
	end
	if blurEffect.Parent ~= camera then
		blurEffect.Parent = camera
	end

	if isTripActive then
		if os.clock() >= tripEndTime then
			stopTrip()
		else
			local t = os.clock()
			local shakeX = math.sin(t * 14) * 0.5
			local shakeY = math.sin(t * 9) * 0.15
			camera.CFrame = camera.CFrame * CFrame.new(shakeX, shakeY, 0)
			colorCorrection.Contrast = 0.75 + math.sin(t * 6) * 0.15
			colorCorrection.Saturation = 0.8 + math.sin(t * 4) * 0.2
			blurEffect.Size = 6 + math.sin(t * 5) * 3
		end
	end

	if isStretchEnabled then
		camera.FieldOfView = STRETCH_FOV
	else
		camera.FieldOfView = BASE_FOV
	end

	local origin = camera.CFrame.Position
	local viewportSize = camera.ViewportSize
	local screenBottom = Vector2.new(viewportSize.X / 2, viewportSize.Y)

	for i = #activeTargets, 1, -1 do
		local target = activeTargets[i]
		if target.character and target.character.Parent and target.hrp and target.hrp.Parent then
			if isEspEnabled then
				local ignoreList = {target.character}
				if localPlayer.Character then
					table.insert(ignoreList, localPlayer.Character)
				end
				rayParams.FilterDescendantsInstances = ignoreList
				local direction = target.hrp.Position - origin
				local result = workspace:Raycast(origin, direction, rayParams)
				local currentColor = (result == nil) and COLOR_VISIBLE or COLOR_HIDDEN
				local meters = math.floor(direction.Magnitude * STUDS_TO_METERS)
				target.distLabel.Text = meters .. "м"
				target.stroke.Color = currentColor
				target.nameLabel.TextColor3 = currentColor
				target.distLabel.TextColor3 = currentColor
				local feetWorldPos = target.hrp.Position - Vector3.new(0, 2.5, 0)
				local screenPos = camera:WorldToViewportPoint(feetWorldPos)
				if screenPos.Z > 0 then
					local targetPoint = Vector2.new(screenPos.X, screenPos.Y)
					local center = (screenBottom + targetPoint) / 2
					local diff = targetPoint - screenBottom
					target.tracerLine.Position = UDim2.fromOffset(center.X, center.Y)
					target.tracerLine.Size = UDim2.fromOffset(diff.Magnitude, 1.5)
					target.tracerLine.Rotation = math.deg(math.atan2(diff.Y, diff.X))
					target.tracerLine.BackgroundColor3 = currentColor
					target.tracerLine.Visible = true
				else
					target.tracerLine.Visible = false
				end
			else
				target.tracerLine.Visible = false
			end
		else
			if target.billboard then target.billboard:Destroy() end
			if target.tracerLine then target.tracerLine:Destroy() end
			table.remove(activeTargets, i)
		end
	end

	if isLockToggled and (isPlayerLockEnabled or isFastestLockEnabled) then
		if hasAnyVisiblePlayer(camera) then
			local playerTarget
			if isFastestLockEnabled then
				playerTarget = getFastestVisiblePlayer(camera)
			else
				playerTarget = getClosestVisiblePlayer(camera)
			end
			if playerTarget then
				local targetCFrame = CFrame.lookAt(camera.CFrame.Position, playerTarget.Position)
				camera.CFrame = camera.CFrame:Lerp(targetCFrame, 0.2)
			end
		end
	end
end)

toggleButton.MouseButton1Click:Connect(function()
	isEspEnabled = not isEspEnabled
	toggleButton.Text = isEspEnabled and "Связь смотрится :3" or "Смотреть связь :3"
	buttonStroke.Color = isEspEnabled and COLOR_VISIBLE or COLOR_HIDDEN
	toggleButton.BackgroundColor3 = isEspEnabled and COLOR_BG_ON or COLOR_BG
	for _, target in ipairs(activeTargets) do
		if target.billboard then
			target.billboard.Enabled = isEspEnabled
		end
		if not isEspEnabled and target.tracerLine then
			target.tracerLine.Visible = false
		end
	end
end)

lockButton.MouseButton1Click:Connect(function()
	isPlayerLockEnabled = not isPlayerLockEnabled
	if isPlayerLockEnabled then
		isFastestLockEnabled = false
		fastestButton.Text = "Няшный лок (быстрый): выкл"
		fastestStroke.Color = COLOR_HIDDEN
		fastestButton.BackgroundColor3 = COLOR_BG
	end
	lockButton.Text = isPlayerLockEnabled and "Няшный лок (ближний): вкл" or "Няшный лок (ближний): выкл"
	lockStroke.Color = isPlayerLockEnabled and COLOR_VISIBLE or COLOR_HIDDEN
	lockButton.BackgroundColor3 = isPlayerLockEnabled and COLOR_BG_ON or COLOR_BG
end)

fastestButton.MouseButton1Click:Connect(function()
	isFastestLockEnabled = not isFastestLockEnabled
	if isFastestLockEnabled then
		isPlayerLockEnabled = false
		lockButton.Text = "Няшный лок (ближний): выкл"
		lockStroke.Color = COLOR_HIDDEN
		lockButton.BackgroundColor3 = COLOR_BG
	end
	fastestButton.Text = isFastestLockEnabled and "Няшный лок (быстрый): вкл" or "Няшный лок (быстрый): выкл"
	fastestStroke.Color = isFastestLockEnabled and COLOR_VISIBLE or COLOR_HIDDEN
	fastestButton.BackgroundColor3 = isFastestLockEnabled and COLOR_BG_ON or COLOR_BG
end)

tripButton.MouseButton1Click:Connect(function()
	if isTripActive then return end
	startTrip()
end)

stretchButton.MouseButton1Click:Connect(function()
	isStretchEnabled = not isStretchEnabled
	stretchButton.Text = isStretchEnabled and "Растяг ~ :3" or "Ня~ растяг :3"
	stretchStroke.Color = isStretchEnabled and COLOR_VISIBLE or COLOR_HIDDEN
	stretchButton.BackgroundColor3 = isStretchEnabled and COLOR_BG_ON or COLOR_BG
	if not isStretchEnabled then
		workspace.CurrentCamera.FieldOfView = BASE_FOV
	end
end)

collapseButton.MouseButton1Click:Connect(function()
	isCollapsed = not isCollapsed
	collapseButton.Text = isCollapsed and "<" or ">"
	local targetPos = isCollapsed and UDim2.new(1, 160, 0, 15) or UDim2.new(1, -15, 0, 15)
	local tween = TweenService:Create(container, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = targetPos})
	tween:Play()
end)
