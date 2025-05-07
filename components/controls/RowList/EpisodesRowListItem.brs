sub init()

    m.theme = Globalget("theme")
    m.fonts = Globalget("Fonts")
    m.posterImage = m.top.findNode("posterImage")
    m.episodeDescriptionGroup = m.top.findNode("episodeDescription")
    m.episodeTitle = m.top.findNode("episodeTitle")
    m.episodesynopsis = m.top.findNode("episodesynopsis")
    m.episodeDuration = m.top.findNode("episodeDuration")

    ' m.backSelected = m.top.findNode("backSelected")

    m.top.lastFocusPercent = 0
    SetupFonts()

    changeFocus(0)
end sub

sub SetupFonts()
    m.episodeTitle.font = m.fonts.Nunitobold34
    m.episodesynopsis.font = m.fonts.NunitoRegular26
    m.episodeDuration.font = m.fonts.NunitoRegular20


end sub


sub OnContentChange()
    itemContent = m.top.itemContent

    if itemContent = invalid return

    durationText = "(" + StrI(itemContent.duration) + "m )"

    m.posterImage.uri = itemContent.poster_url
    m.episodeTitle.text = itemContent.title

    m.episodesynopsis.text = itemContent.synopsis
    m.episodeDuration.text = durationText
    ' Only create items on mount - do not set items again when focus changed

end sub


sub onFocusPercentChange()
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
        changeFocus(1)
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

function onKeyEvent(key as string, press as boolean) as boolean



end function