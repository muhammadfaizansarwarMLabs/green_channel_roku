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
    m.Scene.isForStartIAP = false
    getCategoriesAPI()
end sub

sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.categories = []
    m.rowListAnim = true
    m.markupGridAnim = true
end sub

sub SetControls()
    m.videoRowlistControl = m.top.findNode("VideoRowListControl")
    m.filmDetailGrp = m.top.findNode("filmDetailGrp")
    m.filmTitleLabel = m.top.findNode("filmTitleLabel")
    m.filmYearLabel = m.top.findNode("filmYearLabel")
    m.filmTimeLabel = m.top.findNode("filmTimeLabel")
    m.filmSynopsysLabel = m.top.findNode("filmSynopsysLabel")
 
    m.RowListDownAnimation = m.top.findNode("RowListDownAnimation")
    m.RowListUpAnimation = m.top.findNode("RowListUpAnimation")
    m.RowListDownCarouselAnimation = m.top.findNode("RowListDownCarouselAnimation")
    m.RowListUpCarouselAnimation = m.top.findNode("RowListUpCarouselAnimation")
    m.filmBulletLabel = m.top.findNode("filmBulletLabel")
    m.VideoCarouselControl = m.top.findNode("VideoCarouselControl")
    m.categoryNameMenu = m.top.findNode("categoryNameMenu")
    m.dropDownGrp = m.top.findNode("dropDownGrp")
    m.iconSelected = m.top.findNode("iconSelected")
    m.VideoMarkupGridControl = m.top.findNode("VideoMarkupGridControl")
    m.customMarkupGrid = m.VideoMarkupGridControl.findNode("customMarkupGrid")
    m.categoryNameMenu = m.top.findNode("categoryNameMenu")
    m.GridListUpCarouselAnimation = m.top.findNode("GridListUpCarouselAnimation")
    m.GridListDownCarouselAnimation = m.top.findNode("GridListDownCarouselAnimation")
    m.dropDownTextGroup = m.top.findNode("dropDownTextGroup")
end sub


sub SetObservers()
    m.videoRowlistControl.observeField("focusedChild","OnRowlistFocusChanged")
    m.VideoRowListControl.observeField("selectedRowItem", "HomeViewRowList_OnVideoClickedInRow")
    m.VideoRowListControl.observeField("focusedRowPosition", "HomeViewRowList_OnRowIndexChange")
    m.VideoRowListControl.observeField("focusedRowItem", "HomeViewRowList_OnFocusedItemChange")

    m.VideoMarkupGridControl.observeField("focusedGridItem", "HomeViewGridList_OnFocusedItemChange")
    m.VideoMarkupGridControl.observeField("selectedGridItem", "HomeViewGridList_OnSelectedItemChange")
    m.customMarkupGrid.observeField("focusedChild","OnGridlistFocusChanged")

    m.VideoCarouselControl.observeField("selectedRowItem", "HomeViewCarousel_OnVideoClickedInRow")

    m.dropDownGrp.observeField("focusedChild","OnDropDownFocusChange")

    m.top.observeField("focusedChild","OnFocusedChild")
end sub

sub HomeViewCarousel_OnVideoClickedInRow()
    filmDetail = m.VideoCarouselControl.selectedRowItem
    CheckAndOpenDetailViewCarousel(filmDetail.id)
end sub

sub CheckAndOpenDetailViewCarousel( id as dynamic)

    if(m.filmsData <> invalid)
            resultArray = []
                ' Iterate over the films data and build resultArray with key and value'
                for each key in m.filmsData
                    film = m.filmsData[key]
                    film.order = key
                    resultArray.Push(film)
                end for

        for each film in resultArray

            if(film.id.ToStr() = id.ToStr())
                filmDetail = {
                    id : film.id,
                    title: film.name,
                    poster_url: film.thumbnail_url,
                    sku:film.sku,
                    synopsis: film.synopsis,
                    production_year: film.release_date,
                    duration : film.runtime,
                    film_url : film.film_location,
                    trailer_url : film.trailer_location,
                    director_and_cast : film.director_and_cast,
                    genre : film.genre,
                    award_url : film.award_url,
                    isFilm : true
 
                }
                 m.Scene.callFunc("ShowDetailView",filmDetail,false)
            end if
        end for
    end if
end sub

