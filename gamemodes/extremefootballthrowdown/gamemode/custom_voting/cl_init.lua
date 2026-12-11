---@class frontfire.voting
local voting = voting
local rndx = rndx

local GetPlayer = _G.Player
-- local GetNW2String = Player.GetNW2String

surface.CreateFont( "frontfire.voting.name", {
    font = "Arial",
    size =  math.floor( ScrH() * 0.023 ),
    extended = true,
    weight = 800,
    blursize = 0,
    antialias = true,
    underline = false,
    italic = false,
    strikeout = false,
    symbol = false,
    rotary = false,
    shadow = true,
    additive = false,
    outline = false,
})

surface.CreateFont( "frontfire.voting.votes", {
    font = "Arial",
    size = math.floor( ScrH() * 0.023 ),
    extended = true,
    weight = 300,
    blursize = 0,
    antialias = true,
    underline = false,
    italic = false,
    strikeout = false,
    symbol = false,
    rotary = false,
    shadow = true,
    additive = false,
    outline = false,
})

surface.CreateFont( "frontfire.voting.timeleft", {
    font = "Arial",
    size = math.floor( ScrH() * 0.04 ),
    extended = true,
    weight = 800,
    blursize = 0,
    antialias = true,
    underline = false,
    italic = false,
    strikeout = false,
    symbol = false,
    rotary = false,
    shadow = false,
    additive = false,
    outline = false,
})

local votes_button = { }

local function vote( self )
    net.Start( "frontfire.voting.vote" )
    net.WriteString( self.value.name )
    net.SendToServer( )

    surface.PlaySound( "ui/click_ui04.mp3" )
end

