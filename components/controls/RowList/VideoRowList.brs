function init()
    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")

    ' Local Data
    m.row = CreateObject("roAssociativeArray")

    m.rlVideoRowList = m.top.findNode("rlVideoRowList")
    m.rlVideoRowList.observeField("rowItemSelected", "RlItems_RowItemSelected")
    m.rlVideoRowList.observeField("rowItemFocused", "RlItems_RowItemFocused")

    m.top.observeField("focusedChild", "VideoRowList_FocusedChild")

    m.rlVideoRowList.focusBitmapUri = "pkg:/images/focus_grid_light.9.png"

    setupColor()
    setupFonts()
end function

sub setupColor()
    m.rlVideoRowList.focusBitmapBlendColor = m.theme.PrimaryAccentColor
    m.rlVideoRowList.focusFootprintBlendColor = m.theme.PrimaryAccentColor
    m.rlVideoRowList.rowLabelColor = m.theme.White

end sub

sub setupFonts()
    m.fonts = Globalget("Fonts")
    m.rlVideoRowList.rowLabelFont = m.fonts.NunitoSemibold30
end sub

function OnRowListDataReceived()
    categoryItemData = m.top.content

    if categoryItemData.Count() = 0 then
        m.rlVideoRowList.content = invalid
    end if

    if m.rlVideoRowList.content = invalid or m.rlVideoRowList.content.count() = 0 then
        all_content = createObject("roSGNode", "ContentNode")
    else
        all_content = m.rlVideoRowList.content
    end if

    for each categoryData in categoryItemData
        if(categoryData.title = "carousel")
            categoryItem = all_content.CreateChild("ContentNode")
            categoryItem.id = categoryData.title
            categoryItem.title = ""
            m.rlVideoRowList.itemSize = "[1920, 551]"
            m.rlVideoRowList.rowItemSize = "[[981,551]]"
            m.rlVideoRowList.rowHeights = "[551]"
            m.rlVideoRowList.focusXOffset = "[469]"
            for each item in categoryData.films
                FilmItemData = CreateObject("roSGNode", "FilmItemData")
                FilmItemData.id = item.id
                FilmItemData.sku = item.sku
                FilmItemData.title = item.name
                FilmItemData.poster_url = item.thumbnail_url
                FilmItemData.synopsis = item.synopsis
                FilmItemData.duration = item.runtime.ToInt()
                FilmItemData.credits = item.credits
                FilmItemData.isCarousel = true
                categoryItem.appendChild(FilmItemData)
            end for
        else
            categoryItem = all_content.CreateChild("ContentNode")
            categoryItem.id = categoryData.title
            m.rlVideoRowList.itemSize = "[1870, 318]"
            m.rlVideoRowList.rowItemSize = "[[220, 318]]"
            m.rlVideoRowList.rowHeights = "[318]"
            m.rlVideoRowList.focusXOffset = "[0]"
            categoryItem.title = UCase(categoryData.title.ToStr())
            for each item in categoryData.films
                FilmItemData = CreateObject("roSGNode", "FilmItemData")
                FilmItemData.id = item.id
                FilmItemData.sku = item.sku
                FilmItemData.title = item.name
                FilmItemData.poster_url = item.thumbnail_url
                FilmItemData.trailer_url = item.trailer_location
                FilmItemData.synopsis = item.synopsis
                FilmItemData.award_url = item.award_url
                FilmItemData.film_url = item.feature_location
                FilmItemData.director_and_cast = item.director_and_cast
                FilmItemData.production_year = item.release_date
                FilmItemData.duration = item.runtime.ToInt()
                FilmItemData.credits = item.credits
                FilmItemData.genre = item.genre
                FilmItemData.isFilm = true
                categoryItem.appendChild(FilmItemData)
            end for
        end if
    end for

    if m.rlVideoRowList.content = invalid or m.rlVideoRowList.content.count() = 0 then
        m.rlVideoRowList.content = all_content

        if(categoryItemData <> invalid and categoryItemData.Count() > 0 and categoryItemData[0].title = "carousel")
            if(m.rlVideoRowList.content.count() > 2)
                m.rlVideoRowList.jumpToRowItem = "[0,2]"
            else
                m.rlVideoRowList.jumpToRowItem = "[0,0]"
            end if
        end if
    end if


end function

function OnRowListSeasonDataReceived()

    seasonData = m.top.seasonContent
    if m.rlVideoRowList.content = invalid or m.rlVideoRowList.content.count() = 0 then
        all_content = createObject("roSGNode", "ContentNode")
    else
        all_content = m.rlVideoRowList.content
    end if
    categoryItem = all_content.CreateChild("ContentNode")
    categoryItem.id = "seasons"
    categoryItem.title = ""
    m.rlVideoRowList.itemSize = "[1920, 70]"
    m.rlVideoRowList.rowItemSize = "[[190, 60]]"
    m.rlVideoRowList.rowHeights = "[70]"
    m.rlVideoRowList.itemComponentName = "SeasonRowListItem"
    m.rlVideoRowList.focusXOffset = "[10]"
    firstTime = true
    for each item in seasonData
        SeasonItemData = CreateObject("roSGNode", "SeasonItemData")
        SeasonItemData.seasonName = "Season " + item.toStr()
        SeasonItemData.isFilm = false
        ' SeasonItemData.episodes = 1

        if(firstTime = true)
            SeasonItemData.isSelected = true
            firstTime = false
        else
            SeasonItemData.isSelected = false
        end if
        categoryItem.appendChild(SeasonItemData)
    end for
    if m.rlVideoRowList.content = invalid or m.rlVideoRowList.content.count() = 0 then
        m.rlVideoRowList.content = all_content
    end if