sub OnDropDownFocusChange()
    if(m.dropDownGrp.hasFocus())
        m.iconSelected.visible = true
    else
        m.iconSelected.visible = false
    end if
end sub

sub OnRowlistFocusChanged()
     if((m.videoRowlistControl.hasFocus() or m.videoRowlistControl.IsInFocusChain()) and m.rowListAnim)
        ShowFilmDetails()
        m.Scene.callFunc("hideTopBar")
        m.filmDetailGrp.visible = true
        m.rowListAnim = false
    end if
end sub

sub OnGridlistFocusChanged()
    if((m.customMarkupGrid.hasFocus() or m.customMarkupGrid.IsInFocusChain()) and m.markupGridAnim)
        ShowFilmDetails()
        m.Scene.callFunc("hideTopBar")
        m.filmDetailGrp.visible = true
        m.markupGridAnim = false
    end if
end sub

sub ShowFilmDetails()
    if(m.carouselData <> invalid and m.VideoCarouselControl.visible = true)
        if m.RowListUpCarouselAnimation.control = "start"
              m.RowListUpCarouselAnimation.control = "stop"
        end if
        m.RowListDownCarouselAnimation.control = "start"
    else if(m.VideoMarkupGridControl.visible = true)
        if m.GridListUpCarouselAnimation.control = "start"
              m.GridListUpCarouselAnimation.control = "stop"
        end if
        m.GridListDownCarouselAnimation.control = "start"
    else
        if m.RowListUpAnimation.control = "start"
              m.RowListUpAnimation.control = "stop"
        end if
        m.RowListDownAnimation.control = "start"
    end if
end sub

sub HideFilmDetails()
    if(m.carouselData <> invalid and m.VideoCarouselControl.visible = true )
        if m.RowListDownCarouselAnimation.control = "start"
            m.RowListDownCarouselAnimation.control = "stop"
        end if
        m.RowListUpCarouselAnimation.control = "start"
        m.filmDetailGrp.visible = false
    else if(m.VideoMarkupGridControl.visible = true)
        if m.GridListDownCarouselAnimation.control = "start"
              m.GridListDownCarouselAnimation.control = "stop"
        end if
        m.GridListUpCarouselAnimation.control = "start"
    else
        if m.RowListDownAnimation.control = "start"
            m.RowListDownAnimation.control = "stop"
        end if
        m.RowListUpAnimation.control = "start"
        m.filmDetailGrp.visible = false
    end if
end sub

sub OnRowListFocusGone()
    HideFilmDetails()
    m.rowListAnim = true
    m.markupGridAnim = true
    m.Scene.callFunc("showTopBar")
end sub


sub HomeViewRowList_OnFocusedItemChange()
    filmDetail = m.VideoRowListControl.focusedRowItem
    m.filmTitleLabel.text = UCase(filmDetail.title.ToStr())
    m.filmYearLabel.text = filmDetail.production_year
    m.filmTimeLabel.text = filmDetail.duration.ToStr() + " mins"
    m.filmSynopsysLabel.text = filmDetail.synopsis
end sub

sub HomeViewRowList_OnVideoClickedInRow()
    filmDetail = m.videoRowlistControl.selectedRowItem
    m.Scene.callFunc("ShowDetailView",filmDetail,false)
end sub

sub HomeViewGridList_OnFocusedItemChange()
    filmDetail = m.VideoMarkupGridControl.focusedGridItem
 
    m.filmTitleLabel.text = UCase(filmDetail.title.ToStr())
    m.filmYearLabel.text = filmDetail.production_year
    m.filmTimeLabel.text = filmDetail.duration.ToStr() + " mins"
 
    m.filmSynopsysLabel.text = filmDetail.synopsis
end sub

sub HomeViewGridList_OnSelectedItemChange()
    filmDetail = m.VideoMarkupGridControl.selectedGridItem
 
    m.Scene.callFunc("ShowDetailView",filmDetail,false)
end sub

sub getFilmsDataAPI()
    m.getFilmsData = CreateObject("roSGNode", "ContentServiceAction")
    m.getFilmsData.functionName = "GetUserFilms"
    m.getFilmsData.ObserveField("result", "OnGetFilmsAPIResponse")
    m.getFilmsData.control = "RUN"
end sub

