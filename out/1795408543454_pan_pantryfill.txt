return {
	["Name"] = "pantryfill",
	["Description"] = "Pantry test (Update 8 C): fills the Pantry with found butters (run stationfill first, or it feeds empty stations at once). Undo: stationreset.",
	["Group"] = "Admin",
	["Args"] = nil,
	["Args"] = {
		{
			["Type"] = "integer",
			["Name"] = "count",
			["Description"] = "Fill up to this many (1-6, default 6)",
			["Optional"] = true,
			["Default"] = 6
		},
		{
			["Type"] = "player",
			["Name"] = "player",
			["Description"] = "Whose Pantry (you by default)",
			["Optional"] = true
		}
	}
}