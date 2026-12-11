---@class frontfire.voting
local voting = voting

local Entity = FindMetaTable( "Entity" )
local GetNW2String = Entity.GetNW2String
local GetNW2Float = Entity.GetNW2Float
local SetNW2String = Entity.SetNW2String
local SetNW2Float = Entity.SetNW2Float
local table = table

local function removeForTable( variants, remove )
    for k, v in ipairs( variants ) do
        if remove[ v.name ] then
            table.remove( variants, k )
            removeForTable( variants, remove )
            break
        end
    end
end

local function removeVariants( variants, remove_variants )
    local remove = { }
    for _, v in ipairs( remove_variants ) do
        remove[ v ] = true
    end

    removeForTable( variants, remove )
end

--- [SERVER]
---
--- start voting
---
---@param variants table
---@param remove_variants? table remove variants
---@param limit? integer how many variants to add
---@param time? integer time to voting
---@param callback? function function on end voting (data, win, votes)
function voting.Create( variants, remove_variants, limit, time, callback )
    time = time or 15

    variants = table.Copy( variants )
    table.Shuffle( variants )

    if remove_variants and not table.IsEmpty( remove_variants ) then
        removeVariants( variants, remove_variants )
    end

    local tbl = { }
    for i = 1, math.min( limit, #variants ) do
        tbl[ i ] = variants[ i ]
    end

    local map = { }
    for _, v in ipairs( tbl ) do
        map[ v.name ] = true
    end

    local data = {
        list = tbl,
        map = map,
        callback = callback,
        time = time,
    }

    voting.data = data

    net.Start( "frontfire.voting.send" )
    net.WriteTable({
        list = tbl
    })
    net.Broadcast( )

    for _, v in player.Iterator( ) do
        SetNW2String( v, "frontfire.voting", "" )
    end

    SetGlobal2Float( "frontfire.voting.time", CurTime() + time )

    timer.Create( "frontfire.voting", time, 1, function( )
        local votes = { }

        local random

        for _, v in RandomPairs( data.list ) do
            votes[ v.name ] = 0

            if not random then
                random = v.name
            end
        end

        for _, v in player.Iterator( ) do
            local str = GetNW2String( v, "frontfire.vote", "" )

            if string.byte( str, 1, 1 ) ~= nil then
                if votes[ str ] then
                    votes[ str ] = votes[ str ] + 1
                end
            end
        end

        local win = table.GetWinningKey( votes )

        if not win then
            win = random
        end

        if not win then
            ErrorNoHalt( "frontfire.voting no win value!" )
            return
        end

        if data.callback then
            data.callback( data, win, votes )
        end

        for _, v in player.Iterator( ) do
            SetNW2String( v, "frontfire.voting", "" )
        end

        net.Start( "frontfire.voting.end" )
        net.WriteString( win )
        net.Broadcast( )

        voting.data = nil
    end )

    return data
end

file.CreateDir("ffvoting")

function voting.AddRemove( name, max, value )
    local path = "ffvoting/" .. name .. ".json"
    local data = util.JSONToTable( file.Read( path, "DATA" ) or "[]" ) or {}

    data[ #data + 1 ] = value

    if #data >= max then
        table.remove( data, 1 )
    end

    file.Write( path, util.TableToJSON( data, true ) )
end

function voting.GetRemoveList( name )
    return util.JSONToTable( file.Read( "ffvoting/" .. name .. ".json", "DATA" ) or "[]" ) or {}
end

util.AddNetworkString( "frontfire.voting.send" )
util.AddNetworkString( "frontfire.voting.vote" )
util.AddNetworkString( "frontfire.voting.end" )

net.Receive( "frontfire.voting.vote", function( len, ply )
    if len > 255 then
        return
    end

    local ct = CurTime()

    if ct < GetNW2Float( ply, "frontfire.voting.next_vote", 0 ) then
        return
    end

    local data = voting.data

    if not data then
        return
    end

    local vote = net.ReadString()

    if not data.map[ vote ] then
        return
    end

    local old_vote = GetNW2String( ply, "frontfire.vote", "" )

    if old_vote == vote then
        return
    end

    SetNW2Float( ply, "frontfire.voting.next_vote", ct + 0.5 )

    SetNW2String( ply, "frontfire.vote", vote )
end )
