-- TEFECİ FRUİT | BF V1 - UI animations only
local Anim = {}
function Anim.Tween(object, duration, properties, style)
    local TweenService = game:GetService("TweenService")
    local tween = TweenService:Create(object,TweenInfo.new(duration or .2,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),properties)
    tween:Play()
    return tween
end
function Anim.Init(context) context.Anim = Anim end
return Anim
