-------------------------------------------------------------------------------------------------------------------------------

-- setup
local API, loadArgs = {}, (... and typeof(...) == "table") and ... or {}

local cloneref = cloneref or function(...) return ... end
local getgenv = getgenv or _G

local exists = getgenv().DWAPIL_Loaded or nil
if exists then
	if getgenv().DWAPIL_Warn then
		getgenv().DWAPIL_Warn("Dandy's World API Library is already loaded.")
	end
	return
end

getgenv().DWAPIL_Loaded = true

local tisha = loadstring(game:HttpGet("https://raw.githubusercontent.com/did-i-leave-the-oven-on/Tisha/refs/heads/main/Tisha.lua"))()

-------------------------------------------------------------------------------------------------------------------------------

-- services
local workspace = cloneref(game:GetService("Workspace"))
local players = cloneref(game:GetService("Players"))
local replicatedstorage = cloneref(game:GetService("ReplicatedStorage"))
local coregui = cloneref(game:GetService("CoreGui"))

local runservice = cloneref(game:GetService("RunService"))
local httpservice = cloneref(game:GetService("HttpService"))

local request = request or (syn and syn.request) or (http and http.request)
local placeid = game.PlaceId

-------------------------------------------------------------------------------------------------------------------------------

-- debug
local debugmode = loadArgs.debugMode or false
local coloredconsole = loadArgs.coloredConsole or true

local ColoredConsole = {
	Colors = {
		["o"] = "255, 255, 255",
		["err"] = "255, 120, 120",
		["succ"] = "80, 255, 80",
		["w"] = "245, 242, 66",
		["i"] = "104, 143, 252",
	},
	Registry = {}
}