local color_button_line = Color( 0, 0, 0, 255 )
local color_green = Color( 0, 200, 0, 255 )
local color_blue = Color( 76, 224, 230 )
local function paintButton( self, w, h )
    local line_size = math.floor( h * 0.18 )

    if self.material then
        surface.SetDrawColor( color_white.r, color_white.g, color_white.b, color_white.a )
        surface.SetMaterial( self.material )
        surface.DrawTexturedRect( 0, 0, w, h )
    end

    surface.SetDrawColor( color_button_line.r, color_button_line.g, color_button_line.b, color_button_line.a )
    surface.DrawRect( 0, h - line_size, w, line_size )

    draw.SimpleText( string.upper( self.value.printName or self.value.name ), "frontfire.voting.name", w * 0.5, h - ( line_size * 0.5 ), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

    if voting.localVoted == self.value.name then
        rndx.DrawOutlined( 0, 0, 0, w, h, color_blue, 5 )
    end

    if self.win then
        rndx.DrawOutlined( 0, 0, 0, w, h, color_green, 5 )
    end

    draw.SimpleText( "Votes: " .. self.votes_count, "frontfire.voting.votes", w - 10, h * 0.01, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
end

local function paintBackground( self, w, h )
    -- draw.DefaultBlur( 0, 0, w, h )
    surface.SetDrawColor( 0, 0, 0, 235 )
    surface.DrawRect( 0, 0, w, h )

    draw.SimpleText( "TIME LEFT: " .. math.max( math.floor( GetGlobal2Float( "frontfire.voting.time", 0 ) - CurTime( ) ), 0 ), "frontfire.voting.timeleft", w * 0.5, h * 0.02, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
end

local w = 1920
local h = 1080

local scales = { }
scales.icon_w = 490 / w
scales.icon_h = 293 / h
scales.indent = 35 / h

local function addAvatar( self, userid )
    if not self.avatars[ userid ] then
        local ply = GetPlayer( userid )

        local size = 24

        if IsValid( ply ) and not ply:IsBot( ) then
            local avatar = self.layout:Add( "AvatarImage" )
            avatar:SetSteamID( ply:SteamID64( ), 64 )
            avatar:SetSize( size, size )
            avatar:SetPos( 5, 5 )
            avatar:SetMouseInputEnabled( false )

            self.avatars[ userid ] = avatar
        end
    end

    self.votes_count = table.Count( self.avatars )
end

local function removeAvatar( self, userid )
    local avatar = self.avatars[ userid ]

    if IsValid( avatar ) then
        avatar:Remove( )
    end
    self.avatars[ userid ] = nil

    self.votes_count = table.Count( self.avatars )
end

function voting.CreateGUI( )
    gui.EnableScreenClicker( true )

    if IsValid( GUI_VOTING ) then
        GUI_VOTING:Remove()
    end

    local win = vgui.Create( "EditablePanel" )

    GUI_VOTING = win

    local size_w, size_h = ScrW( ), ScrH( )

    win:SetSize( size_w, size_h )
    win.Paint = paintBackground

    local panel_variants = vgui.Create( "Panel", win )

    local icon_size_w, icon_size_h = math.floor( size_w * scales.icon_w ), math.floor( size_h * scales.icon_h )

    local indent = math.floor( size_h * scales.indent )

    panel_variants:SetTall( icon_size_h )

    local x = indent
    local y = indent
    local size_panel_variants_w = indent + icon_size_w
    local size_panel_variants_h = icon_size_h
    local c = 0
    local is_add_wide = true

    for _, v in ipairs( voting.data.list ) do
        panel_variants:SetWide( size_panel_variants_w + indent )
        panel_variants:SetTall( size_panel_variants_h + indent )

        ---@class Button
        local button = vgui.Create( "DButton", panel_variants )
        button:SetSize( icon_size_w, icon_size_h )
        button:DockPadding( 10, 10, 10, 10 )
        button:SetX( x )
        button:SetText( "" )
        button:SetY( y )
        button.value = v
        button.DoClick = vote
        button.votes = { }

        button.layout = vgui.Create( "DIconLayout", button )
        button.layout:Dock( FILL )
        button.layout:SetMouseInputEnabled( false )

        button.layout:SetSpaceX( 5 )
        button.layout:SetSpaceY( 5 )

        button.avatars = { }
        button.votes_count = 0
        button.AddAvatar = addAvatar
        button.RemoveAvatar = removeAvatar

        if v.material then
            button.material = Material( v.material, "smooth noclamp" )
        end
        button.Paint = paintButton

        votes_button[ v.name ] = button

        x = x + icon_size_w + indent

        c = c + 1

        if c >= 3 then
            c = 0

            y = y + icon_size_h + indent
            x = indent
            size_panel_variants_h = size_panel_variants_h + icon_size_h + ( indent * 2 )

            is_add_wide = false
        end

        if is_add_wide then
            size_panel_variants_w = size_panel_variants_w + icon_size_w + indent
        end
    end

    panel_variants:Center( )
end

-- basicDerma.StorageRemove( "voting" )
-- voting.CreateGUI( )

net.Receive( "frontfire.voting.send", function( )
    voting.data = net.ReadTable( )

    voting.localVoted = nil

    table.Empty( votes_button )

    voting.CreateGUI( )
end )

net.Receive( "frontfire.voting.end", function( )
    local win = net.ReadString( )

    local button = votes_button[ win ]

    if not IsValid( button ) then
        return
    end

    button.win = true

    voting.localVoted = nil
end )

hook.Add( "EntityNetworkedVarChanged", "voting", function( ent, name, old, new )
    if name ~= "frontfire.vote" then
        return
    end

    if old == new then
        return
    end

    local userID = ent:UserID( )

    if LocalPlayer( ) == ent then
        voting.localVoted = new
    end

    local button = votes_button[ new ]

    for _, v in pairs( votes_button ) do
        if IsValid( v ) then
            v:RemoveAvatar( userID )
        end
    end

    if IsValid( button ) then
        button:AddAvatar( userID )
    end
end)

hook.Add( "EntityNetworkedVarChanged", "voting", function( ent, name, old, new )
    if name ~= "frontfire.vote" then
        return
    end

    if old == new then
        return
    end

    local userID = ent:UserID( )

    if LocalPlayer( ) == ent then
        voting.localVoted = new
    end

    local button = votes_button[ new ]

    for _, v in pairs( votes_button ) do
        if IsValid( v ) then
            v:RemoveAvatar( userID )
        end
    end

    if IsValid( button ) then
        button:AddAvatar( userID )
    end
end)

hook.Add( "Think", "voting", function()
    local win = GUI_VOTING

    if IsValid( win ) and win:IsVisible() then
        if not vgui.CursorVisible() then
            gui.EnableScreenClicker( true )
        end
    end
end)

gameevent.Listen( "player_disconnect" )
hook.Add( "player_disconnect", "remove_votes", function( data )
    local userID = data.userid
    for _, v in pairs( votes_button ) do
        if IsValid( v ) then
            v:RemoveAvatar( userID )
        end
    end
end )
