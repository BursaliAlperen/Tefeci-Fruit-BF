-- TEFECİ FRUİT | BF V1 - local storage tracker only
-- Does not call Roblox remotes or alter the player's inventory.
local Storage = {Items={}}
function Storage.Add(fruit, confirmed)
    if confirmed~=true or type(fruit)~="string" or fruit=="" then return false,"manual confirmation required" end
    table.insert(Storage.Items,{fruit=fruit,added_at=os.time()})
    return true
end
function Storage.List() return Storage.Items end
function Storage.Init(context) context.Storage = Storage end
return Storage
