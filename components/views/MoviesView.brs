sub init()
    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
    CreateBusySpinnerControls()
    Initialize()
end sub

sub Initialize()
    getCategoriesAPI()
end sub

sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.categories = []
    m.rowListAnim = true
end sub

sub SetControls()
    m.MoviesLabellist = m.top.findNode("MoviesLabellist")
    m.MovieslistGridControl = m.top.findNode("MovieslistGridControl")
    m.customMarkupGrid = m.MovieslistGridControl.findNode("customMarkupGrid")
    m.noMovieFound = m.top.FindNode("noMovieFound")
end sub


sub SetObservers()
    m.MoviesLabellist.observeField("selectedCategory", "OnCategorySelected")
    m.MovieslistGridControl.observeField("selectedGridItem", "MoviePageGridList_OnSelectedItemChange")
    m.top.observeField("focusedChild", "OnFocusedChild")
end sub

sub MoviePageGridList_OnSelectedItemChange()
    filmDetail = m.MovieslistGridControl.selectedGridItem
    m.Scene.callFunc("ShowDetailView", filmDetail, false)
end sub

sub CreateBusySpinnerControls()
    m.mainScenePreloaderGroup = m.top.findNode("mainScenePreloaderGroup")
    m.mainScenePreloaderLbl = m.top.findNode("mainScenePreloaderLbl")
    m.mainScenePreloaderLbl.text = ""
    m.mainScenePreloader = m.top.FindNode("mainScenePreloader")
    m.mainScenePreloader.poster.uri = "pkg:/images/loader.png"
    m.mainScenePreloader.poster.width = "160"
    m.mainScenePreloader.poster.height = "160"
    m.mainScenePreloaderLbl.color = "#FFFFFF"
    m.mainScenePreloaderLbl.font = m.fonts.Nunitobold30
end sub

sub ShowHideLoader(isShow as boolean, message = "" as string, isCenter = false as boolean, isRight = false as boolean, isBottom = false as boolean)

    m.scene.IsLoadingData = isShow
    m.mainScenePreloaderGroup.visible = isShow
    m.mainScenePreloaderGroup.setFocus(isShow)
    if (isShow = false)
        RestoreFocus()
    end if
    m.mainScenePreloaderLbl.text = message

    if (isCenter = true)
        m.mainScenePreloader.translation = "[880, 540]"
        m.mainScenePreloaderLbl.translation = "[0, 600]"
    end if
end sub

sub OnCategorySelected(event as dynamic)
    data = event.getData()
    if(LCase(data) = "all")
        showMoviesData()
    else
        updateMoviesData(data)
    end if
end sub

sub getCategoriesAPI()
    ShowHideLoader(true)
    m.getCategoriesData = CreateObject("roSGNode", "ContentServiceAction")
    m.getCategoriesData.functionName = "GetUserFilmsGenres"
    m.getCategoriesData.ObserveField("result", "OnGetCategoriesAPIResponse")
    m.getCategoriesData.control = "RUN"
end sub

sub OnGetCategoriesAPIResponse(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.categories = response.data.data
        labelListData = []
        labelListData.push("ALL")
        for each item in m.categories
            if(not(item = "Series"))
                labelListData.push(UCase(item.ToStr()))
            end if
        end for
        labelData = {
            "result": labelListData
            "page": "series"
        }
        openLabelList(labelData)
        getMoviesDataAPI()
    else

    end if
    m.getCategoriesData = invalid
end sub

sub getMoviesDataAPI()
    m.getMoviesData = CreateObject("roSGNode", "ContentServiceAction")
    m.getMoviesData.functionName = "GetUserFilms"
    m.getMoviesData.ObserveField("result", "OnGetMoviesAPIResponse")
    m.getMoviesData.control = "RUN"
end sub

sub OnGetMoviesAPIResponse(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.moviesData = response.data.data
        m.noMovieFound.visible = false
        showMoviesData()
    else
        ShowHideLoader(false)
        ' set no movie found text for empty response
        m.noMovieFound.text = "NO MOVIES AVAILABLE!"
        m.noMovieFound.visible = true
    end if

    ShowHideLoader(false)
    m.getMoviesData = invalid
end sub

sub showMoviesData()
    if(m.moviesData <> invalid)
        moviesData = { "title": "ALL", "series": m.moviesData, "page": "films", "grid": "movie" }
        m.MovieslistGridControl.gridContent = moviesData
    end if
end sub


sub updateMoviesData(category as string)
    if(m.moviesData <> invalid)
        moviesCategoryWise = []

        resultArray = []

        ' Iterate over the films data and build resultArray with key and value'
        for each key in m.moviesData
            film = m.moviesData[key]
            film.order = key
            resultArray.Push(film)
        end for

        for each movie in resultArray
            if(not(notContains(movie.genre, category)))
                moviesCategoryWise.push(movie)
            end if
        end for

        moviesData = { "title": category, "series": moviesCategoryWise, "page": "films", "grid": "movie" }
        m.MovieslistGridControl.gridContent = moviesData
        m.noMovieFound.visible = false

        if moviesCategoryWise.count() = 0 then 
            ' set no movie found text for empty response
            m.noMovieFound.text = "NO MOVIES AVAILABLE!"
            m.noMovieFound.visible = true

           if m.MovieslistGridControl <> invalid and m.MovieslistGridControl.getChild(1) <> invalid then
                listLabelType = m.MovieslistGridControl.getChild(1)

                if listLabelType.id = "lNoItemsAvailable" then
                    listLabelType.visible = false
                end if
           end if
        end if
    end if
end sub

function notContains(arr as object, value as string) as boolean
    for each entry in arr
        if (UCase(entry.ToStr()) = UCase(value.ToStr()))
            return false
        end if
    end for
    return true
end function

sub openLabelList(data as dynamic)
    m.MoviesLabellist.contentList = data
    SetFocus(m.MoviesLabellist)
end sub


sub SetupFonts()

end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "MoviesView : Focus child change"
    if(m.top.hasFocus())
        m.Scene.callFunc("showTopBar")
        RestoreFocus()
    end if
end sub


function onKeyEvent(key as string, press as boolean) as boolean
    result = false
    if press then
        if key = "ok"
        else if key = "left"
            if(m.customMarkupGrid.hasFocus() or m.customMarkupGrid.IsInFocusChain())
                SetFocus(m.MoviesLabellist)
                result = true
            end if
        else if key = "right"
            if(m.MoviesLabellist.hasFocus() or m.MoviesLabellist.IsInFocusChain()) and m.customMarkupGrid.content <> invalid
                SetFocus(m.customMarkupGrid)
                result = true
            end if
        end if
    end if
    return result
end function
