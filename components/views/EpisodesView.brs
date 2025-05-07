sub init()
    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    CreateBusySpinnerControls()

end sub

sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()
    m.rowListAnim = true
end sub

sub SetControls()
    m.SeasonsRowListControl = m.top.findNode("SeasonsRowListControl")
    m.seasonDetailGrp = m.top.findNode("seasonDetailGrp")
    m.EpisodesRowListControl = m.top.findNode("EpisodesRowListControl")
    m.mainLayout = m.top.findNode("mainLayout")
    m.seriesName = m.top.findNode("seriesName")
    m.releaseDate = m.top.findNode("releaseDate")
    m.totalSeasons = m.top.findNode("totalSeasons")
    m.seriesGenres = m.top.findNode("seriesGenres")
    m.noEpisodesLabel = m.top.findNode("noEpisodesLabel")
    m.totalEpisodeInSeason = m.top.findNode("totalEpisodeInSeason")

    SetFocus(m.SeasonsRowListControl)
end sub

sub SetupFonts()
    m.seriesName.font = m.fonts.Nunitobold40
    m.releaseDate.font = m.fonts.NunitoRegular30
    m.totalSeasons.font = m.fonts.NunitoRegular30
    m.seriesGenres.font = m.fonts.NunitoRegular30
    m.totalEpisodeInSeason.font = m.fonts.NunitoRegular34

end sub

sub SetObservers()
    m.SeasonsRowListControl.observeField("focusedChild", "OnSeasonFocusChildChange")
    m.SeasonsRowListControl.observeField("itemSelected", "OnSeasonSelected")
    m.EpisodesRowListControl.observeField("itemSelected", "OnEpisodeSelected")
    m.top.observeField("focusedChild", "OnFocusedChild")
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

    end if
    m.mainScenePreloaderLbl.text = message

    if (isCenter = true)
        m.mainScenePreloader.translation = "[880, 540]"
        m.mainScenePreloaderLbl.translation = "[0, 600]"
    end if
end sub


sub getSeriesSessionEpisodeAPI(id as integer, seasonNo as integer)
    ShowHideLoader(true)
    m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesDataEpi.functionName = "GetUserSeriesSessionEpisode"
    m.seriesDataEpi.series_id = id
    m.seriesDataEpi.seasonNo = seasonNo
    m.seriesDataEpi.ObserveField("result", "OnGetSeriesSeasonEpisodesAPIResponse")
    m.seriesDataEpi.control = "RUN"

end sub
sub OnSeasonFocusChildChange()
    if((m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain()) and m.rowListAnim)
        m.rowListAnim = false
    end if
end sub

sub OnGetSeriesSeasonEpisodesAPIResponse(event as dynamic)
    m.episodes = event.getData().data.data
    m.totalEpisodeInSeason.text = m.episodes.count().toStr() + " Episodes "
    if m.episodes <> invalid then
        FillSeasonEpisodes(m.episodes)
    end if
    ShowHideLoader(false)
    if m.EpisodesRowListControl <> invalid and m.episodes.count() > 0 then
        m.EpisodesRowListControl.setFocus(true)
    else
        m.SeasonsRowListControl.setFocus(true)
    end if
end sub

sub OnSeasonSelected()
    ' Get the selected item index
    selectedIndex = m.SeasonsRowListControl.itemSelected
    ' Access the selected item from the content node
    seasons = m.SeasonsRowListControl.content.GetChild(selectedIndex)
    ' Extract the season number from the season name
    sseasonNumber = Mid(seasons.seasonname, Instr(1, seasons.seasonname, " ") + 1)
    ' Get the SKU from the detail data
    sku = m.top.detailData.sku
    ' Convert SKU to integer if it's a string
    if Type(sku) = "roString" or Type(sku) = "string"
        sku = sku.ToInt()
    end if
    ' Convert seasonId to integer if it's a string
    seasonId = sseasonNumber
    if Type(seasonId) = "roString" or Type(seasonId) = "String"
        seasonId = seasonId.ToInt()
    end if

    ' Set focus to the MarkupList if it's valid and not a film detail
    if m.SeasonsRowListControl <> invalid and m.isFilmDetail = false
        SetFocus(m.SeasonsRowListControl)
    end if

    ' Call the API to get series session episodes
    getSeriesSessionEpisodeAPI(sku, seasonId)
