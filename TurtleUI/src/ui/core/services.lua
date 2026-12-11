return function(Ctx)
    local Players = game:GetService("Players")

    Ctx.Services = {
        TweenService      = game:GetService("TweenService"),
        UserInputService  = game:GetService("UserInputService"),
        Players           = Players,
        RunService        = game:GetService("RunService"),
        HttpService       = game:GetService("HttpService"),
        RbxAnalyticsService = game:GetService("RbxAnalyticsService"),
        GuiService        = game:GetService("GuiService"),
    }

    Ctx.Player    = Players.LocalPlayer
    Ctx.Mouse     = Ctx.Player:GetMouse()
    Ctx.Stepped   = Ctx.Services.RunService.Stepped
end