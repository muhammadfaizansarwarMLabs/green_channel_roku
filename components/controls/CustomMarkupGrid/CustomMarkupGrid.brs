sub init()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")

    m.gridContent = invalid
    ' m.lNoItemsAvailable = m.top.findNode("lNoItemsAvailable")
    m.markupGrid = m.top.findNode("customMarkupGrid")
    m.top.observeField("focusedChild", "OnFocusedChild")
    m.markupGrid.observeField("itemSelected", "MgItems_ItemSelected")
    m.markupGrid.observeField("itemFocused", "MgItems_ItemFocused")
    m.top.customMarkupGrid = m.markupGrid

    m.markupGrid.focusBitmapBlendColor = m.theme.PrimaryAccentColor

    SetupFonts()
    SetupColor()
end sub

sub SetupFonts()
    ' m.lNoItemsAvailable.font = m.fonts.Nunitobold30

end sub

sub SetupColor()
    ' m.lNoItemsAvailable.color = m.theme.White80
end sub

sub onIsGridUpdated()
    if (m.top.gridContent.series = invalid or m.top.gridContent.series.count() = 0)
        m.markupGrid.content = invalid
        m.gridContent = invalid
        m.top.isGridUpdated = false
        ' m.lNoItemsAvailable.visible = true
        return
    end if

    ' m.lNoItemsAvailable.visible = false
    m.gridContent = m.top.gridContent

    if(m.gridContent.page = "films")

        if(m.gridContent.grid = "movie")
            m.markupGrid.numColumns = 5
        else
            m.markupGrid.numColumns = 7
        end if

        seriesContent = []

        if Type(m.gridContent.series) = "roAssociativeArray" then
            seriesContent = m.gridContent.series.items()
        else
            seriesContent = m.gridContent.series
        end if

        m.row = CreateObject("roSGNode", "ContentNode")

        for each series in seriesContent
            if series <> invalid or series.value <> invalid then
                if m.gridContent.title = "ALL"
                    seriesValue = series.value

                else
                    seriesValue = series
                end if

                FilmItemData = m.row.CreateChild("FilmItemData")
                FilmItemData.id = seriesValue.id
                FilmItemData.title = seriesValue.name
                FilmItemData.poster_url = seriesValue.thumbnail_url
                FilmItemData.sku = seriesValue.sku
                FilmItemData.trailer_url = seriesValue.trailer_location
                FilmItemData.synopsis = seriesValue.synopsis
                FilmItemData.award_url = seriesValue.award_url
                FilmItemData.film_url = seriesValue.film_location
                FilmItemData.director_and_cast = seriesValue.director_and_cast
                FilmItemData.production_year = seriesValue.release_date
                ' FilmItemData.duration = seriesValue.runtime.ToInt()
                FilmItemData.genre = seriesValue.genre
                FilmItemData.isFilm = true
            end if

        end for
        m.markupGrid.content = m.row
    else
        seriesItems = m.gridContent.series
        m.markupGrid.numColumns = 5

        seriesContent = []

        if Type(m.gridContent.series) = "roAssociativeArray" then
            seriesContent = m.gridContent.series.items()
        else
            seriesContent = m.gridContent.series
        end if
        m.row = CreateObject("roSGNode", "ContentNode")
        for each series in seriesContent
            if series <> invalid then
                seriesItemData = m.row.CreateChild("SeriesItemData")
                seriesItemData.poster_url = series.thumbnail_url
                seriesItemData.title = series.name
                seriesItemData.sku = series.sku
                seriesItemData.genre = series.genre
                seriesItemData.trailer_url = series.trailer_location
                seriesItemData.total_seasons = series.total_seasons
                seriesItemData.total_episodes = series.total_episodes
                seriesItemData.expiry_date = series.expiry_date
                seriesItemData.isFilm = false
            end if
        end for

        m.markupGrid.content = m.row
    end if
end sub

function MgItems_ItemSelected(event as dynamic)
    index = event.GetData()

    if (m.markupGrid <> invalid and m.markupGrid.content <> invalid)
        selectedContent = m.markupGrid.content.GetChild(index)
        if(selectedContent.isFilm = true)
            m.top.selectedGridItem = {
                id: selectedContent.id,
                sku: selectedContent.sku,
                title: selectedContent.title,
                poster_url: selectedContent.poster_url,
                synopsis: selectedContent.synopsis,
                production_year: selectedContent.production_year,
                duration: selectedContent.duration,
                film_url: selectedContent.film_url,
                trailer_url: selectedContent.trailer_url,
                director_and_cast: selectedContent.director_and_cast,
                genre: selectedContent.genre,
                award_url: selectedContent.award_url,
                isFilm: selectedContent.isFilm
            }
        else

            m.top.selectedGridItem = {
                id: selectedContent.id,
                sku: selectedContent.sku,
                title: selectedContent.title,
                poster_url: selectedContent.poster_url,
                synopsis: selectedContent.synopsis,
                production_year: selectedContent.production_year,
                duration: selectedContent.duration,
                film_url: selectedContent.film_url,
                trailer_url: selectedContent.trailer_url,
                director_and_cast: selectedContent.director_and_cast,
                genre: selectedContent.genre,
                award_url: selectedContent.award_url,
                seasons: selectedContent.seasons,
                folder: selectedContent.folder,
                isFilm: selectedContent.isFilm,
                total_episodes: selectedContent.total_episodes,
                total_seasons: selectedContent.total_seasons,
                expiry_date: selectedContent.expiry_date
            }
        end if
    end if
end function

sub OnFocusedChild()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.IsInFocusChain() " m.top.IsInFocusChain()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.hasFocus() " m.top.hasFocus()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.visible " m.top.visible
    if (m.top.IsInFocusChain() and m.top.hasFocus() and m.top.visible = true) then
        ' m.top.customMarkupGrid.setFocus(true)
    else
    end if
end sub

function MgItems_ItemFocused(event as dynamic)
    index = event.GetData()

    if (m.markupGrid <> invalid and m.markupGrid.content <> invalid)
        selectedContent = m.markupGrid.content.GetChild(index)

        m.top.focusedGridItem = {
            id: selectedContent.id,
            sku: selectedContent.sku,

            title: selectedContent.title,
            poster_url: selectedContent.poster_url,
            synopsis: selectedContent.synopsis,
            production_year: selectedContent.production_year,
            duration: selectedContent.duration,

        }
    end if
end function

function onKeyEvent(key as string, press as boolean) as boolean
    result = false

    if (press)
        if key = "down"

        end if
    end if

    return result
end function
