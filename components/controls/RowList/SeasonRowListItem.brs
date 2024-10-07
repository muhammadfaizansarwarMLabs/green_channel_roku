Sub init()
    m.theme = Globalget("theme")
    m.fonts = Globalget("Fonts")

    m.iconSelected = m.top.findNode("iconSelected")
    m.iconSelected.blendColor = m.theme.PrimaryAccentColor
    m.iconSelected.opacity = "0.5"
    m.lTitle = m.top.findNode("lTitle")
    m.top.lastFocusPercent = 0
    SetupFonts()
    changeFocus(0)
end sub

sub SetupFonts()
    m.lTitle.color = m.theme.White
    m.lTitle.font = m.fonts.Nunitobold30
end sub

Sub OnContentChange()
    itemContent = m.top.itemContent
    print "what is here in SeasonRowListItem.... 21 >>>>><>>>>>>>>>>",itemContent
    m.lTitle.text  = itemContent.seasonName


    if (itemContent.isselected = true)
        m.iconSelected.visible = false
        m.lTitle.color = m.theme.PrimaryAccentColor
    else
        m.iconSelected.visible = false
        m.lTitle.color = m.theme.White
    end if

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
