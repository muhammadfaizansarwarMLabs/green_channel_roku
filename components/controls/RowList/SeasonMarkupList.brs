sub init()
    m.InitConfigs = GlobalGet("InitConfigs")
    SetupConfiguration()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")
    m.top.observeField("focusedChild", "OnFocusedChildChanged")
    ' m.top.observeField("rowItemFocused", "OnRowItemFocusChanged")
    m.lastSelectionStatus = 0

    SetupColor()
    m.top.setFocus(true)
    m.top.setFocus(false)
end sub

sub SetupConfiguration()
    m.top.id = "rlSeason"
    m.top.itemComponentName = "SeasonRowListItem"
    m.top.focusBitmapUri = "pkg:/images/focus_grid_light.9.png"
    m.top.drawFocusFeedback = true

end sub

sub SetupColor()
    m.top.focusBitmapBlendColor = m.theme.PrimaryAccentColor
end sub

function OnRowListSeasonDataReceived()

    seasonData = m.top.seasonContent
    all_content = createObject("roSGNode", "ContentNode")

    m.top.itemSize = "[200, 70]"
    m.top.rowItemSize = "[[190, 60]]"
    m.top.rowHeights = "[70]"
    m.top.itemComponentName = "SeasonRowListItem"
    m.top.focusXOffset = "[10]"
    m.top.rowItemSpacing = "[[40, 0]]"
    m.top.itemSpacing = "[0, 40]"
    m.top.translation = "[50,200]"
    firstTime = true
    for each item in seasonData
        SeasonItemData = CreateObject("roSGNode", "SeasonItemData")
        SeasonItemData.seasonName = "Season " + item.toStr()
        SeasonItemData.isFilm = false

        if(firstTime = true)
            SeasonItemData.isSelected = true
            firstTime = false
        else
            SeasonItemData.isSelected = false
        end if
        all_content.appendChild(SeasonItemData)
    end for
    m.top.content = all_content


end function


sub OnFocusedChildChanged()
    if m.top.hasFocus()
        print "MarkupList has focus, enabling focus feedback"
        m.top.drawFocusFeedback = true ' Enable focus feedback
    else
        print "MarkupList lost focus, disabling focus feedback"
        m.top.drawFocusFeedback = false ' Disable focus feedback
    end if
end sub
