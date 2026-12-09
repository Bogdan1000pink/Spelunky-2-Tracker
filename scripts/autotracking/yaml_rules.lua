
ScriptHost:LoadScript("scripts/autotracking/item_mapping.lua")
ScriptHost:LoadScript("scripts/autotracking/location_mapping.lua")

--- I WROTE THIS :DDDDDD
local function apply_locked_items(slot_data)
    local allItems = {}
    local boolItems = {}
    for _, value in pairs(slot_data["lockedItems"]) do
        table.insert(allItems, #allItems + 1, value)
        boolItems[value] = true
    end
    for key, item in pairs(ITEM_MAPPING) do
        if not boolItems[key] then
            local lockedItems = ITEM_MAPPING[key]
            if lockedItems and string.sub(lockedItems[1], 1, 1) == "R" then
                local finalItems = Tracker:FindObjectForCode(lockedItems[1])
                finalItems.Active = true
            end
        end
    end
    print("All unlocked items have been highlighted")
end

local function apply_starting_character(slot_data)
    for _, character in pairs(slot_data["startingCharacters"]) do
        local unlockedCharacter = ITEM_MAPPING[character]
        if unlockedCharacter then
            local startCharacter = Tracker:FindObjectForCode(unlockedCharacter[1])
            startCharacter.Active = true
        end
    end
    print("Highlighted starting characters")
end

local function apply_hard_locations(slot_data)
    local allLocations = {}
    local reverseLocations = {}
    if #allLocations > 0 then
        allLocations = {}
        reverseLocations = {}
    end
    for _, value in pairs(Archipelago.MissingLocations) do
        table.insert(allLocations, #allLocations + 1, value)
        reverseLocations[value] = true
    end
    for _, value in pairs(Archipelago.CheckedLocations) do
        table.insert(allLocations, #allLocations + 1, value)
        reverseLocations[value] = true
    end
    raw_value = slot_data["includeHardLocations"]
    if raw_value then
        print("Hard locations are enabled")
    else
        print("Hard locations are disabled")
    end
    for key, location in pairs(LOCATION_MAPPING) do
        if not reverseLocations[key] then
            local mis_loc = LOCATION_MAPPING[key]
            if mis_loc then
                local thing = Tracker:FindObjectForCode(mis_loc[1])
                thing.AvailableChestCount = 0
            end
        end
    end
end

local function apply_progressive_worlds_rule(slot_data)
    raw_value = slot_data["progressiveWorlds"]
    if raw_value then
        print("Progressive worlds is enabled")
    else
        local prog_worlds = "cosmic_ocean"
        local obj = Tracker:FindObjectForCode(prog_worlds)
        obj.CurrentStage = 7
        print("Progressive worlds is disabled")
    end
end

local function apply_end_goal_set(slot_data)
    raw_value = slot_data["goal"]
    local end_goal = {
       [0] = "easy",
       [1] = "hard",
       [2] = "cosmic"
    }
    local selection = tonumber(raw_value)
    local goal = end_goal[selection]
    print("Setting End Goal item to", goal)
    local obj = Tracker:FindObjectForCode(goal)
    obj.CurrentStage = selection
    return goal
end

function apply_yaml_settings(slot_data)
    apply_locked_items(slot_data)
    apply_starting_character(slot_data)
    apply_hard_locations(slot_data)
    apply_progressive_worlds_rule(slot_data)
    apply_end_goal_set(slot_data)
end