sub OnGetFilmsAPIResponse(event as dynamic)
    ShowHideLoader(false)
    response = event.getData()

    if response.ok = true AND response.data <> invalid
        drmProxy = response.data.drm_proxy
        if (drmProxy <> invalid)
            GlobalSet("drmProxy", drmProxy)
        end if
        m.filmsData = response.data.data
          showFilmsData()

    end if

    m.getFilmsData = invalid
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

    if response.ok = true AND response.data <> invalid
        m.categories = response.data.data
        getCarouselAPI()
 
    else

    end if
      m.getCategoriesData = invalid
 end sub

sub getCarouselAPI()
    m.getCarouselData = CreateObject("roSGNode", "ContentServiceAction")
    m.getCarouselData.functionName = "GetUserTGCSelect"
    m.getCarouselData.ObserveField("result", "OnGetCarouselAPIResponse")
    m.getCarouselData.control = "RUN"
end sub

sub OnGetCarouselAPIResponse(event as dynamic)
    response = event.getData()
  


    if response.ok = true AND response.data <> invalid
        m.carouselData = response.data.data
        showCarouselData()
    end if
    getFilmsDataAPI()
    m.getCarouselData = invalid
end sub

function notContains(arr as Object, value as String) as Boolean
if arr <> invalid or arr <> "roInvalid" then
    for each entry in arr
        if entry = value
            return false
        end if
    end for
end if
    return true

end function

sub showCarouselData()
    if(m.carouselData <> invalid )
        filmsDataCategoryWise = []
        carouselItems = { "title" : "carousel", "films" : m.carouselData }
        filmsDataCategoryWise.push(carouselItems)
        m.VideoCarouselControl.content = filmsDataCategoryWise
        SetFocus(m.VideoCarouselControl)
    end if
end sub

sub showFilmsData()
    filmsDataCategoryWise = []
    deepLinkingFilmDetail = invalid
    m.videoRowlistControl.content = []


    if(m.categories <> invalid)
        for each category in m.categories
            categoryFilms = []

            for each filmItem in m.filmsData.items()
                film = filmItem.value

                if(NOT(notContains(film.genre, category)))
                    categoryFilms.push(film)
                end if

                if(m.Scene.DeeplinkingContentID = film.sku)
                    deepLinkingFilmDetail = {}
                    deepLinkingFilmDetail.id = film.id
                    deepLinkingFilmDetail.title = film.name
                    deepLinkingFilmDetail.poster_url = film.thumbnail_url
                    deepLinkingFilmDetail.trailer_url = film.trailer_location
                    deepLinkingFilmDetail.synopsis = film.synopsis
                    ' deepLinkingFilmDetail.award_url = film.award_url
                    deepLinkingFilmDetail.film_url = film.film_location
                    deepLinkingFilmDetail.sku=film.sku
                    ' deepLinkingFilmDetail.director_and_cast = film.director_and_cast
                    deepLinkingFilmDetail.production_year = film.release_date
                    deepLinkingFilmDetail.duration = film.runtime
                    deepLinkingFilmDetail.genre = film.genre
                    deepLinkingFilmDetail.isFilm = true
                end if
            end for

            if(categoryFilms <> invalid and categoryFilms.Count() > 0)
                categoryData = { "title" : category, "films" : categoryFilms }
                 filmsDataCategoryWise.push(categoryData)
            end if
        end for
    end if

    m.videoRowlistControl.content = filmsDataCategoryWise

    if(m.carouselData = invalid)
        m.VideoCarouselControl.visible = false
        m.videoRowlistControl.translation="[48,140]"
        SetFocus(m.videoRowlistControl)
    else
        m.VideoCarouselControl.visible = true
        m.videoRowlistControl.translation="[48,800]"
    end if

    m.VideoMarkupGridControl.visible = false
    m.videoRowlistControl.visible = true

    if(deepLinkingFilmDetail <> invalid)
        m.Scene.callFunc("ShowDetailView",deepLinkingFilmDetail,false)
        if(m.Scene.DeeplinkingMediaType ="series")
            m.Scene.DeeplinkingMediaType = ""
            m.Scene.DeeplinkingContentID = ""
        end if
    else
        m.Scene.DeeplinkingMediaType = ""
        m.Scene.DeeplinkingContentID = ""
    end if

end sub

