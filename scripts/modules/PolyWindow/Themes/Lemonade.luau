-- lemonade
-- https://polytoria.com/store/276488

local function font(preset, weight)
	local f = BuiltInFontAsset.New()
	f.FontPreset = preset
	f.FontWeight = weight or Enums.FontWeight.Regular
	return f
end

local function audio(preset, volume, pitch)
	local a = BuiltInAudioAsset.New()
	a.AudioPreset = preset
	return { Class = "Sound", Properties = { Audio = a, Volume = volume, Pitch = pitch, PlayInWorld = false } }
end

local C = {
	Body = Color.FromRGB(140, 120, 100, 0.5),
	BodyBottom = Color.FromRGB(140, 80, 50, 0.75),
	Border = Color.New(1, .0, 1, 0.75),
	Header = Color.FromRGB(250, 220, 0, 0.5),
	Button = Color.FromRGB(225, 225, 255, 0.5),
	Text = Color.FromHex("#E8EDF2"),
	Title = Color.FromHex("#F5F8FA"),
	Grip = Color.FromRGB(225, 225, 225, 0.75),
	Shadow = Color.New(40, 30, 0, 0.115),
	Clear = Color.New(0, 0, 0, 0),
	SemiSolid = Color.New(0,0,0,0.75),
	Solid = Color.New(1, 1, 1, 1)
}

local J = Enums.BuiltInAudioPreset.Jump

local headerHeight = 32

local cornerRadius = 12

local shineSizeOffset = Vector2.New(-4,-4)
local shineCornerRadius = 12

