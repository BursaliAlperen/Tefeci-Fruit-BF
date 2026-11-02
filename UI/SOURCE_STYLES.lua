-- TEFECİ FRUİT | BF V1 - styles only
local Styles = {}
Styles.Themes = {
    Pink = {Background="rbxassetid://1367762188", Accent=Color3.fromRGB(226,112,255)},
    Halloween = {Background="rbxassetid://84734368934173", Accent=Color3.fromRGB(255,137,75)},
    Snow = {Background="rbxassetid://7225303800", Accent=Color3.fromRGB(112,190,255)},
}
Styles.NotificationImage = "rbxassetid://6368131849"
Styles.Colors = {
    Background=Color3.fromRGB(9,10,16), Panel=Color3.fromRGB(20,22,33),
    Card=Color3.fromRGB(29,31,46), Text=Color3.fromRGB(245,242,255),
    Muted=Color3.fromRGB(153,151,174), Success=Color3.fromRGB(105,225,165),
    Error=Color3.fromRGB(255,112,130)
}
function Styles.Init(context) context.Styles = Styles end
return Styles
