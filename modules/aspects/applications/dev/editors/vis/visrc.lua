require("vis")

local N, V = vis.modes.NORMAL, vis.modes.VISUAL
local leader = " "

local function map(modes, key, binding)
	if type(modes) ~= "table" then
		modes = { modes }
	end
	for _, m in ipairs(modes) do
		vis:map(m, key, binding)
	end
end

vis.events.subscribe(vis.events.WIN_OPEN, function(win)
	if win.height == 1 then
		return
	end
	vis:command("set numbers")
	vis:command("set relativenumbers")
	vis:command("set expandtab")
	vis:command("set tabwidth 4")
end)

map({ N }, leader .. "Y", '"+y$')
map({ N, V }, leader .. "y", '"+y')
map({ N, V }, leader .. "d", '"_d')
map({ N }, leader .. "D", '"_D')
