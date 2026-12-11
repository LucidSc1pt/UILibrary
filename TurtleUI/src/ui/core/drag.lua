return function(Ctx)
    local Drag = {}
    local uis = Ctx.Services.UserInputService

    function Drag.make(dragPoint, main)
        main = main or dragPoint
        if typeof(dragPoint) ~= "Instance" or typeof(main) ~= "Instance" then return end

        local dragging  = false
        local dragInput = nil
        local mousePos  = nil
        local framePos  = nil

        Ctx.SafeConnect(dragPoint.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
               or input.UserInputType == Enum.UserInputType.Touch then
                if dragging and Ctx.activeInteraction ~= nil then return end

                dragging  = true
                mousePos  = input.Position
                framePos  = main.Position
                dragInput = input

                local changedConn
                changedConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging  = false
                        dragInput = nil
                        if changedConn then changedConn:Disconnect() end
                    end
                end)
            end
        end)

        Ctx.SafeConnect(dragPoint.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
               or input.UserInputType == Enum.UserInputType.Touch then
                if not dragging then dragInput = input end
            end
        end)

        Ctx.SafeConnect(uis.InputChanged, function(input)
            if dragging and Ctx.activeInteraction == nil and input == dragInput then
                local delta = input.Position - mousePos
                main.Position = UDim2.new(
                    framePos.X.Scale,
                    framePos.X.Offset + delta.X,
                    framePos.Y.Scale,
                    framePos.Y.Offset + delta.Y
                )
            end
        end)

        Ctx.SafeConnect(main.AncestryChanged, function(_, parent)
            if not parent then dragging = false end
        end)
    end

    Ctx.Drag = Drag
end