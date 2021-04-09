Sub init()
    m.theme = Globalget("theme")
    m.fonts = Globalget("Fonts")

    m.posterImage = m.top.findNode("posterImage")
    m.lTitle = m.top.findNode("lTitle")
    m.filmYearLabel = m.top.findNode("filmYearLabel")
    m.filmTimeLabel = m.top.findNode("filmTimeLabel")
    m.filmBulletLabel = m.top.findNode("filmBulletLabel")
    m.top.lastFocusPercent = 0
    SetupFonts()
    changeFocus(0)
end sub

sub SetupFonts()
    m.lTitle.color = m.theme.White
    m.lTitle.font = m.fonts.NunitoRegular26
    m.filmYearLabel.font = m.fonts.NunitoRegular26
    m.filmTimeLabel.font = m.fonts.NunitoRegular26
    m.filmBulletLabel.font = m.fonts.NunitoRegular26
end sub

Sub OnContentChange()
    itemContent = m.top.itemContent
    m.lTitle.text  = itemContent.synopsis
    m.posterImage.uri = itemContent.poster_url
    m.filmTimeLabel.text = itemContent.duration.ToStr() +" min"
    m.filmYearLabel.text = itemContent.production_year

    m.lTitle.visible = true
end sub

Sub onFocusPercentChange()
    focusPercent = m.top.focusPercent
    if m.top.gridHasFocus
        changeFocus(focusPercent)
    end if
end sub

sub changeFocus(focusPercent)

end sub

sub FocusPercent_Changed(event as dynamic)
    value = event.GetData()
    if (m.top.gridHasFocus) then
        changeFocus(value)
    else
        changeFocus(0)
    end if
end sub

sub ItemHasFocus_Changed(event as dynamic)
    value = event.GetData()
    if (value) then
        changeFocus(1)
    end if
end sub

sub ParentHasFocus_Changed(event as dynamic)
    if (m.top.GridHasFocus and (m.top.ItemHasFocus or m.top.FocusPercent = 1)) then
        changeFocus(1)
    else
        changeFocus(0)
    end if
end sub

function onKeyEvent(key as String, press as Boolean)
end function