sub showFilmsCategoryWise(selectedCategory as string)
    if(m.filmsData <> invalid)
        filmsCategoryWise = []

        resultArray = []
                
                ' Iterate over the films data and build resultArray with key and value'
                for each key in m.filmsData
                    film = m.filmsData[key]
                    film.order = key
                    resultArray.Push(film)
                end for

        for each film in resultArray
            if(NOT(notContains(film.genre,selectedCategory)))

                filmsCategoryWise.push(film)
            end if
        end for
        filmsData = { "title" : selectedCategory, "series" : filmsCategoryWise, "page" : "films" }
 
        m.VideoMarkupGridControl.gridContent = filmsData
        m.videoRowlistControl.visible = false
        m.VideoCarouselControl.visible = false
        m.VideoMarkupGridControl.visible = true
        SetFocus(m.dropDownGrp)
    end if

end sub

sub SetupFonts()
    m.filmTitleLabel.font = m.fonts.Nunitobold40
    m.filmSynopsysLabel.font = m.fonts.NunitoRegular26
    m.filmYearLabel.font = m.fonts.NunitoRegular30
    m.filmTimeLabel.font = m.fonts.NunitoRegular30
    m.filmBulletLabel.font = m.fonts.NunitoRegular30
    m.categoryNameMenu.font = m.fonts.NunitoRegular26
end sub

sub setupColor()

end sub

sub OnCategoryMenuSelected()
    if LCase(m.top.selectedCategoryMenu) = "all"
        m.categoryNameMenu.text = m.top.selectedCategoryMenu
        dropDownTextGrpRect = m.categoryNameMenu.boundingRect()
        m.iconSelected.width = dropDownTextGrpRect.width + 90
        showFilmsData()
        m.Scene.callFunc("hideLabelList")
    else
        m.categoryNameMenu.text = m.top.selectedCategoryMenu
        dropDownTextGrpRect = m.categoryNameMenu.boundingRect()
        m.iconSelected.width = dropDownTextGrpRect.width + 90
        showFilmsCategoryWise(m.top.selectedCategoryMenu)
        m.Scene.callFunc("hideLabelList")
    end if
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
        m.mainScenePreloader.translation="[880, 540]"
        m.mainScenePreloaderLbl.translation="[0, 600]"
    end if
end sub

sub showLabelList()
    labelListData = []
    labelListData.push("ALL")
    for each label in m.categories
        if(NOT(label = "Series"))
            labelListData.push(label)
        end if
    end for

    labelData = {
        "result" : labelListData
        "page" : "home"
    }
    m.Scene.callFunc("openLabelList",labelData)
end sub

sub OnFocusedChild()
    ? "HomeView : Focus child change"
    if(m.top.hasFocus())
        RestoreFocus()
        if(m.VideoCarouselControl.hasFocus() or m.VideoCarouselControl.IsInFocusChain())
            m.Scene.callFunc("showTopBar")
        end if
    end if
end sub


function onKeyEvent(key as String, press as Boolean) as Boolean
    result = false
    if press then

        if key = "OK"
            if(m.dropDownGrp.hasFocus())
                showLabelList()
            end if
        else if key = "back"
        else if key = "down"
            if(m.VideoCarouselControl.hasFocus() or m.VideoCarouselControl.IsInFocusChain())
                SetFocus(m.videoRowlistControl)
                result = true
            else if(m.dropDownGrp.hasFocus())
                if(m.carouselData <> invalid and m.VideoCarouselControl.visible = true)
                    SetFocus(m.VideoCarouselControl)
                    result = true
                else
                    if(m.videoRowlistControl.visible = true)
                        SetFocus(m.videoRowlistControl)
                        result = true
                    else if(m.VideoMarkupGridControl.visible = true and m.customMarkupGrid.content <> invalid and m.customMarkupGrid.content.getChildCount() > 0)
                        SetFocus(m.customMarkupGrid)
                        result = true
                    end if
                end if
            end if
        else if key = "up"
            if(m.videoRowlistControl.hasFocus() or m.videoRowlistControl.IsInFocusChain() or m.customMarkupGrid.hasFocus() or m.customMarkupGrid.IsInFocusChain())
                if(m.carouselData <> invalid and m.VideoCarouselControl.visible = true)
                    SetFocus(m.VideoCarouselControl)
                    result = true
                else
                    SetFocus(m.dropDownGrp)
                    result = true
                end if
                OnRowListFocusGone()
            else if(m.VideoCarouselControl.hasFocus() or m.VideoCarouselControl.IsInFocusChain())
                SetFocus(m.dropDownGrp)
                result = true
            end if
        end if
    end if
    return result
end function
