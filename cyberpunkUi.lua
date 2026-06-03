-- CyberpunkUI Library with Tabs, Images, Toggle & Lock System
local CyberpunkUI = {}

-- Services
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

-- Theme colors
local Theme = {
	NeonBlue = Color3.new(0, 0.8, 1),
	DarkBlue = Color3.new(0, 0.4, 0.8),
	GlowBlue = Color3.new(0, 0.5, 1),
	Background = Color3.new(0.05, 0.05, 0.1),
	DarkBg = Color3.new(0.08, 0.08, 0.15),
	Text = Color3.new(0.9, 0.9, 1),
	Accent = Color3.new(0, 1, 1),
	Locked = Color3.new(1, 0.3, 0.3),
	Unlocked = Color3.new(0, 1, 0.5),
	TabActive = Color3.new(0, 0.9, 1),
	TabInactive = Color3.new(0.2, 0.2, 0.3)
}

-- Create a glowing line
local function createLine(parent, startX, startY, endX, endY, color)
	color = color or Theme.NeonBlue
	local line = Instance.new("Frame")
	line.BackgroundColor3 = color
	line.BorderSizePixel = 0
	line.ZIndex = 2
	
	local length = math.sqrt((endX - startX)^2 + (endY - startY)^2)
	local angle = math.atan2(endY - startY, endX - startX)
	
	line.Size = UDim2.new(0, length, 0, 2)
	line.Position = UDim2.new(0, startX, 0, startY)
	line.Rotation = math.deg(angle)
	line.Parent = parent
	
	return line
end

-- Create a pulsing dot
local function createDot(parent, x, y, color)
	color = color or Theme.Accent
	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 4, 0, 4)
	dot.Position = UDim2.new(0, x - 2, 0, y - 2)
	dot.BackgroundColor3 = color
	dot.BorderSizePixel = 0
	dot.BackgroundTransparency = 0.3
	dot.Parent = parent
	
	local tween = TweenService:Create(dot, 
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{BackgroundTransparency = 0.8}
	)
	tween:Play()
	
	return dot
end

