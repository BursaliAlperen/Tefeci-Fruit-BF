-- TEFECİ FRUİT | BF V1 - read-only Discord bridge client
local Feed = {}
Feed.Url = ""
Feed.Token = ""
function Feed.SetEndpoint(url, token)
    Feed.Url,Feed.Token = tostring(url or ""),tostring(token or "")
end
function Feed.Fetch()
    if Feed.Url=="" or Feed.Token=="" then return nil,"feed endpoint not configured" end
    local request = (syn and syn.request) or http_request or request
    if type(request)~="function" then return nil,"HTTP request API unavailable" end
    local ok,response = pcall(request,{
        Url=Feed.Url,
        Method="GET",
        Headers={
            ["Accept"]="application/json",
            ["Authorization"]="Bearer "..Feed.Token
        }
    })
    if not ok or not response or tonumber(response.StatusCode or response.Status or 0)~=200 then
        return nil,"feed request failed"
    end
    local decodedOk,data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(response.Body)
    end)
    if not decodedOk or type(data)~="table" then return nil,"invalid JSON feed" end
    return data.alert
end
function Feed.Init(context) context.Feed = Feed end
return Feed
