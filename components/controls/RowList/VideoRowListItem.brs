sub init()
    m.theme = Globalget("Theme")
    m.pVideoImageSmall = m.top.findNode("pVideoImageSmall")
    m.pVideoImageLarge = m.top.findNode("pVideoImageLarge")
    m.posterAltLabel = m.top.findNode("posterAltLabel")
end sub

sub ItemContent_Changed()
    itemcontent = m.top.itemContent
    if itemcontent <> invalid
        if itemcontent.isCarousel = true
            ' Show the large poster for carousel
            m.pVideoImageLarge.visible = true
            m.pVideoImageSmall.visible = false
            m.pVideoImageLarge.uri = itemcontent.poster_url
        else
            ' Show the small poster for non-carousel
            m.pVideoImageSmall.visible = true
            m.pVideoImageLarge.visible = false
            m.pVideoImageSmall.uri = itemcontent.poster_url
        end if
        ' m.posterAltLabel.text = itemcontent.title
        InitializeControlTexts()
    end if
end sub

sub InitializeControlTexts()
    SetupFonts()
    SetupColor()
end sub

sub SetupFonts()
    ' Your font setup logic here
end sub

sub SetupColor()
    m.posterAltLabel.color = m.theme.White
end sub

sub setSize(percent as float)
    if (m.slVideoTitle <> invalid)
        if (percent = 0)
            m.slVideoTitle.repeatCount = 0
        else if (percent = 1)
            m.slVideoTitle.repeatCount = -1
        end if
    end if
end sub

sub FocusPercent_Changed(event as dynamic)
    value = event.GetData()
    if ((m.top.rowListHasFocus and m.top.RowHasFocus) or m.top.gridHasFocus) then
        setSize(value)
    else
        setSize(0)
    end if
end sub

sub ItemHasFocus_Changed(event as dynamic)
    value = event.GetData()
    if (value) then
        SetSize(1)
    end if
end sub

sub RowHasFocus_Changed(event as dynamic)
    if (m.top.RowHasFocus and m.top.ItemHasFocus) then
        SetSize(1)
    else
        SetSize(0)
    end if
end sub

sub ParentHasFocus_Changed(event as dynamic)
    if (((m.top.RowListHasFocus and m.top.RowHasFocus) or m.top.GridHasFocus) and (m.top.ItemHasFocus or m.top.FocusPercent = 1)) then
        SetSize(1)
    else
        SetSize(0)
    end if
end sub