return {
	Base_Window = {
		Class = "UIView",
		Properties = {
			SizeRelative = Vector2.New(0, 0),
			SizeOffset = Vector2.New(300, 200),
			PositionRelative = Vector2.New(0.5, 0.5),
			PivotPoint = Vector2.New(0.5, 0.5),
			MaskMode = Enums.UIMaskMode.ClipAndDraw,
			Color = C.Solid,
			BorderWidth = 1.5,
			BorderColor = C.Border,
			CornerRadius = cornerRadius,
			ZIndex = 1,
			--Scale = Vector2.New(3, 3),
		},
		Children = {
			UIShadow = {
				Class = "UIShadow",
				Properties = {
					Layers = (function()
						local layer = ShadowLayer.New()
						layer.Color = C.Shadow
						layer.Offset = Vector2.New(0, 16)
						layer.Radius = 32
						return {layer}
					end)(),
				},
			},
			Container = {
				Class = "UIImage",
				Callback = function(self) --callback runs after properties has been set
					self.Image.Height = 64
					self.Image.Width = 64
					self.Image.Fill = Enums.GradientImageFill.Linear
					self.Image.FillFrom = Vector2.New(0,0)
					self.Image.FillTo = Vector2.New(0,1)

					local series = ColorSeries.New() --goes nil when chained for some reason??
					series:AddPoint(-0.1, C.Body) --required to fix 1 pixel thick artifact
					series:AddPoint(0, C.Body)
					series:SetColor(3, C.BodyBottom) --WHY??????? MANUAL END POINT????

					self.Image.Series = series
				end,
				Properties = {
					SizeRelative = Vector2.New(1, 1),
					SizeOffset = Vector2.New(0, 0),
					PositionRelative = Vector2.New(0, 0),
					PivotPoint = Vector2.New(0, 0),
					Color = C.Solid,
					--CornerRadius = cornerRadius,
					Image = GradientImageAsset.New()
					--ZIndex = -1,
				},
				Children = {
					WindowContent = {
						Class = "UIView",
						Properties = {
							SizeRelative = Vector2.New(1, 1),
							SizeOffset = Vector2.New(0, -headerHeight),
							PositionOffset = Vector2.New(0, headerHeight*0.5),
							ClipDescendants = true,
							MaskMode = Enums.UIMaskMode.ClipOnly,
							Color = C.Clear,
						},
					},
					ShineContainer = { --for image corner radius
						Class = "UIView",
						Properties = {
							SizeRelative = Vector2.New(1, 0),
							SizeOffset = shineSizeOffset + Vector2.New(0,30),
							PositionRelative = Vector2.New(0.5, 1),
							PositionOffset = Vector2.New(0,shineSizeOffset.Y*0.5),
							PivotPoint = Vector2.New(0.5, 1),
							IgnoreMouse = true,
							CornerRadius = shineCornerRadius,
							MaskMode = Enums.UIMaskMode.ClipOnly,
							Color = C.Solid,
							ZIndex = 1,
						},
						Children = {
							Shine = {
								Class = "UIImage",
								Callback = function(self) -- callback runs after properties has been set
									self.Image.Height = 64
									self.Image.Width = 64
									self.Image.Fill = Enums.GradientImageFill.Linear
									self.Image.FillFrom = Vector2.New(0,0)
									self.Image.FillTo = Vector2.New(0,1)

									local series = ColorSeries.New() -- goes nil when chained for some reason??
									series:AddPoint(-0.1, Color.New(1, 1, 1, 0)) -- required to fix 1 pixel thick artifact
									series:AddPoint(0, Color.New(1, 1, 1, 0))
									series:AddPoint(0.5, Color.New(1, 1, 1, 0))
									series:AddPoint(0.75, Color.New(1, 1, 1, 0.175))
									series:SetColor(5, Color.New(1, 1, 1, 0.25)) -- WHY??????? MANUAL END POINT????

									self.Image.Series = series
								end,
								Properties = {
									SizeRelative = Vector2.New(1, 1),
									SizeOffset = Vector2.New(0, 0),
									PositionRelative = Vector2.New(1, 0),
									PivotPoint = Vector2.New(1, 0),
									IgnoreMouse = true,
									Image = GradientImageAsset.New(),
								}
							}
						}
					},
				}
			},
		},
	},

	Header = {
		Class = "UIView",
		Properties = {
			SizeRelative = Vector2.New(1, 0),
			SizeOffset = Vector2.New(0, headerHeight),
			PositionRelative = Vector2.New(0, 0),
			PivotPoint = Vector2.New(0, 0),
			Color = C.Header,
		},
		Children = {
			LabelFrame = {
				Class = "UIView",
				Properties = {
					SizeRelative = Vector2.New(1, 1),
					SizeOffset = Vector2.New(0, 0),
					PositionRelative = Vector2.New(0, 0),
					PivotPoint = Vector2.New(0, 0),
					Color = C.Clear,
				},
				Children = {
					HeaderLabel = {
						Class = "UILabel",
						Properties = {
							Color = C.Clear,
							Text = "Window",
							TextColor = C.Title,
							OutlineWidth = 4,
							OutlineColor = C.SemiSolid,
							FontSize = 12,
							FontAsset = font(Enums.FontPreset.SourceSans, Enums.FontWeight.Black),
							HorizontalAlignment = Enums.HorizontalAlignment.Center,
							VerticalAlignment = Enums.VerticalAlignment.Middle,
							SizeRelative = Vector2.New(1, 1),
							SizeOffset = Vector2.New(0, 0),
							TextTrimming = Enums.TextTrimming.CharacterEllipsis,
							IgnoreMouse = true,
						},
					},
					Input = {
						Class = "UIView",
						Properties = { SizeRelative = Vector2.New(1, 1), SizeOffset = Vector2.New(0, 0), Color = C.Clear },
					},
				},
			},
			Buttons = {
				Class = "UIHLayout",
				Properties = {
					SizeRelative = Vector2.New(1, 1),
					SizeOffset = Vector2.New(0, 0),
					PositionRelative = Vector2.New(1, 0),
					PivotPoint = Vector2.New(1, 0),
					ChildAlignment = Enums.UILayoutAlignment.End,
					Spacing = 1,
					IgnoreMouse = true,
					--Color = C.Clear,
				},
			},
            ShineContainer = { --for image corner radius
                Class = "UIView",
				Properties = {
					SizeRelative = Vector2.New(1, 1),
					SizeOffset = shineSizeOffset,
                    PositionRelative = Vector2.New(0.5, 0.5),
                    PivotPoint = Vector2.New(0.5, 0.5),
					IgnoreMouse = true,
                    CornerRadius = shineCornerRadius,
                    MaskMode = Enums.UIMaskMode.ClipOnly,
					Color = C.Solid,
                    ZIndex = 1,
				},
                Children = {
                    Shine = {
                        Class = "UIImage",
						Callback = function(self) --callback runs after properties has been set
							self.Image.Height = 64
							self.Image.Width = 64
							self.Image.Fill = Enums.GradientImageFill.Linear
							self.Image.FillFrom = Vector2.New(0,0)
							self.Image.FillTo = Vector2.New(0,1)

							local series = ColorSeries.New() --goes nil when chained for some reason??
							series:AddPoint(-0.1, Color.New(1, 1, 1, 0.5)) --required to fix 1 pixel thick artifact
							series:AddPoint(0, Color.New(1, 1, 1, 0.5))
							series:AddPoint(0.25, Color.New(1, 1, 1, 0.175))
							series:AddPoint(0.5, Color.New(1, 1, 1, 0))
							series:SetColor(5, Color.New(1, 1, 1, 0)) --WHY??????? MANUAL END POINT????

							self.Image.Series = series
						end,
                        Properties = {
                            SizeRelative = Vector2.New(1, 1),
                            SizeOffset = Vector2.New(0, 0),
                            PositionRelative = Vector2.New(1, 0),
                            PivotPoint = Vector2.New(1, 0),
                            IgnoreMouse = true,
                            Image = GradientImageAsset.New(),
                        }
                    }
                }
            },
		},
	},

	HeaderButton = {
		Class = "UIView",
		Properties = {
			SizeRelative = Vector2.New(0, 1),
			SizeOffset = Vector2.New(72, 0),
			Color = C.Button,
		},
		Children = {
			TextLabel = {
				Class = "UILabel",
				Properties = {
					Color = C.Clear,
					Text = "",
					TextColor = C.Text,
					OutlineWidth = 4,
					OutlineColor = C.SemiSolid,
					FontSize = 12,
					FontAsset = font(Enums.FontPreset.Rubik, Enums.FontWeight.Medium),
					HorizontalAlignment = Enums.HorizontalAlignment.Center,
					VerticalAlignment = Enums.VerticalAlignment.Middle,
					SizeRelative = Vector2.New(1, 1),
					SizeOffset = Vector2.New(0, 0),
					UseRichText = true,
					IgnoreMouse = true,
				},
			},
			Button = {
				Class = "UIView",
				Properties = { SizeRelative = Vector2.New(1, 1), SizeOffset = Vector2.New(0, 0), Color = C.Clear },
			},
		},
	},

	Resize = {
		Class = "UIView",
		Properties = {
			SizeOffset = Vector2.New(24, 24),
			PositionRelative = Vector2.New(1, 1),
			PositionOffset = Vector2.New(-2, -2),
			PivotPoint = Vector2.New(1, 1),
			Color = C.Clear,
			ZIndex = 1,
		},
		Children = {
			Stripe1 = {
				Class = "UIView",
				Properties = {
					SizeOffset = Vector2.New(14, 3),
					PositionRelative = Vector2.New(1, 1),
					PositionOffset = Vector2.New(-10, -10),
					PivotPoint = Vector2.New(0.5, 0.5),
					Rotation = -45,
					CornerRadius = 1,
					Color = C.Grip,
					IgnoreMouse = true,
				},
			},
			Stripe2 = {
				Class = "UIView",
				Properties = {
					SizeOffset = Vector2.New(7, 3),
					PositionRelative = Vector2.New(1, 1),
					PositionOffset = Vector2.New(-8, -8),
					PivotPoint = Vector2.New(0.5, 0.5),
					Rotation = -45,
					CornerRadius = 1,
					Color = C.Grip,
					IgnoreMouse = true,
				},
			},
			Input = {
				Class = "UIView",
				Properties = { PositionRelative = Vector2.New(1,1), PivotPoint = Vector2.New(0.5,0.5), SizeRelative = Vector2.New(1, 1), SizeOffset = Vector2.New(16, 16), Color = C.Clear },
			},
		},
	},

	IntroSound = audio(J, 0.15, 0.6),
	OutroSound = audio(J, 0.15, 0.5),
	Tick = audio(J, 0.08, 1.4),
	ButtonDown = audio(J, 0.15, 0.8),
	ActionTaken = audio(J, 0.15, 1.2),
}