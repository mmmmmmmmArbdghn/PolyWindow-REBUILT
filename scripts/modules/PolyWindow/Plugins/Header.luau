local plug = {}
plug.global_settings = require(script:FindChild(script.Name))

plug.init = function(window)
	local Debug = window.settings.debug
	local bplug = { connections = {}, headerButtons = {}, label = "" }
	bplug.settings = window.tableCopy_deep(plug.global_settings)

	local hparent = window.instance:WaitChild("Container")

	bplug.instance = window:build("Header", hparent)
	local header = bplug.instance
	local labelFrame = header:WaitChild("LabelFrame")
	local label = labelFrame:WaitChild("HeaderLabel")
	local dragInput = labelFrame:WaitChild("Input")
	local buttonStrip = header:WaitChild("Buttons")

	local function on(id, signal, fn)
		bplug.connections[id] = signal:Connect(function(...)
			Debug.try("Header:" .. id, fn, ...)
		end)
	end

	window:addEvent("moveStart")
	window:addEvent("moveEnd")

	-- sets the header label text.
	-- @param str string: the text to display
	-- @return table: self
	function bplug:setLabel(str)
		label.Text = str
		bplug.label = str
		return self
	end

	-- adds an interactive button to the header strip.
	-- @param text string: button label
	-- @param call function?: callback on click
	-- @param widthPx number?: button width in pixels
	-- @param focusOnPress boolean?: focus window on click
	-- @param ZIndex number?: render order
	-- @return instance: the created button
	function bplug:addButton(text, call, widthPx, focusOnPress, ZIndex)
		if typeof(text) ~= "string" then
			error("addButton: expected string label, got " .. typeof(text) .. " (called with '.' instead of ':'?)")
		end

		ZIndex = ZIndex or 0

		local button = window:build("HeaderButton", buttonStrip)
		button:WaitChild("TextLabel").Text = text
		button.SizeOffset = Vector2.New(widthPx or (#text * 8 + 24), 0)
		button.ZIndex = ZIndex

		local baseColor = button.Color
		local hoverColor = baseColor:Lerp(Color.New(1, 1, 1, 1), 0.12)
		local pressColor = baseColor:Lerp(Color.New(0, 0, 0, 1), 0.2)
		local inputLayer = button:WaitChild("Button")
		local down = false

		on("down_" .. text, inputLayer.MouseDown, function()
			down = true
			window:playSound("ButtonDown")
			window:spring(button, window.settings.springTypes.snappy, { Color = pressColor })
		end)
		on("up_" .. text, inputLayer.MouseUp, function()
			down = false
			window:playSound("ActionTaken")
			window:spring(button, window.settings.springTypes.snappy, { Color = baseColor })
			if focusOnPress then window:focus() end
			if call then call(button) end
		end)
		on("enter_" .. text, inputLayer.MouseEnter, function()
			window:playSound("Tick")
			window:spring(button, window.settings.springTypes.snappy, { Color = hoverColor })
		end)
		on("exit_" .. text, inputLayer.MouseExit, function()
			if not down then
				window:spring(button, window.settings.springTypes.snappy, { Color = baseColor })
			end
		end)

		window:arrangeLayout_reparent(window.getReparentOrderByProperty(bplug.headerButtons, "ZIndex", false))

		bplug.headerButtons[text] = button
		return button
	end

	-- destroys and removes a header button.
	-- @param button instance: the button to remove
	function bplug:removeButton(button)
		if button then button:Destroy() end
	end

	-- dragging -------------------------------------------------
	local drag = nil
	on("dragStart", dragInput.MouseDown, function()
		local now = tick()
		if bplug.lastTap and now - bplug.lastTap < 0.25 then
			bplug.lastTap = nil
			window:maximize()
			return
		end
		bplug.lastTap = now

		local isMaximized = window.lastKnownGoodPosition ~= nil and window.lastKnownGoodSize ~= nil
		local mousePos = Input.MousePosition
		local restorePos = nil

		if isMaximized then
			local gs = window.lastKnownGoodSize
			local parent = window.instance.Parent
			local parentSize = parent.AbsoluteSize
			local parentAbsCenter = parent.AbsolutePosition + parentSize * 0.5
			
			local maxCenter = parentAbsCenter + window.instance.PositionOffset
			local maxSize = window.instance.AbsoluteSize
			local maxTopLeft = maxCenter - maxSize * 0.5

			local rx = (mousePos.X - maxTopLeft.X) / maxSize.X
			local oy = mousePos.Y - maxTopLeft.Y

			local newTopLeftX = mousePos.X - rx * gs.X
			local newTopLeftY = mousePos.Y - oy
			local newCenter = Vector2.New(
				newTopLeftX + gs.X * 0.5,
				newTopLeftY + gs.Y * 0.5
			)

			-- convert back to PositionOffset so maximize()/spring() read the right value
			restorePos = newCenter - parentAbsCenter
		end

		drag = {
			start = mousePos,
			pos = restorePos or window.instance.PositionOffset,
			restorePos = restorePos,
		}
		window:focus()
		window:fireEvent("moveStart")
	end)
	on("dragMove", Input.MouseMoved, function(m)
		if not drag then return end

		-- if we were maximized at dragStart, redirect the restore to our cursor-aware position
		-- before asking maximize() to un-maximize. maximize() will read
		-- lastKnownGoodPosition, animate size to lastKnownGoodSize, and clear both
		if window.lastKnownGoodPosition and drag.restorePos then
			window.lastKnownGoodPosition = drag.restorePos
			window:maximize()
		end

		local delta = Input.MousePosition - drag.start
		delta = Vector2.New(
			window.snapXToGrid(window.settings.grid.X, delta.X),
			window.snapXToGrid(window.settings.grid.Y, delta.Y)
		)
		window:spring(window.settings.springTypes.primary, { PositionOffset = drag.pos + delta })
	end)
	on("dragEnd", Input.KeyUp, function(key)
		if key ~= Enums.KeyCode.MouseLeft then return end

		drag = nil
		window:fireEvent("moveEnd")
	end)

	bplug:addButton("X", function() window:destroy() end, 40, true, 10000)

	plug[window.id] = bplug
end

plug.quit = function(window)
	local bplug = plug[window.id]
	if not bplug then return end
	for _, c in pairs(bplug.connections) do c:Disconnect() end
	if bplug.instance then bplug.instance:Destroy() end
	plug[window.id] = nil
end

return plug