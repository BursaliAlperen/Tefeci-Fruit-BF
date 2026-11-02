-- TEFECİ FRUİT | BF V1 - sound only
local Sound = {}
function Sound.Play(parent, soundId, volume)
    if not parent or not soundId then return nil end
    local sound = Instance.new("Sound")
    sound.SoundId = tostring(soundId)
    sound.Volume = volume or .5
    sound.Parent = parent
    sound:Play()
    sound.Ended:Connect(function() sound:Destroy() end)
    return sound
end
function Sound.Init(context) context.Sound = Sound end
return Sound
