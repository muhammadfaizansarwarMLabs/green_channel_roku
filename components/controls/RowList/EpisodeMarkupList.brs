sub init()
    m.InitConfigs = GlobalGet("InitConfigs")
    SetupConfiguration()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")
    m.top.observeField("focusedChild", "OnFocusedChildChanged")
    m.top.observeField("rowItemFocused", "OnRowItemFocusChanged")
    m.lastSelectionStatus = 0

    SetupColor()
    m.top.setFocus(true)
    m.top.setFocus(false)
end sub

sub SetupConfiguration()
    m.top.id = "rlEpisode"
    m.top.itemComponentName = "EpisodesRowListItem"
    m.top.focusBitmapUri = "pkg:/images/focus_grid_light.9.png"
    m.top.drawFocusFeedback = true

end sub

sub SetupColor()
    m.top.focusBitmapBlendColor = m.theme.PrimaryAccentColor
end sub



sub onEpisodeItemsUpdated()
    episodesItemData = m.top.episodesContent

    all_content = createObject("roSGNode", "ContentNode")
    m.top.itemSize = "[1020, 270]"
    m.top.rowItemSize = "[[470, 264]]"
    m.top.rowHeights = "[268]"
    m.top.itemComponentName = "EpisodesRowListItem"
    m.top.focusXOffset = "[0]"
    m.top.rowItemSpacing = "[[40, 0]]"
    m.top.itemSpacing = "[0, 40]"
    m.top.translation = "[700,200]"

    for each item in episodesItemData
        EpisodesItemData = createObject("roSGNode", "FilmItemData")
        EpisodesItemData.id = item.id
        EpisodesItemData.title = item.name
        EpisodesItemData.synopsis = item.synopsis
        EpisodesItemData.poster_url = item.thumbnail_url
        EpisodesItemData.isFree = item.is_free
        EpisodesItemData.credits = item.credits
        EpisodesItemData.release_date = item.release_date
        EpisodesItemData.episode_number = item.episode_number
        EpisodesItemData.language = item.language
        EpisodesItemData.sku = item.series_sku
        EpisodesItemData.season = item.season
        EpisodesItemData.duration = item.runtime.ToInt()
        EpisodesItemData.isEpisode = true

        all_content.appendChild(EpisodesItemData)
    end for

    m.top.content = all_content
end sub


sub OnFocusedChildChanged()
    if m.top.hasFocus()
        print "MarkupList has focus, enabling focus feedback"
        m.top.drawFocusFeedback = true ' Enable focus feedback
        m.top.setFocus(true)

    else
        print "MarkupList lost focus, disabling focus feedback"
        m.top.drawFocusFeedback = false ' Disable focus feedback
    end if
end sub

