local plug = {}
plug.global_settings = require(script:FindChild(script.Name))

plug.init = function(window)
	local Debug = window.settings.debug
	local bplug = { connections = {}, acc = 0 }
	bplug.settings = window.tableCopy_deep(plug.global_settings)

	bplug.connections["tick"] = Hooks.Updated:Connect(function(dt)
		Debug.try("Adapt:tick", function()
			bplug.acc += dt
			if bplug.acc < bplug.settings.cycle_time then return end
			bplug.acc = 0

			if window.lastKnownGoodSize ~= nil then return end
			if window.IS_RESIZING_FLAG ~= nil then return end
	
			local inst = window.instance
			local parent = inst and inst.Parent
			if not parent then return end
	
			local header = window:getPlugin("Header")
			local labelFrame = header.instance:WaitChild("LabelFrame")
			local dragInput = labelFrame:WaitChild("Input")
	
			local inset: Vector2 = bplug.settings.borderInset_px*2
	
			local pPos, pSize = parent.AbsolutePosition, parent.AbsoluteSize
			local aPos, aSize = dragInput.AbsolutePosition, dragInput.AbsoluteSize
			local iSize = inst.AbsoluteSize

			local workingAxis = math.min(aSize.X, aSize.Y)
			inset = inset + Vector2.One*(workingAxis)
	
			local p_tl = pPos
			local p_br = pPos + pSize
	
			local i_tl = aPos
			local i_br = aPos + aSize
	
			local tl = p_tl + inset - i_br
			local br = p_br - inset - i_tl

			--print(tl, br)

			local pfix = Vector2.New(0, 0) -- position fix

			--oversize-----------------------------
			local over_size = Vector2.New(
				math.max(0, iSize.X - pSize.X),
				math.max(0, iSize.Y - pSize.Y)
			)

			local isOversized = over_size.Magnitude > 0.5
	
			if isOversized then
				window:spring(window.settings.springTypes.secondary, {
					SizeOffset = inst.SizeOffset - over_size
				})
				window:spring(window.settings.springTypes.primary, {
					PositionRelative = Vector2.New(0.5,0.5),
					PositionOffset = Vector2.Zero
				})
				return --rember!!!!!!!
			end
			
			--position-----------------------------
			if tl.X > 0 then
				pfix += Vector2.New(tl.X, 0)
			end
			if br.X < 0 then
				pfix += Vector2.New(br.X, 0)
			end
			if tl.Y > 0 then
				pfix += Vector2.New(0, tl.Y)
			end
			if br.Y < 0 then
				pfix += Vector2.New(0, br.Y)
			end
	
			if pfix.Magnitude > 0.5 then
				window:spring(window.settings.springTypes.secondary, {
					PositionOffset = inst.PositionOffset + pfix
				})
			end
		end)
	end)

	plug[window.id] = bplug
end

plug.quit = function(window)
	local bplug = plug[window.id]
	if not bplug then return end
	for _, c in pairs(bplug.connections) do c:Disconnect() end
	plug[window.id] = nil
end

return plug