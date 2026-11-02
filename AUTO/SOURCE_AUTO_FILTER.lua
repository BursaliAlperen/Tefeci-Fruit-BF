-- TEFECİ FRUİT | BF V1 - filters only
local Filter = {}
Filter.Enabled = {Legendary=true,Mythical=true}
function Filter.Accept(alert)
    if type(alert) ~= "table" then return false,"invalid alert" end
    local rarity = tostring(alert.rarity or ""):lower()
    if rarity ~= "legendary" and rarity ~= "mythical" then return false,"rarity not tracked" end
    if not Filter.Enabled[rarity:sub(1,1):upper()..rarity:sub(2)] then return false,"rarity disabled" end
    if tostring(alert.sea or ""):lower() ~= "first sea" then return false,"not First Sea" end
    return true
end
function Filter.Init(context) context.Filter = Filter end
return Filter
