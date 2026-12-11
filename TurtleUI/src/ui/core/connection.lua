return function(Ctx)
    local library    = Ctx.Library
    local Connection = {}

    function Connection.safeConnect(signal, callback)
        if typeof(signal) ~= "RBXScriptSignal" then return nil end
        if type(callback) ~= "function" then return nil end
        local ok, conn = pcall(signal.Connect, signal, callback)
        if ok and conn then
            table.insert(library.Connections, conn)
            return conn
        end
        return nil
    end

    function Connection.giveSignal(conn)
        if typeof(conn) == "RBXScriptConnection" then
            table.insert(library.Connections, conn)
            return conn
        end
        return nil
    end

    Ctx.Connection  = Connection
    Ctx.SafeConnect = Connection.safeConnect  -- shortcut kalau perlu
    Ctx.GiveSignal  = Connection.giveSignal
end