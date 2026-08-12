local players = game:GetService("Players")
local registered = {}

-- Better, built-in way to check if a model belongs to a real player
local function is_player(model)
    return players:GetPlayerFromCharacter(model) ~= nil
end

local function register_npc(model)
    -- Use the model instance itself as the dictionary key
    if registered[model] then return end
    if not model:FindFirstChild("HumanoidRootPart") then return end
    if is_player(model) then return end
    
    -- Register and save to our dictionary
    registered[model] = RegisterModel({
        entry = model,
        ShouldDraw = function(m)
            -- Only draw if the model still exists in the game
            return m ~= nil and m.Parent ~= nil
        end,
        GetDisplayName = function(m)
            return m.Name
        end,
        GetHealth = function(m)
            local hum = m:FindFirstChildOfClass("Humanoid")
            return hum and hum.Health or 100
        end,
        GetMaxHealth = function(m)
            local hum = m:FindFirstChildOfClass("Humanoid")
            return hum and hum.MaxHealth or 100
        end,
        GetTool = function(m)
            local tool = m:FindFirstChildOfClass("Tool")
            return tool and tool.Name or "None"
        end,
    })
    
    print("Registered: " .. model.Name)
end

-- Run in a separate thread so it doesn't yield other scripts
task.spawn(function()
    while true do
        -- 1. Safely locate the NPCs folder every loop in case it gets re-loaded or moved
        local npc_folder = nil
        if workspace:FindFirstChild("NPCs") then
            npc_folder = workspace.NPCs
        else
            for _, v in workspace:GetChildren() do
                if v:FindFirstChild("NPCs") then
                    npc_folder = v.NPCs
                    break
                end
            end
        end

        -- 2. If we found the folder, look for NPCs
        if npc_folder then
            for _, npc in npc_folder:GetChildren() do
                if npc:IsA("Model") and npc:FindFirstChildOfClass("Humanoid") then
                    register_npc(npc)
                end
            end
        end
        
        -- 3. Garbage Collection: Remove deleted/dead NPCs from the 'registered' table
        for model, _ in pairs(registered) do
            if not model or not model.Parent then
                registered[model] = nil
            end
        end

        -- Modern equivalent to wait()
        task.wait(2)
    end
end)
