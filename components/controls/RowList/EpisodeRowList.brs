sub init()
    m.InitConfigs = GlobalGet("InitConfigs")
    SetupConfiguration()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")

    m.top.observeField("focusedChild","OnFocusedChildChanged")
    m.top.observeField("rowItemFocused","OnRowItemFocusChanged")
    m.lastSelectionStatus = 0
    SetupColor()
    SetupFonts()
    m.top.setFocus(true)
    m.top.setFocus(false)
end sub

sub SetupConfiguration()
    m.top.id="rlEpisode"

    m.top.showRowCounter="[false]"
    m.top.focusBitmapUri="pkg:/images/focus_grid_light.9.png"
    m.top.focusBitmapBlendColor="#ea1921"
    'm.top.focusBitmapUri="pkg:/images/nil.9.png"
    m.top.numRows="1"

    m.top.drawFocusFeedback="true"
    m.top.rowFocusAnimationStyle="floatingFocus"
    m.top.vertFocusAnimationStyle="fixedFocusWrap"
end sub

sub SetupColor()
    m.top.rowLabelColor = m.theme.White
    m.top.focusBitmapBlendColor = m.theme.PrimaryAccentColor
end sub

sub SetupFonts()

end sub

sub onEpisodeItemsUpdated()
    episodesItemData = m.top.episodesContent

    all_content = createObject("roSGNode", "ContentNode")
    categoryItem = all_content.CreateChild("ContentNode")
    categoryItem.id = "episodes"
    categoryItem.title = ""
    m.top.itemSize = "[1820, 620]"
    m.top.rowItemSize = "[[470, 264]]"
    m.top.rowHeights="[600]"
    m.top.itemComponentName = "EpisodesRowListItem"
    m.top.focusXOffset="[0]"
    m.top.rowItemSpacing="[[40, 0]]"
    m.top.itemSpacing="[0, 100]"
    for each item in episodesItemData
        EpisodesItemData = CreateObject("roSGNode", "FilmItemData")
        EpisodesItemData.id = item.id
        EpisodesItemData.film_url = item.film_url
        EpisodesItemData.duration = item.duration_mins
        EpisodesItemData.title = item.title
        EpisodesItemData.synopsis = item.synopsis
        EpisodesItemData.poster_url = item.poster_url
        EpisodesItemData.production_year = m.top.EpisodeYear
        EpisodesItemData.isFilm = false
        EpisodesItemData.director_and_cast = item.director_and_cast
        EpisodesItemData.isEpisode = true
        categoryItem.appendChild(EpisodesItemData)
    end for
    m.top.content = all_content

end sub

sub moveFocusToDescription()
    data = m.top.rowItemFocused
    childRow = m.top.content.getChild(data[0])
    childNode = childRow.getChild(data[1])
    childNode.selectionStatus = 1
    m.lastSelectionStatus = 1

    'm.top.focusBitmapUri="pkg:/images/focus_grid_light.9.png"
    m.top.focusBitmapUri="pkg:/images/nil.9.png"
end sub

sub moveFocusToPoster()
    data = m.top.rowItemFocused
    childRow = m.top.content.getChild(data[0])
    childNode = childRow.getChild(data[1])
    childNode.selectionStatus = 0
    m.lastSelectionStatus = 0
    m.top.focusBitmapUri="pkg:/images/focus_grid_light.9.png"
    'm.top.focusBitmapUri="pkg:/images/nil.9.png"
end sub

sub OnRowItemFocusChanged()
    data = m.top.rowItemFocused
    if(data <> invalid and data.Count() > 0)
        for index = 0 to m.top.content.getChildCount() - 1
            child = m.top.content.getChild(index)
            for i=0 to child.getChildCount() - 1
                childOfChild = child.getChild(i)
                if i = data[1]
                    childOfChild.selectionStatus = m.lastSelectionStatus
                else
                    childOfChild.selectionStatus = 2
                end if
            end for
        end for
    end if
end sub

sub clearAllFocus()
    for index = 0 to m.top.content.getChildCount() - 1
        child = m.top.content.getChild(index)
        for i=0 to child.getChildCount() - 1
            childOfChild = child.getChild(i)
            childOfChild.selectionStatus = 2
        end for
    end for
end sub

sub OnFocusedChildChanged()
    if(m.top.hasFocus())
        'moveFocusToPoster()
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean

    result = false
    if press then
        print "keyevent EpisodeRowlistPage => " key " "press
        if key = "up"
            data = m.top.rowItemFocused
            childRow = m.top.content.getChild(data[0])
            childNode = childRow.getChild(data[1])
            if(childNode.selectionStatus <> 0)
                moveFocusToPoster()
                result = true
            else
                clearAllFocus()
            end if
        else if key = "down"
            data = m.top.rowItemFocused
            childRow = m.top.content.getChild(data[0])
            childNode = childRow.getChild(data[1])
            if(childNode.selectionStatus <> 1)
                moveFocusToDescription()
                result = true
            end if

        end if
    end if
    return result
end function