if coloredconsole then
	runservice.Heartbeat:Connect(function()
		local devconsole = coregui:FindFirstChild("DevConsoleMaster")
		if not devconsole then return end

		local devwindow = devconsole:FindFirstChild("DevConsoleWindow", true)
		if devwindow and not devwindow.Visible then return end

		for _, v in pairs(devconsole:GetDescendants()) do
			if v:IsA("TextLabel") then
				v.RichText = true

				if string.find(v.Text, "<font", 1, true) then
					continue
				end

				for raw, rich in pairs(ColoredConsole.Registry) do
					if #v.Text >= #raw and string.sub(v.Text, -#raw) == raw then
						local prefix = string.sub(v.Text, 1, #v.Text - #raw)

						if prefix == "" or string.match(prefix, "^%d%d:%d%d:%d%d %-%- $") then
							v.Text = prefix .. rich
							break
						end
					end
				end
			end
		end
	end)
end

function ColoredConsole.print(color, text, size)
	if not ColoredConsole.Colors[color] then return end
	text = tostring(text)

	local detect = "[Sprout]:"
	local richtext

	if text:sub(1, #detect) == detect then
		local character = 'rgb(255, 87, 87)'
		local rest = text:sub(#detect + 1)

		richtext = '<font color="' .. character .. '">' .. detect .. '</font><font color="rgb(' .. ColoredConsole.Colors[color] .. ')">' .. rest .. '</font>'
	else
		richtext = '<font color="rgb(' .. ColoredConsole.Colors[color] .. ')">' .. text .. '</font>'
	end

	if size then
		richtext = richtext:gsub(
			"<font",
			'<font size="' .. tostring(size) .. '"',
			1
		)
	end

	ColoredConsole.Registry[text] = richtext
	print(text)
end

function API.Print(message: string)
	ColoredConsole.print("o", "[Sprout]: " .. message)
end

function API.Warn(message: string)
	ColoredConsole.print("w", "[Sprout]: " .. message)
end
getgenv().DWAPIL_Warn = API.Warn

function API.Error(message: string)
	ColoredConsole.print("err", "[Sprout]: " .. message)
end

function API.Success(message: string)
	ColoredConsole.print("succ", "[Sprout]: " .. message)
end

function API.Assert(condition: any, message: string)
	if not condition then
		API.Error(message)
	end

	return condition
end

function API.Debug(statementType: string, message: string)
	if not debugmode then return end

	if statementType == "print" then
		API.Print(message)
	elseif statementType == "warn" then
		API.Warn(message)
	elseif statementType == "err" then
		API.Error(message)
	elseif statementType == "succ" then
		API.Success(message)
	end
end

-------------------------------------------------------------------------------------------------------------------------------

-- player variables
local me = players.LocalPlayer
local playergui = me:WaitForChild("PlayerGui")

-------------------------------------------------------------------------------------------------------------------------------

-- game variables
API.LobbyPlaceID = 16116270224
API.RunPlaceID = 16552821455
API.RoleplayServerID = 18984416148

API.InLobby = placeid == API.LobbyPlaceID
API.InRun = placeid == API.RunPlaceID
API.InRoleplayServer = placeid == API.RoleplayServerID

API.PlayersFolder = API.InRun and workspace:FindFirstChild("InGamePlayers") or workspace:FindFirstChild("Players") or nil
API.Elevator = API.InRun and workspace:FindFirstChild("Elevators"):FindFirstChild("Elevator") or nil
API.FakeElevator = nil
API.GameInfoFolder = API.InRun and workspace:FindFirstChild("Info") or nil
API.RoomFolder = API.InRun and workspace:FindFirstChild("CurrentRoom") or nil
API.LostsFolder = API.InRun and workspace:FindFirstChild("SpectatorGhosts") or nil

API.TwistedsFolder = nil
API.ItemsFolder = nil
API.MachinesFolder = nil
API.FreeAreaFolder = nil
API.StarPillowsFolder = nil

function API.UpdateGameRefs()
	if not API.InRun then return end

	if not API.Get then
		repeat task.wait() until typeof(API.Get) == "function"
	end

	local room = API.Get("room")

	if room then
		API.TwistedsFolder = not API.IsBreakRoom() and (room:WaitForChild("Monsters", 5) or nil) or nil
		API.ItemsFolder = room:WaitForChild("Items", 5) or nil
		API.MachinesFolder = room:WaitForChild("Generators", 5) or nil
		API.FreeAreaFolder = room:WaitForChild("FreeArea", 5) or nil

		if API.FreeAreaFolder then
			API.FakeElevator = API.FreeAreaFolder:WaitForChild("FakeElevator", 5) or nil
		end

		task.spawn(function()
			while API.InRun and API.Get("room") == room do
				API.StarPillowsFolder = room:FindFirstChild("StarPillows")
				if API.StarPillowsFolder then 
					break 
				end
				task.wait(0.5)
			end
		end)
	end
end

-------------------------------------------------------------------------------------------------------------------------------

-- tables
API.ItemNameMaps, API.InvertedItemNameMaps = {
	["Air Horn"] = "AirHorn",
	["Alarm Clock"] = "AlarmClock",
	["Bonbon"] = "BonBon",
	["Bottle o' Pop"] = "PopBottle",
	["Box o' Chocolates"] = "ChocolateBox",
	["Dandicus Cornicus"] = "CandyCorn",
	["Christmas Cookie"] = "ChristmasCookie",
	["Easter Egg"] = "DandyEasterEggs",
	["Eject Button"] = "EjectButton",
	["Extraction Speed Candy"] = "ExtractionSpeedCandy",
	["Extra Heart"] = "ExtraHeart",
	["Fake Capsule"] = "FakeCapsule",
	["Gumballs"] = "Gumball",
	["Glitter Glue"] = "GlitterGlue",
	["Health Kit"] = "HealthKit",
	["Jumper Cable"] = "JumperCable",
	["Ornament"] = "OrnamentCollectibleItem",
	["Protein Bar"] = "ProteinBar",
	["Research Capsule"] = "ResearchCapsule",
	["Skill Check Candy"] = "SkillCheckCandy",
	["Smoke Bomb"] = "SmokeBomb",
	["Speed Candy"] = "SpeedCandy",
	["Stamina Candy"] = "StaminaCandy",
	["Stealth Candy"] = "StealthCandy",
}, {}
for k, v in pairs(API.ItemNameMaps) do
	API.InvertedItemNameMaps[v] = k
end

API.TwistedRarities = {
	["BoxtenMonster"] = "Common",
	["BrushaMonster"] = "Common",
	["CosmoMonster"] = "Common",
	["LooeyMonster"] = "Common",
	["PoppyMonster"] = "Common",
	["ShrimpoMonster"] = "Common",
	["TishaMonster"] = "Common",
	["YattaMonster"] = "Common",
	["RibeccaMonster"] = "Common",
	["RudieMonster"] = "Common",
	["EggsonMonster"] = "Common",

	["BrightneyMonster"] = "Uncommon",
	["ConnieMonster"] = "Uncommon",
	["FinnMonster"] = "Uncommon",
	["RazzleDazzleMonster"] = "Uncommon",
	["RodgerMonster"] = "Uncommon",
	["TeaganMonster"] = "Uncommon",
	["ToodlesMonster"] = "Uncommon",
	["SoulvesterMonster"] = "Uncommon",
	["GingerMonster"] = "Uncommon",
	["FlyteMonster"] = "Uncommon",

	["BlottMonster"] = "Rare",
	["FlutterMonster"] = "Rare",
	["GigiMonster"] = "Rare",
	["GlistenMonster"] = "Rare",
	["GoobMonster"] = "Rare",
	["ScrapsMonster"] = "Rare",
	["SquirmMonster"] = "Rare",
	["EclipseMonster"] = "Rare",
	["CoalMonster"] = "Rare",
	["CocoaMonster"] = "Rare",
	["WaxwellMonster"] = "Rare",

	["AstroMonster"] = "Main",
	["PebbleMonster"] = "Main",
	["ShellyMonster"] = "Main",
	["SproutMonster"] = "Main",
	["VeeMonster"] = "Main",
	["GourdyMonster"] = "Main",
	["BobetteMonster"] = "Main",
	["BassieMonster"] = "Main",

	["DandyMonster"] = "Lethal",
	["DyleMonster"] = "Lethal",
	["TwistedDessa"] = "Lethal",
	["TwistedDioda"] = "Lethal",
}

-------------------------------------------------------------------------------------------------------------------------------

-- helpers
function API.SpaceCamelCased(message: string?)
	API.Assert(message ~= nil and typeof(message) == "string", ".SpaceCamelCased: Invalid \"message\" parameter. Make sure \"message\" exists and is a string.")

	return message:sub(1, 1) .. message:sub(2):gsub("(%u)", " %1")
end --[[
example usage:

print(API.SpaceCamelCased("VeeRemote")) → "Vee Remote"
print(API.SpaceCamelCased("CardboardArmor")) → "Cardboard Armor"
print(API.SpaceCamelCased("None")) → "None"
]]

function API.MapName(name: string?)
    API.Assert(name ~= nil and typeof(name) == "string", ".MapName: Invalid \"name\" parameter. Make sure \"name\" exists and is a string.")

    if name:find("Monster") or name:find("Twisted") then
        local stripped = name:gsub("Monster", ""):gsub("Twisted", "")

        if stripped == "RazzleDazzle" then
            stripped = "Razzle & Dazzle"
        elseif stripped == "Blott" then
            stripped = "Blot"
        end

        return "Twisted " .. stripped
    end

    if name == "RazzleDazzle" then
        return "Razzle & Dazzle"
    elseif name == "Blott" then
        return "Blot"
    end

    local modules = replicatedstorage:FindFirstChild("ItemModules")

    local module = modules and modules:FindFirstChild(name)
    if module and module:IsA("ModuleScript") then
        local got, fetched = pcall(require, module)
        if got and type(fetched) == "table" and fetched.Name then
            return fetched.Name
        end
    end

    return API.ItemNameMaps[name] or API.InvertedItemNameMaps[name] or name
end --[[
example usage:

print(API.MapName("SproutMonster")) → "Twisted Sprout"
print(API.MapName("RazzleDazzleMonster")) → "Twisted Razzle & Dazzle"
print(API.MapName("BlottMonster")) → "Twisted Blot"
]]

function API.GetGameInfo(give: string?)
	API.Assert(API.InRun == true, ".GetGameInfo: You can only use this function in a run.")

	give = give or "table" -- gameStarted, cardVoting, dandyStoreOpen, floor, floorActive, panicMode, panicTimer, machinesCompleted, machinesRequired, machinesLeft, blackout, playersAlive, boughtNothingForThisManyFloors, gameMessage, table

	API.Assert(give ~= nil and typeof(give) == "string", ".GetGameInfo: Invalid \"give\" parameter. Make sure \"give\" is a string.")

	local gameinfofolder = API.GameInfoFolder
	local gamestats = {
		gameStarted = (gameinfofolder and gameinfofolder:FindFirstChild("GameStarted")) and gameinfofolder.GameStarted.Value or false,
		cardVoting = (gameinfofolder and gameinfofolder:FindFirstChild("CardVoting")) and gameinfofolder.CardVoting.Value or false,
		dandyStoreOpen = (gameinfofolder and gameinfofolder:FindFirstChild("DandyStoreOpen")) and gameinfofolder.DandyStoreOpen.Value or false,
		floor = (gameinfofolder and gameinfofolder:FindFirstChild("Floor")) and gameinfofolder.Floor.Value or 0,
		floorActive = (gameinfofolder and gameinfofolder:FindFirstChild("FloorActive")) and gameinfofolder.FloorActive.Value or false,
		panicMode = (gameinfofolder and gameinfofolder:FindFirstChild("Panic")) and gameinfofolder.Panic.Value or false,
		panicTimer = (gameinfofolder and gameinfofolder:FindFirstChild("PanicTimer")) and gameinfofolder.PanicTimer.Value or false,
		machinesCompleted = (gameinfofolder and gameinfofolder:FindFirstChild("GeneratorsCompleted")) and gameinfofolder.GeneratorsCompleted.Value or 0,
		machinesRequired = (gameinfofolder and gameinfofolder:FindFirstChild("RequiredGenerators")) and gameinfofolder.RequiredGenerators.Value or 0,
		machinesLeft = ((gameinfofolder and gameinfofolder:FindFirstChild("RequiredGenerators")) and gameinfofolder.RequiredGenerators.Value or 0) - ((gameinfofolder and gameinfofolder:FindFirstChild("GeneratorsCompleted")) and gameinfofolder.GeneratorsCompleted.Value or 0),
		blackout = (gameinfofolder and gameinfofolder:FindFirstChild("BlackOut")) and gameinfofolder.BlackOut.Value or false,
		playersAlive = (gameinfofolder and gameinfofolder:FindFirstChild("ActivePlayers")) and #gameinfofolder.ActivePlayers:GetChildren() or 0,
		boughtNothingForThisManyFloors = (gameinfofolder and gameinfofolder:FindFirstChild("DandyTracker") and gameinfofolder.DandyTracker:FindFirstChild("NoBuy")) and gameinfofolder.DandyTracker.NoBuy.Value or 0,
		gameMessage = (gameinfofolder and gameinfofolder:FindFirstChild("Message")) and gameinfofolder.Message.Value or ""
	}

	if give == "table" then
		return gamestats
	else
		return gamestats[give]
	end
end --[[
example usage:

print("Floor " .. API.GetGameInfo("floor")) → "Floor 12"
print(API.GetGameInfo("machinesLeft") .. " machines left") → "2 machines left"

local info = API.GetGameInfo()
print(info.playersAlive .. " players alive | " .. info.machinesCompleted .. "/" .. info.machinesRequired .. " machines done") → "4 players alive | 3/5 machines done"

if API.GetGameInfo("blackout") then print("The lights are out") end → "The lights are out"
]]

function API.Panicking()
	API.Assert(API.InRun == true, ".Panicking: You can only use this function in a run.")

	return API.GetGameInfo("panicMode")
end --[[
example usage:

local panicking = API.Panicking() and "on" or "off"
print("Panic mode is " .. panicking) → "Panic mode is off"
]]

function API.IsBreakRoom()
	API.Assert(API.InRun == true, ".IsBreakRoom: You can only use this function in a run.")

	if not API.Get("room") then
		return false
	end

	return API.Get("room").Name == "BreakRoomMap"
end --[[
example usage:

local hammertime = API.IsBreakRoom() and "not" or ""
print("Currently " .. hammertime .. " in the break room") → "Currently not in the break room"
]]

function API.FetchItemInPlayerInventorySlot(player: Instance?, slot: number?)
	API.Assert(API.InRun == true, ".FetchItemInPlayerInventorySlot: You can only use this function in a run.")

	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".FetchItemInPlayerInventorySlot: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(slot ~= nil and typeof(slot) == "number", ".FetchItemInPlayerInventorySlot: Invalid \"slot\" parameter. Make sure \"slot\" exists and is a number.")

	local plrchar = player.Character or nil
	if not plrchar then
		API.Warn(".FetchItemInPlayerInventorySlot: Player does not have a Character.")
		return
	end

	local inventory = plrchar:FindFirstChild("Inventory")
	if not inventory then
		API.Warn(".FetchItemInPlayerInventorySlot: Player does not have an inventory.")
		return
	end

	local ins = inventory:FindFirstChild("Slot" .. slot)

	if not ins then
		return "None"
	end

	if (slot == 4) and not ins then
		return "None"
	end

	return ins.Value
end --[[
example usage:

print(API.FetchItemInPlayerInventorySlot(me, 1)) → "Bandage"
print(API.FetchItemInPlayerInventorySlot(me, 3)) → "None"

local thisguy = players.ThisGuy
print(thisguy.Name .. " has a " .. API.FetchItemInPlayerInventorySlot(thisguy, 2)) → "ThisGuy has a Valve"
]]

function API.FetchPlayerTrinketSlot(player: Instance?, slot: number?)
	API.Assert(API.InRun == true, ".FetchPlayerTrinketSlot: You can only use this function in a run.")

	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".FetchPlayerTrinketSlot: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(slot ~= nil and typeof(slot) == "number", ".FetchPlayerTrinketSlot: Invalid \"slot\" parameter. Make sure \"slot\" exists and is a number.")

	local trinketname = player:GetAttribute("EquippedTrinket" .. slot) or "None"

	return API.SpaceCamelCased(trinketname)
end --[[
example usage:

print(API.FetchPlayerTrinketSlot(me, 1)) → "Vee Remote"
print(API.FetchPlayerTrinketSlot(me, 2)) → "None"

local thisguy = players.ThisGuy
print(thisguy.Name .. " has a " .. API.FetchPlayerTrinketSlot(thisguy, 1) .. " equipped") → "ThisGuy has a Vee Remote equipped"
]]

function API.Get(ins: string?)
    API.Assert(ins ~= nil and typeof(ins) == "string", ".Get: Invalid \"ins\" parameter. Make sure \"ins\" is a string.")

    ins = string.lower(ins)

    if ins ~= "players" then
        API.Assert(API.InRun == true, ".Get: You can only use this function in a run.")
    end

    if ins == "room" then
        return API.RoomFolder:FindFirstChildWhichIsA("Model") or nil
    elseif ins == "freearea" or ins == "free area" then
        return API.FreeAreaFolder
    elseif ins == "players" then
        return API.PlayersFolder
    elseif ins == "items" then
        return API.ItemsFolder
    elseif ins == "twisteds" then
        return API.TwistedsFolder
    elseif ins == "machines" then
        return API.MachinesFolder
    elseif ins == "starpillows" or ins == "star pillows" then
        return API.StarPillowsFolder
    elseif ins == "losts" or ins == "spectatorghosts" or ins == "spectators" then
        return API.LostsFolder
    elseif ins == "elevator" then
        return API.Elevator
    elseif ins == "fakelevator" or ins == "brokenelevator" or ins == "broken elevator" then
        return API.FakeElevator
    end
end --[[
example usage:

local twisteds = API.Get("twisteds")
print(#twisteds:GetChildren() .. " twisteds are on the floor") → "3 twisteds are on the floor"
]]

-------------------------------------------------------------------------------------------------------------------------------

-- player handling
function API.GetPlayerInfo(player: Instance?, give: string?, mapNames: boolean?)
	API.Assert(API.InRun == true, ".GetPlayerInfo: You can only use this function in a run.")

	player = player or me
	give = give or "table" -- toon, health, tapes, extracting, walkSpeed, runSpeed, icon, inventorySlot1, inventorySlot2, inventorySlot3, inventorySlot4, trinketSlot1, trinketSlot2, abilityActive, dead, table
	mapNames = mapNames or false

	API.Assert(player ~= nil and player:IsA("Player"), ".GetPlayerInfo: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(give ~= nil and typeof(give) == "string", ".GetPlayerInfo: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(mapNames ~= nil and typeof(mapNames) == "boolean", ".GetPlayerInfo: Invalid \"mapNames\" parameter. Make sure \"mapNames\" is a boolean.")

	local theircharacter = player.Character
	local theirhumanoid = theircharacter and theircharacter:FindFirstChildWhichIsA("Humanoid")

	local config = theircharacter and theircharacter:FindFirstChild("Config")
	local theirstats = theircharacter and theircharacter:FindFirstChild("Stats")
	local plrgamestats = API.GameInfoFolder and API.GameInfoFolder:FindFirstChild("PlayerStats") and API.GameInfoFolder.PlayerStats:FindFirstChild(player.Name)

	local toon = player:GetAttribute("ToonName") or ""
	if mapNames and API.MapName and toon ~= "" then
		toon = API.MapName(toon)
	end

	local walkspeedbase = (theirstats and theirstats:FindFirstChild("WalkSpeed")) and theirstats.WalkSpeed.Value or 0
	local walkspeedmodifier = (theirstats and theirstats:FindFirstChild("SpeedModifier")) and theirstats.SpeedModifier.Value or 1

	local runspeedbase = (theirstats and theirstats:FindFirstChild("RunSpeed")) and theirstats.RunSpeed.Value or 0
	local runspeedmodifier = (theirstats and theirstats:FindFirstChild("RunSpeedModifier")) and theirstats.RunSpeedModifier.Value or 1

	local abilityactive = false
	if theircharacter and theircharacter:FindFirstChild("Abilities") then
		for _, ability in pairs(theircharacter.Abilities:GetChildren()) do
			if ability:FindFirstChild("CurrentCooldown") and ability.CurrentCooldown.Value == 0 then
				abilityactive = true
				break
			end
		end
	end

	local data = {
		toon = toon,
		health = theirhumanoid and theirhumanoid.Health or 0,
		tapes = (plrgamestats and plrgamestats:FindFirstChild("SurvivalPoints")) and plrgamestats.SurvivalPoints.Value or 0,
		extracting = theircharacter and theircharacter:FindFirstChild("Decoding") and theircharacter.Decoding.Value or nil,
		walkSpeed = walkspeedbase * walkspeedmodifier,
		runSpeed = runspeedbase * runspeedmodifier,
		icon = (config and config:FindFirstChild("Icon")) and config.Icon.Texture or "rbxassetid://0",
		inventorySlot1 = API.FetchItemInPlayerInventorySlot and API.FetchItemInPlayerInventorySlot(player, 1) or nil,
		inventorySlot2 = API.FetchItemInPlayerInventorySlot and API.FetchItemInPlayerInventorySlot(player, 2) or nil,
		inventorySlot3 = API.FetchItemInPlayerInventorySlot and API.FetchItemInPlayerInventorySlot(player, 3) or nil,
		inventorySlot4 = API.FetchItemInPlayerInventorySlot and API.FetchItemInPlayerInventorySlot(player, 4) or nil,
		trinketSlot1 = API.FetchPlayerTrinketSlot and API.FetchPlayerTrinketSlot(player, 1) or nil,
		trinketSlot2 = API.FetchPlayerTrinketSlot and API.FetchPlayerTrinketSlot(player, 2) or nil,
		abilityactive = abilityactive,
		dead = API.Get("players"):FindFirstChild(player.Name) or nil,
	}

	if give == "table" then
		return data
	else
		return data[give]
	end
end --[[
example usage:

print(API.GetPlayerInfo(me, "toon")) → "Poppy"
print(API.GetPlayerInfo(me, "health") .. " HP") → "100 HP"

local thisguy = players.ThisGuy
local info = API.GetPlayerInfo(thisguy)
print(thisguy.Name .. " is playing as " .. info.toon .. " and currently has " .. info.tapes .. " tapes") → "ThisGuy is playing as Shelly and currently has 12 tapes"

print(API.GetPlayerInfo(thisguy, "dead") and "dead" or "alive") → "alive"
]]

function API.Exists(player: Instance?)
	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".Exists: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	return API.Get("players"):FindFirstChild(player.Name)
end --[[
example usage:

print(API.Exists(players.ThisGuy) and "exists" or "doesn't exist yet") → "ThisGuy exists"
]]

function API.GetPlayersAlive(give: string?, toonify: boolean?)
	API.Assert(API.InRun == true, ".GetPlayersAlive: You can only use this function in a run.")

	give = give or "table" -- table, stringList, number
	toonify = toonify or false

	API.Assert(give ~= nil and typeof(give) == "string", ".GetPlayersAlive: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(toonify ~= nil and typeof(toonify) == "boolean", ".GetPlayersAlive: Invalid \"toonify\" parameter. Make sure \"toonify\" is a boolean.")

	local alive = {}
	for _, player in ipairs(players:GetPlayers()) do
		local dead = API.GetPlayerInfo(player, "dead")
		if not dead then
			table.insert(alive, player)
		end
	end

	if give == "table" then
		return alive
	elseif give == "stringList" then
		local names = {}
		for _, player in ipairs(alive) do
			local name = player.Name
			if toonify then
				name = API.MapName(API.GetPlayerInfo(player, "toon")) or name
			end
			table.insert(names, name)
		end
		return table.concat(names, ", ")
	elseif give == "number" then
		return #alive
	end
end --[[
example usage:

print(API.GetPlayersAlive("number") .. " players alive") → "4 players alive"
print(API.GetPlayersAlive("stringList")) → "You, ThisGuy, ThatGuy, OtherGuy"
print(API.GetPlayersAlive("stringList", true)) → "Poppy, Shelly, Astro, Pebble"

for _, player in ipairs(API.GetPlayersAlive()) do
	print(player.Name .. " is still alive") → "ThisGuy is still alive"
end
]]

function API.GetPlayersInElevator(give: string?, toonify: boolean?)
	API.Assert(API.InRun == true, ".GetPlayersInElevator: You can only use this function in a run.")

	give = give or "table" -- table, stringList, number
	toonify = toonify or false

	API.Assert(give ~= nil and typeof(give) == "string", ".GetPlayersInElevator: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(toonify ~= nil and typeof(toonify) == "boolean", ".GetPlayersInElevator: Invalid \"toonify\" parameter. Make sure \"toonify\" is a boolean.")

	local hitbox = API.Elevator and (API.Elevator:FindFirstChild("ElevatorHitBox") or API.Elevator:FindFirstChild("MonsterBlocker"))
	if not hitbox then 
		if give == "number" then return 0 end
		if give == "stringList" then return "" end
		return {} 
	end

	local overlapping = workspace:GetPartsInPart(hitbox)
	local inside = {}
	local checked = {}

	for _, part in ipairs(overlapping) do
		if part.Name == "HumanoidRootPart" then
			local character = part.Parent
			if character and character:FindFirstChild("Humanoid") then
				local player = players:GetPlayerFromCharacter(character)
				if player and not checked[player] then
					checked[player] = true
					table.insert(inside, player)
				end
			end
		end
	end

	if give == "table" then
		return inside
	elseif give == "stringList" then
		local names = {}
		for _, player in ipairs(inside) do
			local name = player.Name
			if toonify then
				name = API.MapName(API.GetPlayerInfo(player, "toon")) or name
			end
			table.insert(names, name)
		end
		return table.concat(names, ", ")
	elseif give == "number" then
		return #inside
	end
end --[[
example usage:

print(API.GetPlayersInElevator("number") .. " players in the elevator") → "3 players in the elevator"
print(API.GetPlayersInElevator("stringList")) → "You, ThisGuy, ThatGuy"
print(API.GetPlayersInElevator("stringList", true)) → "Poppy, Shelly, Astro"

for _, player in ipairs(API.GetPlayersInElevator()) do
	print(player.Name .. " is in the elevator") → "ThisGuy is in the elevator"
end
]]

function API.GetPlayersOutOfElevator(give: string?, toonify: boolean?)
	API.Assert(API.InRun == true, ".GetPlayersOutOfElevator: You can only use this function in a run.")

	give = give or "table" -- table, stringList, number
	toonify = toonify or false

	API.Assert(give ~= nil and typeof(give) == "string", ".GetPlayersOutOfElevator: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(toonify ~= nil and typeof(toonify) == "boolean", ".GetPlayersOutOfElevator: Invalid \"toonify\" parameter. Make sure \"toonify\" is a boolean.")

	local hitbox = API.Elevator and (API.Elevator:FindFirstChild("ElevatorHitBox") or API.Elevator:FindFirstChild("MonsterBlocker"))
	local playersinside = {}

	if hitbox then
		local overlapping = workspace:GetPartsInPart(hitbox)
		local checked = {}

		for _, part in ipairs(overlapping) do
			if part.Name == "HumanoidRootPart" then
				local character = part.Parent
				if character and character:FindFirstChild("Humanoid") then
					local player = players:GetPlayerFromCharacter(character)
					if player and not checked[player] then
						checked[player] = true
						table.insert(playersinside, player)
					end
				end
			end
		end
	end

	local insidemapped = {}
	for _, p in ipairs(playersinside) do
		insidemapped[p] = true
	end

	local outside = {}
	for _, player in ipairs(players:GetPlayers()) do
		if not insidemapped[player] then
			table.insert(outside, player)
		end
	end

	if give == "table" then
		return outside
	elseif give == "stringList" then
		local names = {}
		for _, player in ipairs(outside) do
			local name = player.Name
			if toonify and API.MapName then
				name = API.MapName(API.GetPlayerInfo(player, "toon")) or name
			end
			table.insert(names, name)
		end
		return table.concat(names, ", ")
	elseif give == "number" then
		return #outside
	end
end --[[
example usage:

print(API.GetPlayersOutOfElevator("number") .. " players still outside") → "1 players still outside"
print(API.GetPlayersOutOfElevator("stringList")) → "OtherGuy"
print(API.GetPlayersOutOfElevator("stringList", true)) → "Pebble"

if API.GetPlayersOutOfElevator("number") == 0 then
	print("Everyone is in the elevator") → "Everyone is in the elevator"
end
]]

function API.TrinketActiveFor(trinket: string?, player: Instance?)
	API.Assert(API.InRun == true, ".TrinketActiveFor: You can only use this function in a run.")

	trinket = trinket or "VeeRemote" -- Alarm, CardboardArmor, ClownHorn, MemoryLocket, PullToy, RibbonSpool, SavoryCharm, VanityMirror, VeeRemote, Wrench
	player = player or me

	API.Assert(trinket ~= nil and typeof(trinket) == "string", ".TrinketActiveFor: Invalid \"trinket\" parameter. Make sure \"trinket\" is a string.")
	API.Assert(player ~= nil and player:IsA("Player"), ".TrinketActiveFor: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	local active = false
	local trinketsfolder = player.Character:FindFirstChild("Trinkets")

	if trinketsfolder then
		for _, slot in ipairs(trinketsfolder:GetChildren()) do
			if slot.Value == trinket then
				active = slot:FindFirstChild("Active")
				if active then
					active = slot:FindFirstChild("Active").Value
				end
			end
		end
	end

	return active
end --[[
example usage:

print(API.TrinketActiveFor("VeeRemote")) → true

local thisguy = players.ThisGuy
print(API.TrinketActiveFor("Wrench", thisguy)) → false

if API.TrinketActiveFor("DuckToy") then
	print("Your Duck Toy is active") → "Your Duck Toy is active"
end
]]

function API.GetMachineTypeOfPlayerExtracting(player: Instance?)
	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".GetMachineTypeOfPlayerExtracting: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	local machine = API.GetPlayerInfo(player, "extracting")
	if not machine or typeof(machine) ~= "Instance" then
		return nil
	end

	local info = API.GetMachineInfo(machine, "table")
	if not info then
		return nil
	end

	local possibleslots = {
		{ slot = info.slot1, mtype = info.machineType },
		{ slot = info.slot2, mtype = info.machineType2 },
		{ slot = info.slot3, mtype = info.machineType3 },
		{ slot = info.slot4, mtype = info.machineType4 },
	}

	if player.Character then
		for _, entry in ipairs(possibleslots) do
			if entry.slot == player.Character then
				return entry.mtype
			end
		end
	end

	return info.type
end --[[
example usage:

allan please add details
]]

function API.GetPlayerToon(player: Instance?)
	API.Assert(API.InRun == true, ".GetPlayerToon: You can only use this function in a run.")

	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".GetPlayerToon: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	return API.GetPlayerInfo(player, "toon")
end --[[
example usage:

print("You are playing as " .. API.GetPlayerToon()) → "You are playing as Boxten"

local thisguy = players.ThisGuy
print(thisguy.Name .. " is playing as " .. API.GetPlayerToon(thisguy)) → "ThisGuy is playing as Cosmo"
]]

function API.PlayerCanUseAbility(player: Instance?)
	API.Assert(API.InRun == true, ".PlayerCanUseAbility: You can only use this function in a run.")

	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".PlayerCanUseAbility: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	return API.GetPlayerInfo(player, "abilityActive")
end --[[
example usage:

print(API.PlayerCanUseAbility()) → true

local thisguy = players.ThisGuy
local thisguycan = API.PlayerCanUseAbility(thisguy) and "" or "not"
print(thisguy.Name .. " can" .. thisguycan .. " use their ability") → "ThisGuy cannot use their ability"

if API.PlayerCanUseAbility() then
	print("Your ability is ready") → "Your ability is ready"
end
]]

function API.NearTwisted(player: Instance?, studs: number?, raycastCheck: boolean?)
	API.Assert(API.InRun == true, ".NearTwisted: You can only use this function in a run.")
	API.Assert(studs ~= nil and typeof(studs) == "number", ".NearTwisted: Invalid \"studs\" parameter. Make sure \"studs\" exists and is a number.")

	player = player or me
	studs = studs or 20
	raycastCheck = raycastCheck or false

	API.Assert(player ~= nil and player:IsA("Player"), ".NearTwisted: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(raycastCheck ~= nil and typeof(raycastCheck) == "boolean", ".NearTwisted: Invalid \"raycastCheck\" parameter. Make sure \"raycastCheck\" is a boolean.")

	local theirchar = player.Character
	local theirroot = theirchar and theirchar:FindFirstChild("HumanoidRootPart")

	if not API.TwistedsFolder or not theirroot then 
		return false 
	end

	for _, obj in ipairs(API.Get("twisteds"):GetChildren()) do
		if typeof(obj) == "Instance" and obj:IsA("Model") then
			local name = obj.Name

			if name:find("Blott") or name:find("Connie") or name:find("Waxwell") or name:find("Rodger") then
				continue
			end

			local twistedpos = nil

			pcall(function()
				twistedpos = obj:GetPivot().Position
			end)

			if not twistedpos then
				local twistedroot = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
				if twistedroot and twistedroot:IsA("BasePart") then
					twistedpos = twistedroot.Position
				end
			end

			if twistedpos then
				local flatoffset = Vector3.new(twistedpos.X - theirroot.Position.X, 0, twistedpos.Z - theirroot.Position.Z)
				local distance = flatoffset.Magnitude
				
				if distance <= studs then
					if raycastCheck then
						local origin = theirroot.Position
						local direction = twistedpos - origin

						local params = RaycastParams.new()
						params.FilterType = Enum.RaycastFilterType.Exclude
						params.FilterDescendantsInstances = {theirchar, obj}
						params.IgnoreWater = true

						local result = workspace:Raycast(origin, direction, params)
						if not result then
							return true
						end
					else
						return true
					end
				end
			end
		end
	end

	return false
end --[[
example usage:

if API.NearTwisted(players.ThisGuy, 20) then
	warn("ThisGuy is 20 studs near a Twisted") → "ThisGuy is 20 studs near a Twisted"
else
	print("ThisGuy is not 20 studs near a Twisted") → "ThisGuy is not 20 studs near a Twisted"
end

if API.NearTwisted(players.ThisGuy, API.GetTwistedInfo(API.GetTwistedInfo(API.Get("twisteds").BoxtenMonster, "sightRadius"), true) then
	warn("ThisGuy is 20 studs within Twisted Boxten's sight") → "ThisGuy is 20 studs within Twisted Boxten's sight"
else
	print("ThisGuy is not 20 studs within Twisted Boxten's sight") → "ThisGuy is not 20 studs within Twisted Boxten's sight"
end
]]

-------------------------------------------------------------------------------------------------------------------------------

-- floor handling
function API.GetTwistedsOnFloor(give: string?, mapNames: boolean?)
	API.Assert(API.InRun == true, ".GetTwistedsOnFloor: You can only use this function in a run.")

	give = give or "table" -- table, stringList, number
	mapNames = mapNames or false

	API.Assert(give ~= nil and typeof(give) == "string", ".GetTwistedsOnFloor: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(mapNames ~= nil and typeof(mapNames) == "boolean", ".GetTwistedsOnFloor: Invalid \"mapNames\" parameter. Make sure \"mapNames\" is a boolean.")

	local twistedsfolder = API.Get("twisteds")
	local twisteds = {}

	if twistedsfolder then
		for _, obj in ipairs(twistedsfolder:GetChildren()) do
			if typeof(obj) == "Instance" then
				table.insert(twisteds, obj)
			end
		end
	end

	if give == "table" then
		return twisteds
	elseif give == "stringList" or give == "tableList" then
		local names = {}
		for _, twisted in ipairs(twisteds) do
			local name = twisted.Name
			if mapNames then
				name = API.MapName(name) or name
			end
			table.insert(names, name)
		end
		return table.concat(names, ", ")
	elseif give == "number" then
		return #twisteds
	end
end --[[
example usage:

print(API.GetTwistedsOnFloor("number") .. " twisteds on this floor") → "3 twisteds on this floor"
print(API.GetTwistedsOnFloor("stringList")) → "BoxtenMonster, CosmoMonster, SproutMonster"
print(API.GetTwistedsOnFloor("stringList", true)) → "Twisted Boxten, Twisted Cosmo, Twisted Sprout"

for _, twisted in ipairs(API.GetTwistedsOnFloor()) do
	print(twisted.Name) → "BoxtenMonster"
end
]]

function API.GetItemsOnFloor(give: string?, mapNames: boolean?, numberize: boolean?)
    API.Assert(API.InRun == true, ".GetItemsOnFloor: You can only use this function in a run.")

    give = give or "table" -- table, stringList, number
    mapNames = mapNames or false
    numberize = numberize or false

    API.Assert(give ~= nil and typeof(give) == "string", ".GetItemsOnFloor: Invalid \"give\" parameter. Make sure \"give\" is a string.")
    API.Assert(mapNames ~= nil and typeof(mapNames) == "boolean", ".GetItemsOnFloor: Invalid \"mapNames\" parameter. Make sure \"mapNames\" is a boolean.")
    API.Assert(numberize ~= nil and typeof(numberize) == "boolean", ".GetItemsOnFloor: Invalid \"numberize\" parameter. Make sure \"numberize\" is a boolean.")

    local itemsfolder = API.Get("items")
    local items = {}

    if itemsfolder then
        for _, obj in ipairs(itemsfolder:GetChildren()) do
            if typeof(obj) == "Instance" then
                table.insert(items, obj)
            end
        end
    end

    if give == "table" then
        return items
    elseif give == "stringList" or give == "tableList" then
        local names = {}
        local counts = {}
        local order = {}

        for _, item in ipairs(items) do
            local name = item.Name
            if mapNames then
                name = API.MapName(name) or name
            end

            if numberize then
                if not counts[name] then
                    counts[name] = 0
                    table.insert(order, name)
                end
                counts[name] += 1
            else
                table.insert(names, name)
            end
        end

        if numberize then
            for _, name in ipairs(order) do
                local count = counts[name]
                if count > 1 then
                    table.insert(names, ("%s [x%d]"):format(name, count))
                else
                    table.insert(names, name)
                end
            end
        end

        return table.concat(names, ", ")
    elseif give == "number" then
        return #items
    end
end --[[
example usage:

print(API.GetItemsOnFloor("number") .. " items on the floor") → "5 items on the floor"
print(API.GetItemsOnFloor("stringList")) → "Bandage, Bandage, SpeedCandy"
print(API.GetItemsOnFloor("stringList", true)) → "Bandage, Bandage, Speed Candy"

for _, item in ipairs(API.GetItemsOnFloor()) do
	print(item.Name) → "Bandage"
end
]]

local function mapmachinetype(type)
	if type == "MovementTreadmill" then
		return "Treadmill"
	elseif type == "Circle" then
		return "Circle"
	elseif type == "Barnaby" then
		return "Arcade"
	else
		return "Normal"
	end
end

local function getoffset(parent, child)
	local child = parent and parent:FindFirstChild(child)
	return child and child:IsA("BasePart") and (child.CFrame * CFrame.new(0, 2.3, 0)) or nil
end

local function getvalue(folder, child, fallback)
	local obj = folder and folder:FindFirstChild(child)
	return (obj and obj.Value ~= nil) and obj.Value or fallback
end

local slotfolders = {
	[1] = "TeleportPositions",
	[2] = "TeleportPositions_Mirror",
	[3] = "TeleportPositions_S3",
	[4] = "TeleportPositions_S4",
	[5] = "TeleportPositions_S5",
	[6] = "TeleportPositions_S6",
	[7] = "TeleportPositions_S7",
	[8] = "TeleportPositions_S8",
}

function API.GetMachineInfo(machine: Instance?, give: string?)
	API.Assert(API.InRun == true, ".GetMachineInfo: You can only use this function in a run.")
	API.Assert(machine ~= nil and typeof(machine) == "Instance", ".GetMachineInfo: Invalid \"machine\" parameter. Make sure \"machine\" is an Instance.")

	give = give or "table" -- type, currentAmount, position, position2, slotCount, slotPositions, slotTypes, completed, possessed, debuffed, inspired, machineType, machineType2, machineType3, machineType4, slot1, slot2, slot3, slot4, slot5, slot6, slot7, slot8, table
	API.Assert(typeof(give) == "string", ".GetMachineInfo: Invalid \"give\" parameter. Make sure \"give\" is a string.")

	local teleportpositions = machine:FindFirstChild("TeleportPositions")

	local dualmachine = machine:GetAttribute("IsDualGen")
	local quadmachine = machine:GetAttribute("MachineFamily") == "QUAD"
	local thebigone = machine:GetAttribute("MachineFamily") == "OCTA"

	local slotcount = thebigone and 8 or (quadmachine and 4) or (dualmachine and 2) or 1

	local rawtypes = {
		[1] = machine:GetAttribute("MinigameType"),
		[2] = machine:GetAttribute("Prompt2MinigameType"),
		[3] = machine:GetAttribute("Prompt3MinigameType"),
		[4] = machine:GetAttribute("Prompt4MinigameType")
	}

	local slotpositions = {}
	local slottypes = {}
	for slot = 1, slotcount do
		local folder = (slot == 1) and teleportpositions or machine:FindFirstChild(slotfolders[slot])
		local raw = rawtypes[slot]

		local cf = nil
		if folder then
			if raw == "MovementTreadmill" then
				cf = getoffset(folder, "TreadmillTeleportPosition")
			end
			cf = cf or getoffset(folder, "TeleportPosition")
		end

		slotpositions[slot] = cf
		slottypes[slot] = raw and mapmachinetype(raw) or "Normal"
	end

	local position = slotpositions[1] or nil
	local position2 = slotpositions[2] or nil

	local machtype = slottypes[1]
	local machtype2 = dualmachine and slottypes[2] or "Normal"
	local machtype3 = slotcount >= 3 and slottypes[3] or "Normal"
	local machtype4 = slotcount >= 4 and slottypes[4] or "Normal"

	local resolvedtype = machtype
	if thebigone then
		resolvedtype = "THE BIG ONE"
	elseif quadmachine then
		resolvedtype = ("Quad %s, %s, %s, and %s"):format(machtype, machtype2, machtype3, machtype4)
	elseif dualmachine then
		resolvedtype = ("Dual %s and %s"):format(machtype, machtype2)
	end

	local machinestats = machine:FindFirstChild("Stats")
	local active = getvalue(machinestats, "ActivePlayer", nil)
	local active2 = getvalue(machinestats, "ActivePlayer2", nil)
	local active3 = getvalue(machinestats, "ActivePlayer3", nil)
	local active4 = getvalue(machinestats, "ActivePlayer4", nil)
	local active5 = getvalue(machinestats, "ActivePlayer5", nil)
	local active6 = getvalue(machinestats, "ActivePlayer6", nil)
	local active7 = getvalue(machinestats, "ActivePlayer7", nil)
	local active8 = getvalue(machinestats, "ActivePlayer8", nil)

	local data = {
		type = resolvedtype,
		currentAmount = getvalue(machinestats, "CurrentAmount", 0),
		position = position,
		position2 = position2,
		slotCount = slotcount,
		slotPositions = slotpositions,
		slotTypes = slottypes,
		completed = getvalue(machinestats, "Completed", false),
		possessed = getvalue(machinestats, "Connie", false),
		debuffed = machine:GetAttribute("BrushaDebuffed") or false,
		inspired = machine:GetAttribute("Inspired") or false,
		machineType = machtype,
		machineType2 = machtype2,
		machineType3 = machtype3,
		machineType4 = machtype4,
		slot1 = active,
		slot2 = active2,
		slot3 = active3,
		slot4 = active4,
		slot5 = active5,
		slot6 = active6,
		slot7 = active7,
		slot8 = active8,
	}

	return give == "table" and data or data[give]
end --[[
example usage:

local machine = API.Get("machines"):GetChildren()[1]

print(API.GetMachineInfo(machine, "type")) → "Treadmill"
print(API.GetMachineInfo(machine, "completed")) → false
print(API.GetMachineInfo(machine, "possessed")) → true

local info = API.GetMachineInfo(machine)
print(info.type .. " machine | debuffed: " .. tostring(info.debuffed) .. " | inspired: " .. tostring(info.inspired)) → "Treadmill machine | debuffed: false | inspired: true"
]]

function API.CountTwistedObstacles()
	API.Assert(API.InRun == true, ".CountTwistedObstacles: You can only use this function in a run.")

	local count = 0

	if API.FreeAreaFolder then
		for _, obj in ipairs(API.FreeAreaFolder:GetChildren()) do
			if obj.Name:find("Tendril") then
				count += 1
			end
		end
	end

	for _, obj in ipairs(API.Get("room"):GetChildren()) do
		if obj.Name:find("BlotHand") then
			count += 1
		end
	end

	return count
end --[[
example usage:

local obstacles = API.CountTwistedObstacles()
if obstacles > 0 then
	print("There are " .. obstacles .. " Twisted obstacles in this room") → "There are 2 Twisted obstacles in this room"
end
]]

function API.GetStarPillowOwner(pillow: Instance?, give: string?, mapNames: boolean?)
	give = give or "character" -- name, character, instance
	mapNames = mapNames or false

	API.Assert(pillow ~= nil and typeof(pillow) == "Instance", ".GetStarPillowOwner: Invalid \"pillow\" parameter. Make sure \"pillow\" exists and is an Instance.")
	API.Assert(mapNames ~= nil and typeof(mapNames) == "boolean", ".GetStarPillowOwner: Invalid \"mapNames\" parameter. Make sure \"mapNames\" is a boolean.")

	local kind = pillow:GetAttribute("PillowKind") or "Toon"
	local owner = pillow:FindFirstChild("StarPillowTarget") and pillow.StarPillowTarget.Value or nil

	if give == "character" or give == "instance" then
		if kind == "Twisted" then
			give = API.Get("twisteds"):FindFirstChild("AstroMonster")
		elseif kind == "Toon" then
			give = owner
		end
	elseif give == "name" then
		if kind == "Twisted" then
			give = mapNames and "Twisted Astro" or "AstroMonster" 
		elseif kind == "Toon" then
			give = owner and owner.Name or nil
		end
	end

	return give
end --[[
example usage:

print("This random Star pillow belongs to " .. API.GetStarPillowOwner(API.Get("starpillows")[1], "name") .. ".") → "This random Star pillow belongs to ThisGuy."
print("This random Star pillow belongs to " .. API.GetStarPillowOwner(API.Get("starpillows")[3], "name", true) .. ".") → "This random Star pillow belongs to Twisted Astro."
]]

function API.IsFloorLoaded()
	return API.IsBreakRoom() or API.GetGameInfo("gameMessage"):find("Doors open")
end --[[
example usage:

local isit = API.IsFloorLoaded()
if isit then
	warn("The floor is fully loaded") → "The floor is fully loaded"
else
	print("The floor has not finished loading") → "The floor has not finished loading"
end
]]

function API.IsFloorUnloading()
	return API.GetGameInfo("gameMessage"):find("Quickly") and not API.Get("elevator"):FindFirstChild("Opened").Value
end --[[
example usage:

local isit = API.IsFloorUnloading()
if isit then
	warn("The floor is unloading") → "The floor is unloading"
else
	print("The floor is fully loaded") → "The floor is fully loaded"
end
]]

-------------------------------------------------------------------------------------------------------------------------------

-- twisted handling
function API.GetTwistedInfo(twisted: Instance?, give: string?)
	API.Assert(API.InRun == true, ".GetTwistedInfo: You can only use this function in a run.")
	API.Assert(twisted ~= nil and typeof(twisted) == "Instance", ".GetTwistedInfo: Invalid \"twisted\" parameter. Make sure \"twisted\" exists and is an Instance.")

	give = give or "table" -- mappedName, wanderSpeed, chaseSpeed, alerted, rarity, chasing, hitboxRadius, detectionRadius, sightRadius, hearingRadius, research, awake, table

	API.Assert(give ~= nil and typeof(give) == "string", ".GetTwistedInfo: Invalid \"give\" parameter. Make sure \"give\" is a string.")

	local name = twisted.Name
	local statsfolder = twisted:FindFirstChild("Stats")

	local cannotchase = name:find("Connie") or name:find("Blot") or name:find("Waxwell")
	local chaser = not cannotchase and twisted:FindFirstChild("Chaser")

	local chasingvalue = not cannotchase and twisted:FindFirstChild("ChasingValue")

	local awake = false
	if name == "RodgerMonster" or name == "RazzleDazzleMonster" then
		awake = twisted:GetAttribute("Awake") == true
	end

	local data = {
		mappedName = API.MapName(name),
		wanderSpeed = statsfolder:FindFirstChild("WalkSpeed").Value or 0,
		chaseSpeed = statsfolder:FindFirstChild("ChaseSpeed").Value or 0,
		alerted = twisted:GetAttribute("Alerted") or false,
		rarity = API.GetTwistedRarity(twisted),
		chasing = chasingvalue and chasingvalue.Value or false,
		hitboxRadius = (chaser and chaser:FindFirstChild("KillRadius")) and chaser.KillRadius.Value or 0,
		detectionRadius = (chaser and chaser:FindFirstChild("InstantRadius")) and chaser.InstantRadius.Value or 0,
		sightRadius = (chaser and chaser:FindFirstChild("VisionRadius")) and chaser.VisionRadius.Value or 0,
		hearingRadius = (chaser and chaser:FindFirstChild("HearingRadius")) and chaser.HearingRadius.Value or 0,
		research = API.GetTwistedResearchFromPlayer(twisted),
		awake = awake
	}

	if give == "table" then
		return data
	else
		return data[give]
	end
end --[[
example usage:

local boxten = API.Get("twisteds").BoxtenMonster

print(API.GetTwistedInfo(boxten, "mappedName")) → "Twisted Boxten"
print(API.GetTwistedInfo(boxten, "rarity")) → "Common"
print(API.GetTwistedInfo(boxten, "chasing")) → false

local info = API.GetTwistedInfo(boxten)
print(info.mappedName .. " (" .. info.rarity .. ") | sight radius: " .. info.sightRadius .. " | research: " .. info.research .. "%") → "Twisted Boxten (Common) | sight radius: 40 | research: 100%"
]]

function API.GetTwistedsChasingPlayer(player: Instance?, give: string?, mapNames: boolean?)
	API.Assert(API.InRun == true, ".GetTwistedsChasingPlayer: You can only use this function in a run.")

	player = player or me
	give = give or "table" -- table, stringList, number
	mapNames = mapNames or false

	API.Assert(player ~= nil and player:IsA("Player"), ".GetTwistedsChasingPlayer: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(give ~= nil and typeof(give) == "string", ".GetTwistedsChasingPlayer: Invalid \"give\" parameter. Make sure \"give\" is a string.")
	API.Assert(mapNames ~= nil and typeof(mapNames) == "boolean", ".GetTwistedsChasingPlayer: Invalid \"mapNames\" parameter. Make sure \"mapNames\" is a boolean.")

	local chasing = {}
	local twistedsfolder = API.Get("twisteds")

	if twistedsfolder then
		for _, twisted in ipairs(twistedsfolder:GetChildren()) do
			if typeof(twisted) == "Instance" and twisted:IsA("Model") then
				local chasetarget = API.GetTwistedInfo(twisted, "chasing")

				local ischasing = false
				if chasetarget == player.Character then
					ischasing = true
				end

				if ischasing then
					table.insert(chasing, twisted)
				end
			end
		end
	end

	if give == "table" then
		return chasing
	elseif give == "stringList" or give == "tableList" then
		local names = {}
		for _, twisted in ipairs(chasing) do
			local name = twisted.Name
			if mapNames then
				name = API.MapName(name) or name
			end
			table.insert(names, name)
		end
		return table.concat(names, ", ")
	elseif give == "number" then
		return #chasing
	end

	return chasing
end --[[
example usage:

print(API.GetTwistedsChasingPlayer(me, "stringList", true) .. " are chasing you") → "Twisted Boxten, Twisted Cosmo, Twisted Sprout are chasing you"

local thisguy = players.ThisGuy
print(API.GetTwistedsChasingPlayer(thisguy, "stringList") .. " are chasing " .. thisguy.Name) → "BoxtenMonster, CosmoMonster, SproutMonster are chasing ThisGuy"
]]

local lasthits = setmetatable({}, { __mode = "k" })
local lastchased = setmetatable({}, { __mode = "k" })
local lasthazard = setmetatable({}, { __mode = "k" })
local monitored = setmetatable({}, { __mode = "k" })

local mainmaid = tisha.new()
local sessionmaid = nil

local currentfolder = nil
local foldertimeout = 10

local function getplayerattacker(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local origin = root.Position

	local function tracking(obj, handroot, range)
		if not handroot then return false end
		local trackedChar = obj:FindFirstChild("TrackedCharacter")
		return (handroot.Position - origin).Magnitude <= range
			and obj:GetAttribute("IsTracking")
			and trackedChar and trackedChar.Value == character
	end

	local freearea = API.Get("freearea")
	if freearea then
		for _, obj in ipairs(freearea:GetChildren()) do
			if obj.Name:find("Tendril") and tracking(obj, obj:FindFirstChild("HumanoidRootPart"), 18) then
				return "Twisted Sprout's tendril", obj
			end
		end
	end

	local room = API.Get("room")
	if room then
		for _, obj in ipairs(room:GetChildren()) do
			if obj.Name:find("BlotHand") then
				local model = obj:FindFirstChildWhichIsA("Model")
				local handroot = model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("RootPart"))
				if tracking(obj, handroot, 18) then
					return "Twisted Blot's hand", obj
				end
			end
		end
	end

	return nil
end

local function recordhit(twisted)
	local name = twisted and twisted.Name or "nil"

	local chasing = twisted and twisted:FindFirstChild("ChasingValue")
	local target = chasing and chasing.Value

	if typeof(target) ~= "Instance" then
		target = twisted and lastchased[twisted]
	end

	if typeof(target) ~= "Instance" then
		API.Debug("warn", "recordhit: Target is not a valid instance for Twisted: " .. name)
		return
	end

	if target:IsA("Player") then target = target.Character end
	if not target then
		API.Debug("warn", "recordhit: Target character could not be resolved for Twisted: " .. name)
		return
	end

	lasthits[target] = { twisted = twisted, time = os.clock() }
	API.Debug("succ", "recordhit: Success! Twisted \"" .. name .. "\" hit target character \"" .. target.Name .. "\"")
end

local function monitortwisted(twisted)
	if not twisted:IsA("Model") or monitored[twisted] then return end
	API.Debug("print", "monitortwisted: Monitoring new Twisted: " .. twisted.Name)

	local maid = tisha.new()
	monitored[twisted] = maid

	local function release()
		if monitored[twisted] ~= maid then return end
		monitored[twisted] = nil
		lastchased[twisted] = nil
		maid:destroy()
	end

	local function watchchasing(value)
		if not value:IsA("ObjectValue") then return end

		local function remember()
			if typeof(value.Value) == "Instance" then
				lastchased[twisted] = value.Value
			end
		end

		remember()
		maid:give(value:GetPropertyChangedSignal("Value"):Connect(remember))
	end

	local existing = twisted:FindFirstChild("ChasingValue")
	if existing then watchchasing(existing) end

	maid:give(twisted.ChildAdded:Connect(function(child)
		if child.Name == "ChasingValue" then
			watchchasing(child)
		end
	end))

	maid:give(twisted:GetAttributeChangedSignal("Attacking"):Connect(function()
		local attacking = twisted:GetAttribute("Attacking")
		API.Debug("print", "monitortwisted: Twisted \"" .. twisted.Name .. "\"'s \"Attacking\" attribute changed to: " .. tostring(attacking))
		if attacking == true then
			recordhit(twisted)
		end
	end))

	maid:give(twisted.Destroying:Connect(function()
		API.Debug("warn", "monitortwisted: Twisted model \"" .. twisted.Name .. "\" destroyed / removed.")
		release()
	end))

	if twisted:GetAttribute("Attacking") == true then
		API.Debug("print", "monitortwisted: Twisted " .. twisted.Name .. " is already attacking upon initialization.")
		recordhit(twisted)
	end
end

local function monitorroom(room)
	API.Debug("print", "monitorroom: Called / restarted.")

	if sessionmaid then
		API.Debug("print", "monitorroom: Destroying previous session maid.")
		sessionmaid:destroy()
	end

	local maid = tisha.new()
	sessionmaid = maid

	local previousfolder = currentfolder

	maid:spawn(function()
		API.Debug("print", "monitorroom: Waiting for the new room's Twisteds folder...")

		local startedat = os.clock()
		local folder

		while task.wait(0.1) do
			if room and not room.Parent then
				API.Debug("warn", "monitorroom: Room was removed before its Twisteds folder appeared.")
				return
			end

			folder = API.Get("twisteds")

			if typeof(folder) == "Instance" and folder:IsDescendantOf(game) then
				if room and folder:IsDescendantOf(room) then break end
				if folder ~= previousfolder then break end
				if os.clock() - startedat > foldertimeout then break end
			end
		end

		currentfolder = folder
		API.Debug("succ", "monitorroom: Twisteds folder found!")

		maid:give(folder.AncestryChanged:Connect(function()
			if not folder:IsDescendantOf(game) then
				API.Debug("warn", "monitorroom: Twisteds folder was destroyed. Restarting...")
				monitorroom()
			end
		end))

		API.Debug("print", "monitorroom: Waiting for floor...")
		repeat task.wait(0.1) until API.GetGameInfo("floorActive") == true
		API.Debug("print", "monitorroom: Floor is now active.")

		local children = folder:GetChildren()
		API.Debug("print", "monitorroom: Scanning " .. #children .. " existing children in Twisteds folder...")
		for _, twisted in ipairs(children) do
			monitortwisted(twisted)
		end

		maid:give(folder.ChildAdded:Connect(function(twisted)
			API.Debug("print", "monitorroom: ChildAdded event fired in Twisteds folder for Twisted: " .. twisted.Name)
			monitortwisted(twisted)
		end))
	end)
end

local function monitorcharacter(character)
	local hum = character:WaitForChild("Humanoid", 10)
	if not hum then return end

	local maid = tisha.new()
	local lasthealth = hum.Health

	maid:spawn(function()
		while task.wait(0.1) do
			if not character.Parent then break end
			local label, obj = getplayerattacker(character)
			if label then
				lasthazard[character] = { label = label, obj = obj, time = os.clock() }
			end
		end
	end)

	maid:give(hum.HealthChanged:Connect(function(health)
		local dropped = health < lasthealth
		lasthealth = health
		if not dropped then return end

		local seen = lasthazard[character]
		if seen and os.clock() - seen.time <= 1 then
			local existing = lasthits[character]
			if not (existing and existing.time and os.clock() - existing.time < 0.5) then
				lasthits[character] = { hazard = seen.label, time = os.clock() }
				API.Debug("succ", "Hazard hit: " .. seen.label .. " hit \"" .. character.Name .. "\"")
			end
		end
	end))

	maid:give(character.Destroying:Connect(function() maid:destroy() end))
end

if API.InRun then
	for _, p in ipairs(players:GetPlayers()) do
		if p.Character then task.spawn(monitorcharacter, p.Character) end
		mainmaid:give(p.CharacterAdded:Connect(monitorcharacter))
	end
	mainmaid:give(players.PlayerAdded:Connect(function(p)
		mainmaid:give(p.CharacterAdded:Connect(monitorcharacter))
	end))
end

function API.GetPlayerLastHitBy(player: Instance?, mapName: boolean?)
	API.Assert(API.InRun == true, ".GetPlayerLastHitBy: You can only use this function in a run.")

	player = player or me
	mapName = mapName or false

	API.Assert(player ~= nil and player:IsA("Player"), ".GetPlayerLastHitBy: Invalid \"player\" parameter. Make sure \"player\" is a Player.")
	API.Assert(mapName ~= nil and typeof(mapName) == "boolean", ".GetPlayerLastHitBy: Invalid \"mapName\" parameter. Make sure \"mapName\" is a boolean.")

	local character = player.Character
	local record = character and lasthits[character]
	if not record then return nil end

	if record.hazard then
		return record.hazard
	end

	if not record.twisted.Parent then return nil end
	return mapName and API.MapName(record.twisted.Name) or record.twisted
end --[[
example usage:

print("You were last hit by " .. API.GetPlayerLastHitBy(game.Players.LocalPlayer, true)) → "You were last hit by Twisted Boxten"

local thisguy = players.ThisGuy
print(thisguy.Name .. " was last hit by " .. API.GetPlayerLastHitBy(thisguy)) → "ThisGuy was last hit by CosmoMonster"
]]

function API.GetTwistedRarity(twisted: Instance? | string?)
	if twisted and typeof(twisted) == "Instance" then
		API.Assert(API.InRun == true, ".GetTwistedRarity: The \"twisted\" parameter must be a string since the player isn't in a run. (E.g.: \"BoxtenMonster\"")
	end

	API.Assert(twisted ~= nil and (typeof(twisted) == "Instance" or typeof(twisted) == "string"), ".GetTwistedRarity: Invalid \"twisted\" parameter. Make sure \"twisted\" exists and is an Instance or a string.")

	local twistedname = twisted.Name

	return API.TwistedRarities[twistedname] or "Unknown"
end --[[
example usage:

print(API.GetTwistedRarity(API.Get("twisteds").BoxtenMonster)) → "Common"
print(API.GetTwistedRarity("SproutMonster")) → "Main"
]]

function API.GetTwistedResearchFromPlayer(twisted: Instance? | string?, player: Instance?)
	if twisted and typeof(twisted) == "Instance" then
		API.Assert(API.InRun == true, ".GetTwistedResearchFromPlayer: The \"twisted\" parameter must be a string since the player isn't in a run. (E.g.: \"BoxtenMonster\"")
	end

	API.Assert(twisted ~= nil and (typeof(twisted) == "Instance" or typeof(twisted) == "string"), ".GetTwistedResearchFromPlayer: Invalid \"twisted\" parameter. Make sure \"twisted\" exists and is an Instance or a string.")

	player = player or me

	API.Assert(player ~= nil and player:IsA("Player"), ".GetTwistedResearchFromPlayer: Invalid \"player\" parameter. Make sure \"player\" is a Player.")

	local playerid = player.UserId
	if typeof(twisted) == "Instance" then
		twisted = twisted.Name
	end

	local researchfolder = replicatedstorage:FindFirstChild("PlayerData"):FindFirstChild(playerid):FindFirstChild("Research") or nil
	local research = researchfolder and researchfolder:FindFirstChild(twisted)

	return research and research.Value or 0
end --[[
example usage:

local boxtenresearch = API.GetTwistedResearchFromPlayer(API.Get("twisteds").BoxtenMonster)
print(boxtenresearch) → 100

local thisguy = players.ThisGuy
local cosmoresearch = API.GetTwistedResearchFromPlayer("CosmoMonster", thisguy)
print(thisguy.Name .. "'s research on Twisted Cosmo: " .. cosmoresearch .. "%") → "ThisGuy's research on Twisted Cosmo: 69%"
]]

-------------------------------------------------------------------------------------------------------------------------------

-- wiki things
local function bywiki(template)
	local encoded = "https://dandys-world-robloxhorror.fandom.com/api.php?action=parse&page=Template%3A" .. template .. "&prop=wikitext&format=json"

	local ok, response = pcall(request, {Url = encoded, Method = "GET"})
	if not ok or not response or not response.Body then return nil end

	local ok2, data = pcall(httpservice.JSONDecode, httpservice, response.Body)
	if not ok2 or not data or not data.parse then return nil end

	return data.parse.wikitext["*"]
end

function API.GetTwistedOfTheDay()
	local twistedoftheday = bywiki("TOTDName")

	if twistedoftheday then
		twistedoftheday = twistedoftheday:gsub("<noinclude>.-</noinclude>", "")
		twistedoftheday = twistedoftheday:gsub("%[%[Category:.-%]%]", "")
		return "Twisted " .. twistedoftheday:match("^%s*(.-)%s*$")
	end
end --[[
example usage:

print("The current Twisted of the day is " .. API.GetTwistedOfTheDay() .. ".") → "The current Twisted of the day is Twisted Boxten."
]]

function API.GetPlayableToonsCount()
	local toons = bywiki("ToonAmount")

	if toons then
		return toons:match("|(%d+)%}%}")
	end
end --[[
example usage:

print("There are currently " .. API.GetPlayableToonsCount() .. " playable Toons.") → "There are currently 40 playable toons."
]]

function API.GetTwistedsCount()
	local twisteds = bywiki("TwistedAmount")

	if twisteds then
		return twisteds:match("|(%d+)%}%}")
	end
end --[[
example usage:

print("There are currently " .. API.GetTwistedsCount() .. " Twisteds that have a chance of spawning on a floor.") → "There are currently 42 Twisteds that have a chance of spawning on a floor."
]]

-------------------------------------------------------------------------------------------------------------------------------

-- init
if API.InRun then
	task.spawn(function()
		API.UpdateGameRefs()

		API.RoomFolder.ChildAdded:Connect(API.UpdateGameRefs)
		API.RoomFolder.ChildRemoved:Connect(API.UpdateGameRefs)

		playergui:WaitForChild("HUD"):WaitForChild("Topbar"):WaitForChild("FloorStatus"):WaitForChild("FloorNumber"):GetPropertyChangedSignal("Text"):Connect(API.UpdateGameRefs)
	end)
end

API.Print("Dandy's World API Library loaded successfully.")

-------------------------------------------------------------------------------------------------------------------------------

getgenv()["Dandy's World API Library"] = API
return API

-------------------------------------------------------------------------------------------------------------------------------