-- Create a new window
function CyberpunkUI:CreateWindow(title, options)
	options = options or {}
	
	-- Main GUI
	local gui = Instance.new("ScreenGui")
	gui.Name = "CyberpunkUI"
	gui.Parent = options.parent or game:GetService("Players").LocalPlayer.PlayerGui
	gui.ResetOnSpawn = false
	
	-- UI State
	local isVisible = true
	local isLocked = false
	local currentTab = nil
	
	-- Background
	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Theme.Background
	bg.BackgroundTransparency = 0.95
	bg.BorderSizePixel = 0
	bg.Parent = gui
	bg.Visible = isVisible
	
	-- Main container
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 500, 0, 650)
	container.Position = UDim2.new(0.5, -250, 0.5, -325)
	container.BackgroundColor3 = Theme.DarkBg
	container.BorderSizePixel = 0
	container.Parent = bg
	container.Active = true
	container.Draggable = false
	container.ClipsDescendants = true
	
	-- Border glow
	local border = Instance.new("Frame")
	border.Size = UDim2.new(1, 4, 1, 4)
	border.Position = UDim2.new(0, -2, 0, -2)
	border.BackgroundColor3 = Theme.NeonBlue
	border.BackgroundTransparency = 0.7
	border.BorderSizePixel = 0
	border.Parent = container
	
	-- Title bar
	local titleBar = Instance.new("Frame")
	titleBar.Size = UDim2.new(1, 0, 0, 45)
	titleBar.BackgroundColor3 = Theme.Background
	titleBar.BorderSizePixel = 0
	titleBar.Parent = container
	titleBar.Active = true
	
	-- Title text
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(0.5, -20, 1, 0)
	titleLabel.Position = UDim2.new(0, 10, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = Theme.NeonBlue
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 18
	titleLabel.Parent = titleBar
	
	-- Toggle UI Button
	local toggleUIButton = Instance.new("TextButton")
	toggleUIButton.Size = UDim2.new(0, 30, 0, 30)
	toggleUIButton.Position = UDim2.new(1, -80, 0, 7)
	toggleUIButton.BackgroundColor3 = Theme.Background
	toggleUIButton.BorderSizePixel = 0
	toggleUIButton.Text = "−"
	toggleUIButton.TextColor3 = Theme.NeonBlue
	toggleUIButton.TextSize = 20
	toggleUIButton.Font = Enum.Font.GothamBold
	toggleUIButton.Parent = titleBar
	
	-- Lock UI Button
	local lockUIButton = Instance.new("TextButton")
	lockUIButton.Size = UDim2.new(0, 30, 0, 30)
	lockUIButton.Position = UDim2.new(1, -45, 0, 7)
	lockUIButton.BackgroundColor3 = Theme.Background
	lockUIButton.BorderSizePixel = 0
	lockUIButton.Text = "🔓"
	lockUIButton.TextColor3 = Theme.Unlocked
	lockUIButton.TextSize = 16
	lockUIButton.Font = Enum.Font.GothamBold
	lockUIButton.Parent = titleBar
	
	-- Close button
	local closeButton = Instance.new("TextButton")
	closeButton.Size = UDim2.new(0, 30, 0, 30)
	closeButton.Position = UDim2.new(1, -10, 0, 7)
	closeButton.BackgroundColor3 = Theme.Background
	closeButton.BorderSizePixel = 0
	closeButton.Text = "✕"
	closeButton.TextColor3 = Theme.NeonBlue
	closeButton.TextSize = 16
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Parent = titleBar
	
	-- Circuit lines under title
	createLine(container, 10, 40, 490, 40)
	createLine(container, 10, 43, 490, 43)
	
	-- Tab container
	local tabContainer = Instance.new("Frame")
	tabContainer.Size = UDim2.new(1, 0, 0, 40)
	tabContainer.Position = UDim2.new(0, 0, 0, 45)
	tabContainer.BackgroundTransparency = 1
	tabContainer.Parent = container
	
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 5)
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tabLayout.Parent = tabContainer
	
	-- Content container
	local contentContainer = Instance.new("Frame")
	contentContainer.Size = UDim2.new(1, -20, 1, -95)
	contentContainer.Position = UDim2.new(0, 10, 0, 90)
	contentContainer.BackgroundTransparency = 1
	contentContainer.Parent = container
	
	-- Store tabs and content
	local tabs = {}
	local currentContent = nil
	
	-- Scrolling frame for content
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Size = UDim2.new(1, 0, 1, 0)
	scrollFrame.BackgroundTransparency = 1
	scrollFrame.BorderSizePixel = 0
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.ScrollBarThickness = 6
	scrollFrame.ScrollBarImageColor3 = Theme.NeonBlue
	scrollFrame.Parent = contentContainer
	
	local contentLayout = Instance.new("UIListLayout")
	contentLayout.Padding = UDim.new(0, 10)
	contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contentLayout.Parent = scrollFrame
	
	-- Update canvas size
	local function updateCanvas()
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 20)
	end
	contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
	
	-- Tab switching function
	local function switchTab(tabName)
		if currentTab == tabName then return end
		currentTab = tabName
		
		-- Update tab buttons appearance
		for name, tabData in pairs(tabs) do
			if name == tabName then
				tabData.button.BackgroundColor3 = Theme.TabActive
				tabData.button.TextColor3 = Color3.new(1, 1, 1)
				tabData.content.Visible = true
				currentContent = tabData.content
				-- Update scroll frame to use new content's layout
				scrollFrame.CanvasSize = UDim2.new(0, 0, 0, tabData.contentLayout.AbsoluteContentSize.Y + 20)
			else
				tabData.button.BackgroundColor3 = Theme.TabInactive
				tabData.button.TextColor3 = Theme.Text
				tabData.content.Visible = false
			end
		end
	end
	
	-- Toggle UI Function
	local function toggleUI()
		isVisible = not isVisible
		contentContainer.Visible = isVisible
		tabContainer.Visible = isVisible
		bg.BackgroundTransparency = isVisible and 0.95 or 1
		
		if isVisible then
			toggleUIButton.Text = "−"
			container.Size = UDim2.new(0, 500, 0, 650)
			TweenService:Create(container, TweenInfo.new(0.3), {
				Size = UDim2.new(0, 500, 0, 650)
			}):Play()
		else
			toggleUIButton.Text = "+"
			container.Size = UDim2.new(0, 500, 0, 45)
			TweenService:Create(container, TweenInfo.new(0.3), {
				Size = UDim2.new(0, 500, 0, 45)
			}):Play()
		end
	end
	
	-- Lock UI Function
	local function lockUI()
		isLocked = not isLocked
		
		if isLocked then
			lockUIButton.Text = "🔒"
			lockUIButton.TextColor3 = Theme.Locked
			titleBar.Active = false
			TweenService:Create(border, TweenInfo.new(0.3), {
				BackgroundColor3 = Theme.Locked,
				BackgroundTransparency = 0.5
			}):Play()
		else
			lockUIButton.Text = "🔓"
			lockUIButton.TextColor3 = Theme.Unlocked
			titleBar.Active = true
			TweenService:Create(border, TweenInfo.new(0.3), {
				BackgroundColor3 = Theme.NeonBlue,
				BackgroundTransparency = 0.7
			}):Play()
		end
	end
	
	-- Dragging functionality
	local dragging = false
	local dragStartPosition
	local startMousePos
	
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not isLocked and isVisible then
			dragging = true
			dragStartPosition = container.Position
			startMousePos = Vector2.new(input.Position.X, input.Position.Y)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	
	titleBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMousePos
			local newX = dragStartPosition.X.Scale + (delta.X / 1920)
			local newY = dragStartPosition.Y.Scale + (delta.Y / 1080)
			container.Position = UDim2.new(newX, dragStartPosition.X.Offset, newY, dragStartPosition.Y.Offset)
		end
	end)
	
	-- Button hover effects
	local function addButtonHoverEffect(button)
		button.MouseEnter:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.2), {
				BackgroundColor3 = Theme.DarkBlue
			}):Play()
		end)
		button.MouseLeave:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.2), {
				BackgroundColor3 = Theme.Background
			}):Play()
		end)
	end
	
	addButtonHoverEffect(toggleUIButton)
	addButtonHoverEffect(lockUIButton)
	addButtonHoverEffect(closeButton)
	
	-- Connect buttons
	toggleUIButton.MouseButton1Click:Connect(toggleUI)
	lockUIButton.MouseButton1Click:Connect(lockUI)
	closeButton.MouseButton1Click:Connect(function()
		bg.Visible = false
		container.Visible = false
	end)
	
	-- Return API
	local window = {
		_container = container,
		_scrollFrame = scrollFrame,
		_contentLayout = contentLayout,
		_gui = gui,
		_updateCanvas = updateCanvas,
		_toggleUI = toggleUI,
		_lockUI = lockUI,
		_tabs = tabs,
		_switchTab = switchTab,
		_currentContent = currentContent,
		_isVisible = isVisible,
		_isLocked = isLocked
	}
	
	-- Add Tab Method
	function window:AddTab(name, icon)
		-- Create tab button
		local tabButton = Instance.new("TextButton")
		tabButton.Size = UDim2.new(0, 100, 1, -5)
		tabButton.Position = UDim2.new(0, 0, 0, 2)
		tabButton.BackgroundColor3 = #tabs == 0 and Theme.TabActive or Theme.TabInactive
		tabButton.BorderSizePixel = 0
		tabButton.Text = (icon and icon .. " " or "") .. name
		tabButton.TextColor3 = #tabs == 0 and Color3.new(1, 1, 1) or Theme.Text
		tabButton.Font = Enum.Font.GothamSemibold
		tabButton.TextSize = 13
		tabButton.Parent = tabContainer
		
		-- Circuit decoration for tab
		createLine(tabButton, 5, 30, 95, 30, Theme.NeonBlue)
		createDot(tabButton, 5, 30)
		
		-- Create content frame for this tab
		local tabContent = Instance.new("Frame")
		tabContent.Size = UDim2.new(1, 0, 1, 0)
		tabContent.BackgroundTransparency = 1
		tabContent.Visible = #tabs == 0
		tabContent.Parent = scrollFrame
		
		local tabContentLayout = Instance.new("UIListLayout")
		tabContentLayout.Padding = UDim.new(0, 10)
		tabContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabContentLayout.Parent = tabContent
		
		-- Store tab data
		tabs[name] = {
			button = tabButton,
			content = tabContent,
			contentLayout = tabContentLayout
		}
		
		-- Tab click handler
		tabButton.MouseButton1Click:Connect(function()
			if not isLocked then
				switchTab(name)
			end
		end)
		
		-- Return methods for this tab
		local tabApi = {
			_name = name,
			_content = tabContent,
			_layout = tabContentLayout,
			_updateCanvas = function()
				updateCanvas()
			end
		}
		
		-- Add Section to Tab
		function tabApi:AddSection(text)
			local section = Instance.new("Frame")
			section.Size = UDim2.new(1, 0, 0, 40)
			section.BackgroundTransparency = 1
			section.Parent = tabContent
			
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1, -20, 1, 0)
			label.Position = UDim2.new(0, 10, 0, 0)
			label.BackgroundTransparency = 1
			label.Text = text
			label.TextColor3 = Theme.Accent
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.Font = Enum.Font.GothamBold
			label.TextSize = 16
			label.Parent = section
			
			local line = Instance.new("Frame")
			line.Size = UDim2.new(1, -20, 0, 2)
			line.Position = UDim2.new(0, 10, 0, 35)
			line.BackgroundColor3 = Theme.NeonBlue
			line.BackgroundTransparency = 0.5
			line.BorderSizePixel = 0
			line.Parent = section
			
			updateCanvas()
			return {_frame = section}
		end
		
		-- Add Button to Tab
		function tabApi:AddButton(text, callback)
			local button = Instance.new("TextButton")
			button.Size = UDim2.new(1, 0, 0, 45)
			button.BackgroundColor3 = Theme.Background
			button.BorderSizePixel = 0
			button.Text = text
			button.TextColor3 = Theme.Text
			button.Font = Enum.Font.GothamSemibold
			button.TextSize = 14
			button.Parent = tabContent
			
			button.MouseEnter:Connect(function()
				if not isLocked then
					TweenService:Create(button, TweenInfo.new(0.2), {
						BackgroundColor3 = Theme.DarkBlue
					}):Play()
				end
			end)
			
			button.MouseLeave:Connect(function()
				TweenService:Create(button, TweenInfo.new(0.2), {
					BackgroundColor3 = Theme.Background
				}):Play()
			end)
			
			button.MouseButton1Click:Connect(function()
				if not isLocked then
					local clickTween = TweenService:Create(button, TweenInfo.new(0.1), {
						BackgroundColor3 = Theme.Accent
					})
					clickTween:Play()
					clickTween.Completed:Connect(function()
						TweenService:Create(button, TweenInfo.new(0.1), {
							BackgroundColor3 = Theme.Background
						}):Play()
					end)
					if callback then callback() end
				end
			end)
			
			createLine(button, 5, 22, 15, 22)
			createDot(button, 15, 22)
			updateCanvas()
			return button
		end
		
		-- Add Slider to Tab
		function tabApi:AddSlider(name, min, max, default, callback)
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, 0, 0, 70)
			frame.BackgroundTransparency = 1
			frame.Parent = tabContent
			
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(0.6, 0, 0, 20)
			label.Position = UDim2.new(0, 10, 0, 0)
			label.BackgroundTransparency = 1
			label.Text = name
			label.TextColor3 = Theme.Text
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.Font = Enum.Font.Gotham
			label.TextSize = 12
			label.Parent = frame
			
			local valueLabel = Instance.new("TextLabel")
			valueLabel.Size = UDim2.new(0.3, 0, 0, 20)
			valueLabel.Position = UDim2.new(0.7, 0, 0, 0)
			valueLabel.BackgroundTransparency = 1
			valueLabel.Text = tostring(default)
			valueLabel.TextColor3 = Theme.NeonBlue
			valueLabel.TextXAlignment = Enum.TextXAlignment.Right
			valueLabel.Font = Enum.Font.GothamBold
			valueLabel.TextSize = 12
			valueLabel.Parent = frame
			
			local sliderBg = Instance.new("Frame")
			sliderBg.Size = UDim2.new(1, -20, 0, 4)
			sliderBg.Position = UDim2.new(0, 10, 0, 30)
			sliderBg.BackgroundColor3 = Theme.Background
			sliderBg.BorderSizePixel = 0
			sliderBg.Parent = frame
			
			local sliderFill = Instance.new("Frame")
			sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
			sliderFill.BackgroundColor3 = Theme.NeonBlue
			sliderFill.BorderSizePixel = 0
			sliderFill.Parent = sliderBg
			
			local sliderKnob = Instance.new("Frame")
			sliderKnob.Size = UDim2.new(0, 12, 0, 12)
			sliderKnob.Position = UDim2.new((default - min) / (max - min), -6, 0, -4)
			sliderKnob.BackgroundColor3 = Theme.Accent
			sliderKnob.BorderSizePixel = 0
			sliderKnob.Parent = sliderBg
			
			local dragging = false
			
			local function updateSlider(input)
				if not isLocked then
					local relativeX = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
					local value = min + (max - min) * relativeX
					value = math.floor(value * 100) / 100
					
					sliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
					sliderKnob.Position = UDim2.new(relativeX, -6, 0, -4)
					valueLabel.Text = tostring(value)
					
					if callback then callback(value) end
				end
			end
			
			sliderKnob.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and not isLocked then
					dragging = true
					updateSlider(input)
				end
			end)
			
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					dragging = false
				end
			end)
			
			UserInputService.InputChanged:Connect(function(input)
				if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
					updateSlider(input)
				end
			end)
			
			createLine(frame, 5, 55, 15, 55)
			createDot(frame, 15, 55)
			updateCanvas()
			return {_frame = frame, _update = updateSlider}
		end
		
		-- Add Dropdown to Tab
		function tabApi:AddDropdown(name, options, default, callback)
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, 0, 0, 45)
			frame.BackgroundTransparency = 1
			frame.Parent = tabContent
			
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(0.4, 0, 1, 0)
			label.Position = UDim2.new(0, 10, 0, 0)
			label.BackgroundTransparency = 1
			label.Text = name
			label.TextColor3 = Theme.Text
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.Font = Enum.Font.Gotham
			label.TextSize = 12
			label.Parent = frame
			
			local dropdownBtn = Instance.new("TextButton")
			dropdownBtn.Size = UDim2.new(0.5, -30, 0.8, 0)
			dropdownBtn.Position = UDim2.new(0.5, 10, 0.1, 0)
			dropdownBtn.BackgroundColor3 = Theme.Background
			dropdownBtn.BorderSizePixel = 0
			dropdownBtn.Text = default or options[1]
			dropdownBtn.TextColor3 = Theme.NeonBlue
			dropdownBtn.Font = Enum.Font.Gotham
			dropdownBtn.TextSize = 12
			dropdownBtn.Parent = frame
			
			local dropdownArrow = Instance.new("TextLabel")
			dropdownArrow.Size = UDim2.new(0, 20, 1, 0)
			dropdownArrow.Position = UDim2.new(1, -25, 0, 0)
			dropdownArrow.BackgroundTransparency = 1
			dropdownArrow.Text = "▼"
			dropdownArrow.TextColor3 = Theme.NeonBlue
			dropdownArrow.TextSize = 10
			dropdownArrow.Parent = dropdownBtn
			
			local dropdownList = Instance.new("Frame")
			dropdownList.Size = UDim2.new(1, 0, 0, 0)
			dropdownList.Position = UDim2.new(0, 0, 1, 2)
			dropdownList.BackgroundColor3 = Theme.DarkBg
			dropdownList.BorderSizePixel = 0
			dropdownList.Visible = false
			dropdownList.Parent = dropdownBtn
			
			local listLayout = Instance.new("UIListLayout")
			listLayout.SortOrder = Enum.SortOrder.LayoutOrder
			listLayout.Parent = dropdownList
			
			local isOpen = false
			
			for _, option in ipairs(options) do
				local optBtn = Instance.new("TextButton")
				optBtn.Size = UDim2.new(1, 0, 0, 30)
				optBtn.BackgroundColor3 = Theme.Background
				optBtn.BorderSizePixel = 0
				optBtn.Text = option
				optBtn.TextColor3 = Theme.Text
				optBtn.Font = Enum.Font.Gotham
				optBtn.TextSize = 12
				optBtn.Parent = dropdownList
				
				optBtn.MouseButton1Click:Connect(function()
					if not isLocked then
						dropdownBtn.Text = option
						dropdownList.Visible = false
						isOpen = false
						dropdownList.Size = UDim2.new(1, 0, 0, 0)
						if callback then callback(option) end
					end
				end)
			end
			
			dropdownBtn.MouseButton1Click:Connect(function()
				if not isLocked then
					isOpen = not isOpen
					dropdownList.Visible = isOpen
					if isOpen then
						local height = #options * 30
						dropdownList.Size = UDim2.new(1, 0, 0, height)
					else
						dropdownList.Size = UDim2.new(1, 0, 0, 0)
					end
				end
			end)
			
			createLine(frame, 5, 22, 15, 22)
			createDot(frame, 15, 22)
			updateCanvas()
			return dropdownBtn
		end
		
		-- Add Image to Tab
		function tabApi:AddImage(imageId, size, description)
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -20, 0, (size or 150) + 30)
			frame.Position = UDim2.new(0, 10, 0, 0)
			frame.BackgroundColor3 = Theme.Background
			frame.BorderSizePixel = 0
			frame.Parent = tabContent
			
			-- Image container with circuit border
			local imageContainer = Instance.new("Frame")
			imageContainer.Size = UDim2.new(1, -20, 0, size or 150)
			imageContainer.Position = UDim2.new(0, 10, 0, 5)
			imageContainer.BackgroundColor3 = Theme.DarkBg
			imageContainer.BorderSizePixel = 0
			imageContainer.Parent = frame
			
			-- Border glow
			local imageBorder = Instance.new("Frame")
			imageBorder.Size = UDim2.new(1, 4, 1, 4)
			imageBorder.Position = UDim2.new(0, -2, 0, -2)
			imageBorder.BackgroundColor3 = Theme.NeonBlue
			imageBorder.BackgroundTransparency = 0.5
			imageBorder.BorderSizePixel = 0
			imageBorder.Parent = imageContainer
			
			-- The actual image
			local image = Instance.new("ImageLabel")
			image.Size = UDim2.new(1, -4, 1, -4)
			image.Position = UDim2.new(0, 2, 0, 2)
			image.BackgroundTransparency = 1
			image.Image = imageId
			image.ScaleType = Enum.ScaleType.Fit
			image.Parent = imageContainer
			
			-- Circuit decorations around image
			createLine(imageContainer, 5, 5, 15, 5)
			createLine(imageContainer, 5, size - 5, 15, size - 5)
			createLine(imageContainer, size - 20, 5, size - 10, 5)
			createLine(imageContainer, size - 20, size - 5, size - 10, size - 5)
			createDot(imageContainer, 15, 5)
			createDot(imageContainer, 15, size - 5)
			createDot(imageContainer, size - 10, 5)
			createDot(imageContainer, size - 10, size - 5)
			
			-- Description if provided
			if description then
				local descLabel = Instance.new("TextLabel")
				descLabel.Size = UDim2.new(1, 0, 0, 25)
				descLabel.Position = UDim2.new(0, 0, 0, size + 5)
				descLabel.BackgroundTransparency = 1
				descLabel.Text = description
				descLabel.TextColor3 = Theme.Text
				descLabel.TextSize = 11
				descLabel.Font = Enum.Font.Gotham
				descLabel.TextXAlignment = Enum.TextXAlignment.Center
				descLabel.Parent = frame
			end
			
			updateCanvas()
			return image
		end
		
		-- Add Image Button to Tab
		function tabApi:AddImageButton(imageId, size, callback)
			local button = Instance.new("TextButton")
			button.Size = UDim2.new(1, -20, 0, (size or 100) + 10)
			button.Position = UDim2.new(0, 10, 0, 0)
			button.BackgroundColor3 = Theme.Background
			button.BorderSizePixel = 0
			button.AutoButtonColor = false
			button.Parent = tabContent
			
			local imageContainer = Instance.new("Frame")
			imageContainer.Size = UDim2.new(1, -20, 0, size or 100)
			imageContainer.Position = UDim2.new(0, 10, 0, 5)
			imageContainer.BackgroundColor3 = Theme.DarkBg
			imageContainer.BorderSizePixel = 0
			imageContainer.Parent = button
			
			local imageBorder = Instance.new("Frame")
			imageBorder.Size = UDim2.new(1, 4, 1, 4)
			imageBorder.Position = UDim2.new(0, -2, 0, -2)
			imageBorder.BackgroundColor3 = Theme.NeonBlue
			imageBorder.BackgroundTransparency = 0.5
			imageBorder.BorderSizePixel = 0
			imageBorder.Parent = imageContainer
			
			local image = Instance.new("ImageLabel")
			image.Size = UDim2.new(1, -4, 1, -4)
			image.Position = UDim2.new(0, 2, 0, 2)
			image.BackgroundTransparency = 1
			image.Image = imageId
			image.ScaleType = Enum.ScaleType.Fit
			image.Parent = imageContainer
			
			-- Hover effect
			button.MouseEnter:Connect(function()
				if not isLocked then
					TweenService:Create(imageBorder, TweenInfo.new(0.2), {
						BackgroundColor3 = Theme.Accent,
						BackgroundTransparency = 0.2
					}):Play()
				end
			end)
			
			button.MouseLeave:Connect(function()
				TweenService:Create(imageBorder, TweenInfo.new(0.2), {
					BackgroundColor3 = Theme.NeonBlue,
					BackgroundTransparency = 0.5
				}):Play()
			end)
			
			button.MouseButton1Click:Connect(function()
				if not isLocked and callback then callback() end
			end)
			
			updateCanvas()
			return button
		end
		
		-- Switch to this tab if it's the first one
		if #tabs == 1 then
			switchTab(name)
		end
		
		return tabApi
	end
	
	function window:GetState()
		return {
			isVisible = isVisible,
			isLocked = isLocked,
			position = container.Position,
			currentTab = currentTab
		}
	end
	
	function window:SetLocked(locked)
		if locked then
			lockUI()
		elseif not locked and isLocked then
			lockUI()
		end
	end
	
	function window:SetVisible(visible)
		if visible and not isVisible then
			toggleUI()
		elseif not visible and isVisible then
			toggleUI()
		end
	end
	
	function window:Destroy()
		gui:Destroy()
	end
	
	return window
end

return CyberpunkUI