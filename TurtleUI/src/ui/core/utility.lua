return function(Ctx)
    local Utility = {}

    function Utility.Lerp(a, b, c)
        return a + ((b - a) * c)
    end

    function Utility.randomNameString()
        local length = math.random(40, 80)
        local array = {}
        for i = 1, length do
            array[i] = string.char(math.random(1, 255))
        end
        return table.concat(array)
    end

    Ctx.Utility = Utility
end