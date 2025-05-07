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
    ' changes.addFields..
    m.rowListAnim = true
end sub

sub SetControls()
    m.SeriesLabellist = m.top.findNode("SeriesLabellist")
    m.SerieslistGridControl = m.top.findNode("SerieslistGridControl")
    m.customMarkupGrid = m.SerieslistGridControl.findNode("customMarkupGrid")
    m.noSeriesFound = m.top.FindNode("noSeriesFound")
end sub


sub SetObservers()
    m.SeriesLabellist.observeField("selectedCategory", "OnCategorySelected")
    m.SerieslistGridControl.observeField("selectedGridItem", "SeriesViewGridList_OnSelectedItemChange")
    m.top.observeField("focusedChild", "OnFocusedChild")
end sub


sub SeriesViewGridList_OnSelectedItemChange()
    seriesDetails = m.SerieslistGridControl.selectedGridItem
    getSpecificSeriesAPI(seriesDetails.sku)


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


sub getSpecificSeriesAPI(id as integer)
    m.getSeriesData = CreateObject("roSGNode", "ContentServiceAction")
    m.getSeriesData.functionName = "GetUserSpecificSeries"
    m.getSeriesData.series_id = id
    m.getSeriesData.ObserveField("result", "OnGetSeriesSpecificAPIResponse")
    m.getSeriesData.control = "RUN"
end sub

sub OnGetSeriesSpecificAPIResponse(event as dynamic)

    response = event.getData()
    if response.ok = true and response.data <> invalid
        m.detailedSeriesResponse = response.data.data
        ? "m.detailedSeriesResponse:::", m.detailedSeriesResponse

        if(m.detailedSeriesResponse <> invalid)
            m.Scene.callFunc("ShowDetailView", m.detailedSeriesResponse, false, "series")
        else
            m.Scene.callFunc("ShowSelectionView", false, true)
            m.Scene.callFunc("hideTopBar")
        end if
    end if

end sub



sub OnCategorySelected(event as dynamic)
    data = event.getData()

    if(data = "ALL")
        showSeriesData()
    else
        updateSeriesData(data)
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
        getSeriesDataAPI()

    end if
    m.getCategoriesData = invalid
end sub

sub getSeriesDataAPI()
    m.getSeriesData = CreateObject("roSGNode", "ContentServiceAction")
    m.getSeriesData.functionName = "GetUserSeries"
    m.getSeriesData.ObserveField("result", "OnGetSeriesAPIResponse")
    m.getSeriesData.control = "RUN"
end sub



sub OnGetSeriesAPIResponse(event as dynamic)
    response = event.getData()
    if response.ok = true and response.data <> invalid
        m.seriesData = response.data.data
        m.noSeriesFound.visible = false
        showSeriesData()

    else
        ShowHideLoader(false)
        m.noSeriesFound.text = "NO SERIES AVAILABLE !"
        m.noSeriesFound.visible = true

    end if

    ShowHideLoader(false)
    m.getSeriesData = invalid
end sub

sub showSeriesData()
    if(m.seriesData <> invalid)
        seriesData = { "title": "ALL", "series": m.seriesData, }
        m.SerieslistGridControl.gridContent = seriesData
        m.noSeriesFound.visible = false

    end if

end sub


sub updateSeriesData(category as string)
    if(m.seriesData <> invalid)
        seriesCategoryWise = []
        resultArray = []
        ' Iterate over the films data and build resultArray with key and value'
        for key = 0 to m.seriesData.Count() - 1
            serie = m.seriesData[key]
            serie.order = key
            resultArray.Push(serie)
        end for

        for each series in resultArray
            if(not(notContains(series.genre, category)))
                seriesCategoryWise.push(series)
            end if
        end for
        seriesData = { "title": category, "series": seriesCategoryWise, "page": "series" }
        m.SerieslistGridControl.gridContent = seriesData
        m.noSeriesFound.visible = false

        if seriesCategoryWise.count() = 0 then
            ' set no movie found text for empty response
            m.noSeriesFound.text = "NO SERIES AVAILABLE!"
            m.noSeriesFound.visible = true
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
    m.SeriesLabellist.contentList = data
    SetFocus(m.SeriesLabellist)
end sub

sub SetupFonts()

end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "SeriesView : Focus child change"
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
                SetFocus(m.SeriesLabellist)
                result = true
            end if
        else if key = "right"
            if(m.SeriesLabellist.hasFocus() or m.SeriesLabellist.IsInFocusChain()) and m.customMarkupGrid.content <> invalid
                SetFocus(m.customMarkupGrid)
                result = true
            end if

        end if
    end if
    return result
end function