end function


function OnEpisodesShow()
end function

function OnRowListEpisodesDataReceived()
    episodesItemData = m.top.episodesContent
    all_content = createObject("roSGNode", "ContentNode")
    categoryItem = all_content.CreateChild("ContentNode")
    categoryItem.id = "episodes"
    categoryItem.title = ""
    m.rlVideoRowList.itemSize = "[1820, 620]"
    m.rlVideoRowList.rowItemSize = "[[470, 600]]"
    m.rlVideoRowList.rowHeights = "[600]"
    m.rlVideoRowList.itemComponentName = "EpisodesRowListItem"
    m.rlVideoRowList.focusXOffset = "[0]"
    for each item in episodesItemData
        EpisodesItemData = CreateObject("roSGNode", "FilmItemData")
        EpisodesItemData.id = item.id
        EpisodesItemData.film_url = item.feature_location

        EpisodesItemData.duration = item.runtime
        EpisodesItemData.title = item.title
        EpisodesItemData.synopsis = item.synopsis
        EpisodesItemData.poster_url = item.thumbnail_url
        EpisodesItemData.isFilm = false
        EpisodesItemData.director_and_cast = item.director_and_cast
        EpisodesItemData.credits = item.credits
        EpisodesItemData.isEpisode = true
        categoryItem.appendChild(EpisodesItemData)
    end for
    m.rlVideoRowList.content = all_content

end function

sub VideoRowList_FocusedChild(event as object)
    if (m.top.hasFocus() and m.top.IsInFocusChain()) then
        m.rlVideoRowList.setFocus(true)
    end if
end sub

sub RlItems_RowItemFocused(event as object)

    data = event.GetData()
    childRow = m.rlVideoRowList.content.getChild(data[0])
    childNode = childRow.getChild(data[1])
    position = [data[0], data[1], childRow.id]
    m.top.focusPosition = position
    m.top.focusedRowPosition = data[0]

    if (childNode <> invalid)
        if(childNode.isFilm = true)

            m.top.focusedRowItem = {
                id: childNode.id,
                sku: childNode.sku,
                title: childNode.title,
                poster_url: childNode.poster_url,
                synopsis: childNode.synopsis,
                production_year: childNode.production_year,
                duration: childNode.duration,

            }
        end if
    end if
end sub

sub RlItems_RowItemSelected(event as object)
    data = event.GetData()
    childRow = m.rlVideoRowList.content.getChild(data[0])
    childNode = childRow.getChild(data[1])

    if (childNode <> invalid)
        if(childNode.isFilm = true)
            m.top.selectedRowItem = {
                id: childNode.id,
                sku: childNode.sku,

                title: childNode.title,
                poster_url: childNode.poster_url,
                synopsis: childNode.synopsis,
                production_year: childNode.production_year,
                duration: childNode.duration,
                film_url: childNode.film_url,
                credits: childNode.credits,

                trailer_url: childNode.trailer_url,
                director_and_cast: childNode.director_and_cast,
                genres: childNode.genres,
                award_url: childNode.award_url,
                isFilm: childNode.isFilm,
                isEpisode: childNode.isEpisode
            }
        else
            if(childNode.isCarousel <> true)
                if(childNode.isEpisode <> true)
                    SelectSeasonId(childNode.seasonName)
                    m.top.selectedRowItem = {
                        seasonName: childNode.seasonName,
                        episodes: childNode.episodes,
                        isFilm: childNode.isFilm,
                        isEpisode: childNode.isEpisode
                    }
                else
                    m.top.selectedRowItem = {
                        id: childNode.id,
                        sku: childNode.sku,

                        title: childNode.title,
                        poster_url: childNode.poster_url,
                        synopsis: childNode.synopsis,
                        duration: childNode.duration,
                        film_url: childNode.film_url,
                        credits: childNode.credits,

                        director_and_cast: childNode.director_and_cast,
                        isFilm: childNode.isFilm,
                        isEpisode: childNode.isEpisode
                    }
                end if
            else
                m.top.selectedRowItem = {
                    id: childNode.id,
                    sku: childNode.sku,
                    title: childNode.title,
                    poster_url: childNode.poster_url,
                    isEpisode: childNode.isEpisode
                }
            end if
        end if
    end if
end sub

sub SelectSeasonId(selectedOptionMenuId as string)
    for index = 0 to m.rlVideoRowList.content.getChildCount() - 1
        child = m.rlVideoRowList.content.getChild(index)
        for i = 0 to child.getChildCount() - 1
            childOfChild = child.getChild(i)
            if childOfChild.seasonName = selectedOptionMenuId
                childOfChild.isselected = true
            else
                childOfChild.isselected = false
            end if
        end for
    end for
end sub