end sub

sub getSeriesSessionSpecificEpisodeAPI(id as integer, seasonNo as string, episodeNo as string)
    ShowHideLoader(true)
    m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesDataEpi.functionName = "GetUserSeriesSessionSpecificEpisode"
    m.seriesDataEpi.series_id = id
    m.seriesDataEpi.seasonNo = seasonNo
    m.seriesDataEpi.episodeNo = episodeNo
    m.seriesDataEpi.ObserveField("result", "OnPlayEpisodeSelected")
    m.seriesDataEpi.control = "RUN"
end sub


sub OnPlayEpisodeSelected(event as dynamic)
    response = event.GetData()
    m.singleEpisode = response.data.data
    if m.singleEpisode = invalid return
    m.Scene.callFunc("ShowEpisodeDetailView", m.singleEpisode, false, "episode")
    ShowHideLoader(false)
end sub

sub OnEpisodeSelected(event as dynamic)
    selectedIndex = m.EpisodesRowListControl.itemSelected ' Get the index of the selected item
    if selectedIndex = invalid return
    selectedItem = m.EpisodesRowListControl.content.GetChild(selectedIndex) ' Get the selected
    if selectedItem = invalid return
    getSeriesSessionSpecificEpisodeAPI(selectedItem.sku, selectedItem.season, selectedItem.episode_number)
end sub

sub FillSeasonEpisodes(data as dynamic) ' when click on season btn show row of episode using this func
    if data <> invalid and data.count() <> 0 then
        m.EpisodesRowListControl.episodesContent = data
        m.noEpisodesLabel.visible = false
    else
        m.EpisodesRowListControl.episodesContent = []
        m.noEpisodesLabel.text = "NO EPISODES AVAILABLE !"
        m.noEpisodesLabel.visible = true
    end if

end sub

sub OnDetailDataChanged()
    details = m.top.detailData
    genresText = ""
    m.mainLayout.visible = true
    m.seriesName.text = UCase(details.name.ToStr())
    m.releaseDate.text = Left(details.release_date, 4) + "  "
    m.totalSeasons.text = details.total_seasons.toStr() + " Seasons  " + " "
    for each item in details.genre
        genresText = genresText + item + ", "
    end for

    if genresText.Len() > 0
        genresText = genresText.Left(genresText.Len() - 2)
    end if
    m.seriesGenres.text = genresText

    sku = details.sku
    if Type(sku) = "roString" or Type(sku) = "string"
        sku = sku.ToInt()
    end if

    if details = invalid return
    seasonsFinalData = []
    if details.total_seasons <> invalid and details.total_seasons > 0 then
        for seasonIndex = 1 to details.total_seasons
            seasonsFinalData.push(seasonIndex)
        end for
        m.SeasonsRowListControl.seasonContent = seasonsFinalData
    end if

end sub

function onKeyEvent(key as string, press as boolean) as boolean
    result = false
    if press then
        if key = "right"

            ' if((m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain()))
            '     episodesContent = m.EpisodesRowListControl.episodesContent
            '     if episodesContent.count() > 0 then
            SetFocus(m.EpisodesRowListControl)
            '     end if
            ' end if
            result = true
        else if key = "down"
            SetFocus(m.SeasonsRowListControl)
            result = true

        else if key = "left"
            ' if(m.SeasonsRowListControl <> invalid and m.isFilmDetail = false and m.episodes <> invalid)
            SetFocus(m.SeasonsRowListControl)
            ' end if
            result = true

        end if

    end if
    return result
end function













