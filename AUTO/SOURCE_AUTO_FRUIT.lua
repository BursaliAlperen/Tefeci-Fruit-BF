-- TEFECİ FRUİT | BF V1 - fruit alert validation only
local Fruit = {}
local function isJobId(id)
    return type(id)=="string" and #id==36 and id:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")~=nil
end
function Fruit.Validate(alert, filter)
    if type(alert)~="table" then return false,"invalid payload" end
    if not alert.fruit or not alert.rarity or not alert.sea then return false,"missing fields" end
    if not isJobId(alert.job_id) then return false,"invalid full JobId" end
    if os.time()-(tonumber(alert.spawned_at) or 0)>1200 then return false,"stale alert" end
    if filter then return filter.Accept(alert) end
    return true
end
function Fruit.Init(context) context.Fruit = Fruit end
return Fruit
