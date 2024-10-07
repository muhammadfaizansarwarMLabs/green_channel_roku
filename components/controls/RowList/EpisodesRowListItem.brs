Sub init()
    m.theme = Globalget("theme")
    m.fonts = Globalget("Fonts")

    m.posterImage = m.top.findNode("posterImage")
    m.lTitle = m.top.findNode("lTitle")
    m.lSynopsis = m.top.findNode("lSynopsis")
    m.filmYearLabel = m.top.findNode("filmYearLabel")
    m.filmTimeLabel = m.top.findNode("filmTimeLabel")
    m.filmBulletLabel = m.top.findNode("filmBulletLabel")
    m.backSelected = m.top.findNode("backSelected")
    m.top.lastFocusPercent = 0
    SetupFonts()
    changeFocus(0)
end sub

sub SetupFonts()
    m.lTitle.color = m.theme.White
    m.lTitle.font = m.fonts.NunitoRegular26
    m.lSynopsis.color = m.theme.White
    m.lSynopsis.font = m.fonts.NunitoRegular26
    m.filmYearLabel.font = m.fonts.NunitoRegular26
    m.filmTimeLabel.font = m.fonts.NunitoRegular26
    m.filmBulletLabel.font = m.fonts.NunitoRegular26
end sub

Sub OnContentChange()
    itemContent = m.top.itemContent
    print "item content episodeRowListItem   >>>>>>>>>>>>", itemContent



    m.lTitle.text  = "XBeauty"
    m.lSynopsis.text = itemContent.synopsis
    'm.posterImage.uri = itemContent.poster_url
    m.posterImage.uri ="https://www.shutterstock.com/shutterstock/photos/705606457/display_1500/stock-photo-simple-american-girl-with-red-hair-with-a-beautiful-face-in-a-white-t-shirt-and-a-black-and-white-705606457.jpg"

    ' m.filmTimeLabel.text = itemContent.runtime.ToStr() +" min"
    m.filmYearLabel.text = itemContent.production_year
    if(itemContent.selectionStatus = 0)
        m.backSelected.visible = false
        m.filmYearLabel.color = m.theme.White
        m.filmTimeLabel.color = m.theme.White
        m.filmBulletLabel.color = m.theme.White
        m.lTitle.color = m.theme.White
    else if(itemContent.selectionStatus = 1)
        m.backSelected.visible = true
        m.filmYearLabel.color = "#000000"
        m.filmTimeLabel.color = "#000000"
        m.filmBulletLabel.color = "#000000"
        m.lTitle.color = "#000000"
    else
        m.backSelected.visible = false
        m.filmYearLabel.color = m.theme.White
        m.filmTimeLabel.color = m.theme.White
        m.filmBulletLabel.color = m.theme.White
        m.lTitle.color = m.theme.White
    end if

    m.lTitle.visible = true
    m.lSynopsis.visible = true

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
