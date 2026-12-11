function GM:StartMapVote( )
    local maps = {}

    for _, v in ipairs( file.Find("maps/*.bsp", "GAME") ) do
        if string.StartsWith( v, "eft_" ) or string.StartsWith( v, "xft_" ) then
            maps[ #maps + 1 ] = string.StripExtension( v )
        end
    end

    local list = {}
    for _, v in ipairs( maps ) do
        list[ #list + 1 ] = {
            name = v,
            material = ( "maps_icons/" .. v .. ".jpg" )
        }
    end

    local amount_vars = 6

    voting.Create( list, voting.GetRemoveList( "maps" ), amount_vars, 15, function( _, win )
        voting.AddRemove( "maps", math.min( amount_vars, #list ), win )

        timer.Simple( 3, function( )
            RunConsoleCommand( "changelevel", win )
        end )
    end )
end

function GM:StartGamemodeVote( )
    self.WinningGamemode = self.FolderName
    self:StartMapVote( )
end
