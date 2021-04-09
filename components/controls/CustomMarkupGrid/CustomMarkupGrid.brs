sub init()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")

    m.gridContent = invalid
    m.lNoItemsAvailable = m.top.findNode("lNoItemsAvailable")
    m.markupGrid = m.top.findNode("customMarkupGrid")
    m.top.observeField("focusedChild","OnFocusedChild")
    m.markupGrid.observeField("itemSelected", "MgItems_ItemSelected")
    m.markupGrid.observeField("itemFocused", "MgItems_ItemFocused")
    m.top.customMarkupGrid = m.markupGrid

    m.markupGrid.focusBitmapBlendColor = m.theme.PrimaryAccentColor

    SetupFonts()
    SetupColor()
end sub

sub SetupFonts()
    m.lNoItemsAvailable.font = m.fonts.Nunitobold30

end sub

sub SetupColor()
    m.lNoItemsAvailable.color = m.theme.White80
end sub

sub onIsGridUpdated()
    if (m.top.gridContent.series = invalid OR m.top.gridContent.series.count() = 0)
        m.markupGrid.content = invalid
        m.gridContent  = invalid
        m.top.isGridUpdated = false
        m.lNoItemsAvailable.visible = true
        print "No Item"
        return
    end if
    m.lNoItemsAvailable.visible = false
    m.gridContent = m.top.gridContent
    if(m.gridContent.page = "films")
        items = m.gridContent.series
        if(m.gridContent.grid = "movie")
            m.markupGrid.numColumns = 5
        else
            m.markupGrid.numColumns = 7
        end if
        m.row = CreateObject("roSGNode", "ContentNode")
        len = items.count() - 1
        totalItems = m.gridContent.series.count() -1
        for i = 0 to totalItems
            item = m.gridContent.series[i]
            FilmItemData = m.row.CreateChild("FilmItemData")
            FilmItemData.id = item.id
            FilmItemData.title = item.title
            FilmItemData.poster_url = item.poster_url
            FilmItemData.trailer_url = item.trailer_url
            FilmItemData.synopsis = item.synopsis
            FilmItemData.award_url = item.award_url
            FilmItemData.film_url = item.film_url
            FilmItemData.director_and_cast = item.director_and_cast
            FilmItemData.production_year = item.production_year
            FilmItemData.duration = item.duration_mins
            FilmItemData.genres = item.genres
            FilmItemData.isFilm = true
        end for

        m.markupGrid.content = m.row
    else
        items = m.gridContent.series
        m.markupGrid.numColumns = 5
        m.row = CreateObject("roSGNode", "ContentNode")
        len = items.count() - 1
        totalItems = m.gridContent.series.count() -1
        for i = 0 to totalItems
            item = m.gridContent.series[i]
            titleItem = m.row.CreateChild("SeriesItemData")
            titleItem.id = item.id
            titleItem.folder = item.folder
            titleItem.title = item.title
            titleItem.synopsis = item.synopsis
            titleItem.award_url = item.award_url
            titleItem.duration = item.duration_mins.ToStr()
            titleItem.trailer_url = item.trailer_url
            titleItem.genres = item.genres
            titleItem.production_year = item.production_year
            titleItem.director_and_cast = item.director_and_cast
            titleItem.seasons = item.seasons
            titleItem.poster_url = item.poster_url
            titleItem.isFilm = false
        end for

        m.markupGrid.content = m.row
    end if
end sub

Function MgItems_ItemSelected(event as dynamic)
    index = event.GetData()

    if (m.markupGrid <> invalid AND m.markupGrid.content <> invalid)
        selectedContent = m.markupGrid.content.GetChild(index)
        if(selectedContent.isFilm = true)
            m.top.selectedGridItem = {
              id : selectedContent.id,
              title: selectedContent.title,
              poster_url: selectedContent.poster_url,
              synopsis: selectedContent.synopsis,
              production_year: selectedContent.production_year,
              duration : selectedContent.duration,
              film_url : selectedContent.film_url,
              trailer_url : selectedContent.trailer_url,
              director_and_cast : selectedContent.director_and_cast,
              genres : selectedContent.genres,
              award_url : selectedContent.award_url,
              isFilm : selectedContent.isFilm
            }
        else
            m.top.selectedGridItem = {
              id : selectedContent.id,
              title: selectedContent.title,
              poster_url: selectedContent.poster_url,
              synopsis: selectedContent.synopsis,
              production_year: selectedContent.production_year,
              duration : selectedContent.duration,
              film_url : selectedContent.film_url,
              trailer_url : selectedContent.trailer_url,
              director_and_cast : selectedContent.director_and_cast,
              genres : selectedContent.genres,
              award_url : selectedContent.award_url,
              seasons : selectedContent.seasons,
              folder  : selectedContent.folder,
              isFilm : selectedContent.isFilm
            }
        end if
    end if
End Function

sub OnFocusedChild()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.IsInFocusChain() " m.top.IsInFocusChain()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.hasFocus() " m.top.hasFocus()
    ? "CustomMarkupGrid : OnFocusedChild : m.top.visible " m.top.visible
    if (m.top.IsInFocusChain() and m.top.hasFocus() and m.top.visible = true) then
        ' m.top.customMarkupGrid.setFocus(true)
    else
    end if
end sub

Function MgItems_ItemFocused(event as dynamic)
    index = event.GetData()

    if (m.markupGrid <> invalid AND m.markupGrid.content <> invalid)
        selectedContent = m.markupGrid.content.GetChild(index)
        m.top.focusedGridItem = {
          id : selectedContent.id,
          title: selectedContent.title,
          poster_url: selectedContent.poster_url,
          synopsis: selectedContent.synopsis,
          production_year: selectedContent.production_year,
          duration : selectedContent.duration,

        }
    end if
End Function

Function onKeyEvent(key as String, press as Boolean) as Boolean
    print "CustomMarkupGrid Key ==> " key "  " press
    result = false

    if (press)
        if key = "down"

        end if
    end if

    return result
end function
