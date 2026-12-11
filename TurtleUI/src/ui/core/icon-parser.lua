return function(Ctx)
    local Parser = {}

    local function parseUniversalIcon(raw)
        if not raw then return nil end

        local result = {
            Image      = "",
            RectSize   = Vector2.zero,
            RectOffset = Vector2.zero,
        }

        if type(raw) == "number" then
            result.Image = "rbxassetid://" .. raw
            return result
        end

        if type(raw) == "string" then
            if string.sub(raw, 1, 13) == "rbxassetid://" or string.find(raw, "://") then
                result.Image = raw
                return result
            elseif tonumber(raw) then
                result.Image = "rbxassetid://" .. raw
                return result
            end
        end

        if type(raw) == "table" then
            local img = raw.Image or raw.image or raw.id or raw.Id or raw.Asset
                     or raw.asset or raw.url or raw[1]
            if type(img) == "number" then
                result.Image = "rbxassetid://" .. img
            elseif type(img) == "string" then
                result.Image = (string.sub(img, 1, 13) == "rbxassetid://" or string.find(img, "://"))
                               and img or ("rbxassetid://" .. img)
            end

            local size = raw.ImageRectSize or raw.imageRectSize or raw.Size or raw.size or raw[2]
            if typeof(size) == "Vector2" then
                result.RectSize = size
            elseif type(size) == "table" then
                result.RectSize = Vector2.new(size[1] or size.X or size.x or 0,
                                              size[2] or size.Y or size.y or 0)
            end

            local offset = raw.ImageRectOffset or raw.imageRectOffset or raw.Offset or raw.offset or raw[3]
            if typeof(offset) == "Vector2" then
                result.RectOffset = offset
            elseif type(offset) == "table" then
                result.RectOffset = Vector2.new(offset[1] or offset.X or offset.x or 0,
                                                offset[2] or offset.Y or offset.y or 0)
            end

            return (result.Image ~= "") and result or nil
        end

        return nil
    end

    function Parser.getData(input)
        if not input then return nil end

        local directParsed = parseUniversalIcon(input)
        if directParsed then return directParsed end

        if type(input) ~= "string" or input == "" then return nil end

        local packName, iconName = string.match(input, "^(%w+):(.+)$")
        if not packName then
            packName = "lucide"
            iconName = input
        end

        packName = string.lower(packName)
        iconName = string.match(string.lower(iconName), "^%s*(.*)%s*$")

        local selectedPack = Ctx.IconPacks[packName]
        if not selectedPack then return nil end

        local sizedIcons = selectedPack["48px"] or selectedPack["24px"] or selectedPack
        local rawIcon    = sizedIcons[iconName]

        if not rawIcon and type(selectedPack.Get) == "function" then
            rawIcon = selectedPack:Get(iconName)
        end

        return parseUniversalIcon(rawIcon)
    end

    function Parser.apply(imageInstance, iconInput)
        local data = Parser.getData(iconInput)
        if not data then
            imageInstance.Image = ""
            return
        end
        imageInstance.Image           = data.Image
        imageInstance.ImageRectSize   = data.RectSize
        imageInstance.ImageRectOffset = data.RectOffset
    end

    Ctx.IconParser = Parser

    -- Extend Ctx.Icons (dari icons.lua) supaya pemanggil cuma ingat satu namespace
    Ctx.Icons.parse   = parseUniversalIcon
    Ctx.Icons.getData = Parser.getData
    Ctx.Icons.apply   = Parser.apply
end