sub init()

    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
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
    m.informationPopUpOpen = false
    m.lastSelectedEpisodeDescription = ""
    m.lastSelectedEpisodeHeader = ""
end sub

sub SetControls()
    m.DetailBtnGrp = m.top.findNode("DetailBtnGrp")
    m.pVideoImage = m.top.findNode("pVideoImage")

    m.filmDetailGrp = m.top.findNode("filmDetailGrp")
    m.filmTitleLabel = m.top.findNode("filmTitleLabel")
    m.filmYearLabel = m.top.findNode("filmYearLabel")
    m.filmTimeLabel = m.top.findNode("filmTimeLabel")
    m.filmSynopsysLabel = m.top.findNode("filmSynopsysLabel")
    m.filmCreditsLabel = m.top.findNode("filmCreditsLabel")

    m.filmBulletLabel = m.top.findNode("filmBulletLabel")
    m.SeasonsRowListControl = m.top.findNode("SeasonsRowListControl")
    m.seasonDetailGrp = m.top.findNode("seasonDetailGrp")
    m.EpisodesRowListControl = m.top.findNode("EpisodesRowListControl")
    m.RowListDownAnimation = m.top.findNode("RowListDownAnimation")
    m.RowListUpAnimation = m.top.findNode("RowListUpAnimation")
    m.videoPlayerControl = m.top.findNode("videoPlayerControl")
    m.DetailGrp = m.top.findNode("DetailGrp")
end sub

sub SetObservers()
    m.SeasonsRowListControl.observeField("focusedChild", "OnSeasonFocusChildChange")
    m.SeasonsRowListControl.observeField("selectedRowItem", "OnSeasonSelected")
    m.videoPlayerControl.observeField("isVideoPlayerStopped", "OnVideoPlayerStopped")
    m.EpisodesRowListControl.observeField("rowItemSelected", "OnEpisodeSelected")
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

sub OnEpisodeSelected(event as dynamic)
    m.EpisodeIndexData = event.getData()
    childRow = m.EpisodesRowListControl.content.getChild(m.EpisodeIndexData[0])
    childNode = childRow.getChild(m.EpisodeIndexData[1])

    if(childNode.selectionStatus = 0)
        if(isUserValid())
            if(m.RegistryManager.GetUserInfo()[0].subscription_enabled = true) 'or m.Scene.hasRokuAccess = true)
                m.videoPlayerControl.film_id_play = childNode.id.ToInt()
                m.videoPlayerControl.videoUrl = childNode.film_url
                m.videoPlayerControl.videoName = childNode.title
                m.videoPlayerControl.videoDuration = childNode.duration
                m.videoPlayerControl.videoOpenState = "EPISODE"
                m.videoPlayerControl.isTrailer = false
                m.videoPlayerControl.visible = true
                m.videoOpenState = "EPISODE"
            else
                m.Scene.callFunc("ShowSubscriptionView", false)
                m.Scene.callFunc("hideTopBar")
            end if
        else
            m.Scene.callFunc("ShowSelectionView", false, true)
            m.Scene.callFunc("hideTopBar")
        end if
    else if(childNode.selectionStatus = 1)
        m.lastSelectedEpisodeDescription = childNode.synopsis
        m.lastSelectedEpisodeHeader = childNode.title
        m.lastSelectedEpisodeDuration = childNode.duration
        ShowHideDescriptionDialog()
    end if

end sub

sub ShowHideDescriptionDialog()
    if (m.informationPopUpOpen = false) then
        m.seasonDetailGrp.visible = false
        ' Create Dialog'
        m.CustomInformationDialog = CreateObject("roSGNode", "CustomInformationDialog")

        m.CustomInformationDialog.id = "DescriptionDialog"
        m.CustomInformationDialog.textHeader = m.lastSelectedEpisodeHeader
        m.CustomInformationDialog.textDescription = m.lastSelectedEpisodeDescription

        m.top.appendChild(m.CustomInformationDialog)
        'm.Scene.callFunc("hideTopBar")
        m.CustomInformationDialog.SetFocus(true)
        m.CustomInformationDialog.observeField("isBackPressed", "DescriptionDialogBackPressed")
        m.informationPopUpOpen = true
    else
        m.seasonDetailGrp.visible = true
        if (m.CustomInformationDialog <> invalid) then
            m.top.removeChild(m.CustomInformationDialog)
        end if
        'm'.Scene.callFunc("showTopBar")
        SetFocus(m.EpisodesRowListControl)
        m.informationPopUpOpen = false
    end if
end sub

sub DescriptionDialogBackPressed()
    if(m.CustomInformationDialog.isBackPressed = true)
        ShowHideDescriptionDialog()
    end if
end sub

sub OnVideoPlayerStopped()
    if(m.videoOpenState = "WATCHNOW")
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 0
    else if(m.videoOpenState = "EPISODE")
        m.videoPlayerControl.visible = false
        m.EpisodesRowListControl.setFocus(true)
    else
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 1
    end if

    m.videoPlayerControl.lastPositionInSecond = 0
    m.videoPlayerControl.film_id_play = 0
end sub

sub OnSeasonFocusChildChange()
    if((m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain()) and m.rowListAnim)
        ShowSeasonEpisodeDetails()
        m.rowListAnim = false
    end if
end sub

sub OnSeasonSelected()
    seasons = m.SeasonsRowListControl.selectedRowItem
    FillSeasonEpisodes(seasons.episodes)
end sub

sub ShowSeasonEpisodeDetails()
    if m.RowListUpAnimation.control = "start"
        m.RowListUpAnimation.control = "stop"
    end if
    m.RowListDownAnimation.control = "start"
end sub

sub HideSeasonEpisodeDetails()
    if m.RowListDownAnimation.control = "start"
        m.RowListDownAnimation.control = "stop"
    end if
    m.RowListUpAnimation.control = "start"
    m.rowListAnim = true
end sub

sub getSpecificFilmAPI(id as integer)
    m.getFilmData = CreateObject("roSGNode", "ContentServiceAction")
    m.getFilmData.functionName = "GetUserSpecificFilm"
    m.getFilmData.film_id = id
    m.getFilmData.ObserveField("result", "OnGetFilmsSpecificAPIResponse")
    m.getFilmData.control = "RUN"
end sub


sub getSeriesSessionAPI(id as integer)
    m.seriesData = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesData.functionName = "GetUserSeriesSession"
    m.seriesData.series_id = id
    m.seriesData.ObserveField("result", "onSeriesSeasonsResponse")
    m.seriesData.control = "RUN"
end sub


sub getSeriesSessionEpisodeAPI(id as integer)
    m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesDataEpi.functionName = "GetUserSeriesSessionEpisode"
    m.seriesDataEpi.series_id = id
    m.seriesDataEpi.ObserveField("result", "OnGetFilmsSpecificAPIResponse")
    m.seriesDataEpi.control = "RUN"
end sub

sub getUserValidation()
    m.getUserData = CreateObject("roSGNode", "UserServiceAction")
    m.getUserData.functionName = "ValidateUser"
    m.getUserData.ObserveField("result", "OnUserValidate")
    m.getUserData.control = "RUN"
    ' ShowHideLoader(true)
end sub

sub OnUserValidate(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.userReponse = response.data.data
        m.userResponseMemberShip = LCase(m.userReponse.membership_type)
        ShowHideLoader(false)


        sku = m.top.detailData.sku
        isItFilm = m.top.detailData.isfilm
        if not sku = invalid
            if Type(sku) = "roString" or Type(sku) = "string"
                sku = sku.ToInt()
            end if

            if (isItFilm = true)
                getSpecificFilmAPI(sku)
            else
                getSeriesSessionEpisodeAPI(sku)
            end if

        end if
    end if


end sub



' detailResponse
sub OnGetFilmsSpecificAPIResponse(event as dynamic)
    if m.userReponse <> invalid then

        response = event.getData()

        if response.ok = true and response.data <> invalid
            m.detailedResponse = response.data.data
            m.detailed_Is_Paid = m.detailedResponse.is_paid
            m.RegistryInfo = m.RegistryManager.GetUserInfo()[0].subscription_enabled

            if(m.detailedResponse <> invalid)
                final_film_id = 0
                final_series_id = 0
                if(type(m.detailedResponse.sku) = "roString")
                    final_film_id = m.detailedResponse.sku.ToInt()

                else
                    final_film_id = m.detailedResponse.sku

                end if
                if(type(m.detailedResponse.sku) = "roString")
                    final_series_id = m.detailedResponse.sku.ToInt()
                else
                    final_series_id = m.detailedResponse.sku
                end if

                if (m.detailed_Is_Paid = "0" or LCase(m.userResponseMemberShip) <> "none")and (m.detailedResponse.film_location <> "")
                    m.videoPlayerControl.film_id_play = final_film_id
                    m.videoPlayerControl.videoUrl = m.detailedResponse.film_location
                    m.videoPlayerControl.videoName = m.detailedResponse.name
                    m.videoPlayerControl.videoDuration = m.detailedResponse.runtime
                    m.videoPlayerControl.videoStartPosition = 1.1
                    m.videoPlayerControl.videoOpenState = "WATCHNOW"
                    m.videoPlayerControl.isTrailer = false
                    m.videoPlayerControl.visible = true
                    m.videoOpenState = "WATCHNOW"


                else
                    m.Scene.callFunc("ShowSubscriptionView", false)
                end if


                if (m.detailedResponse.is_paid = "0" or LCase(m.userResponseMemberShip) <> "none") and (m.detailedResponse.episode_location <> "")
                    m.videoOpenState = "WATCHNOW"
                    m.videoPlayerControl.film_id_play = final_series_id
                    m.videoPlayerControl.videoUrl = m.detailedResponse.episode_location
                    m.videoPlayerControl.videoName = m.detailedResponse.name

                    m.videoPlayerControl.videoOpenState = "WATCHNOW"
                    m.videoPlayerControl.isTrailer = false
                    m.videoPlayerControl.visible = true
                else
                    m.Scene.callFunc("ShowSubscriptionView", false)
                end if
            else
                m.Scene.callFunc("ShowSelectionView", false, true)
                m.Scene.callFunc("hideTopBar")
            end if
        end if

    else
        m.getFilmData = invalid

    end if
end sub



sub on_bwatchNowBtn_button_pressed()

    getUserValidation()
end sub


sub onSeriesSeasonsResponse(event as dynamic)
    response = event.GetData()
    seriesSeasons = response.data.data
    if seriesSeasons = invalid return


    seasonsFinalData = []
    seasonsData = {}
    if seriesSeasons.season <> invalid then
        seasonId = seriesSeasons.season
        seasonText = "Season " + seasonId

        episodes = []
        if seriesSeasons.episodes <> invalid then
            ' episodes = seriesSeasons.episodes
            for each item in seriesSeasons.episodes

                m.selectedFirstSeasonData = item

                '   seasonsData = {
                '      id: item.id,
                '      title: item.name,
                '      synopsis: item.synopsis,
                '      year: item.release_date,
                '      credit: item.credits,
                '      season: item.season
                ' }

            end for
        end if

        seasonsFinalData.push(seriesSeasons)
        m.SeasonsRowListControl.seasonContent = seasonsFinalData
        FillSeasonEpisodes(m.selectedFirstSeasonData)








        ' if(details.seasons?.Items() <> invalid)
        '     SeasonsFinalData = []
        '     firstTime = true
        '     for each item in details.seasons.Items()
        '         Seasons = []
        '         if(firstTime = true)
        '             m.selectedFirstSeasonData = item.value
        '             firstTime = false
        '         end if
        '         SeasonData = { "title" : item.key, "films" : item.value }
        '         SeasonsFinalData.push(SeasonData)
        '     end for
        ' end if
        ' m.SeasonsRowListControl.seasonContent = SeasonsFinalData
        ' FillSeasonEpisodes(m.selectedFirstSeasonData)

    end if

end sub


sub on_btrailerBtn_button_pressed()
    details = m.top.detailData
    if(details.isFilm = true)
        m.videoPlayerControl.videoUrl = details.trailer_url
        m.videoPlayerControl.videoName = details.title
        m.videoPlayerControl.isTrailer = true
        m.videoPlayerControl.visible = true
        m.videoOpenState = "TRAILER"
    else
        m.videoPlayerControl.videoUrl = details.trailer_url
        m.videoPlayerControl.videoName = details.title
        m.videoPlayerControl.isTrailer = true
        m.videoPlayerControl.visible = true
        m.videoOpenState = "TRAILER"
    end if

end sub

function isUserValid() as boolean
    if(m.RegistryManager.GetUserInfo() <> invalid)
        return true
    end if
    return false
end function

sub OnDetailDataChanged()
    details = m.top.detailData
    ' print "DETAILS DATA .......", details

    m.pVideoImage.uri = details.poster_url
    m.filmTitleLabel.text = UCase(details.title.ToStr())
    m.filmYearLabel.text = details.production_year
    m.filmTimeLabel.text = details.duration.ToStr() + " mins"
    m.filmCreditsLabel.text = details.credits
    m.filmSynopsysLabel.text = details.synopsis
    m.series_production_year = details.production_year
    m.EpisodesRowListControl.EpisodeYear = m.series_production_year
    m.watchNowBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
    m.watchNowBtn.isZoom = "false"
    m.watchNowBtn.translation = "[0,0]"
    m.watchNowBtn.width = "450"
    m.watchNowBtn.height = "80"
    m.watchNowBtn.title = "WATCH NOW"
    m.watchNowBtn.observeField("selected", "on_bwatchNowBtn_button_pressed")
    if(details.trailer_url <> invalid and details.trailer_url <> "")
        m.trailerBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
        m.trailerBtn.isZoom = "false"
        m.trailerBtn.translation = "[0,0]"
        m.trailerBtn.width = "450"
        m.trailerBtn.height = "80"
        m.trailerBtn.title = "TRAILER"
        m.trailerBtn.observeField("selected", "on_btrailerBtn_button_pressed")
    end if
    m.DetailBtnGrp.setFocus(true)
    m.isFilmDetail = details.isFilm

    if(details.isFilm = false)
        getSeriesSessionAPI(details.sku)


        ' if(details?.seasons <> invalid)
        '     SeasonsFinalData = []
        '     seasonsData = {}
        '     firstTime = true
        '     if Type(details.seasons) = "roString" or Type(details.seasons) = "string"
        '         seasonId = details.season


        '        seasonText = seasonId.Replace(/-/g, " ").Replace(/^./, function (x) {
        '          return x.toUpperCase();
        '        });



        '        SeasonsFinalData.push({
        '         id: seasonId,
        '         text: seasonText

        '       });




        '   if (res.data.episodes) {
        '     seasonsData[seasonId] = res.data.episodes.map((e) => {
        '       console.log('what is e', e);
        '       return {
        '         id: e.id,
        '         title: e.name,
        '         // posterUrl: e.poster_url,
        '         synopsis: e.synopsis,
        '         //     duration: e.duration_mins,
        '         year: e.release_date,
        '         credit: e.credits,
        '         season: e.season,
        '         sId,
        '       };
        '     });
        '   }
        ' }

        ' end if


        ' for each item in details.seasons.Items()
        '     Seasons = []
        '     if(firstTime = true)
        '         m.selectedFirstSeasonData = item.value
        '         firstTime = false
        '     end if
        '     SeasonData = { "title" : item.key, "films" : item.value }
        '     SeasonsFinalData.push(SeasonData)
        ' end for

        '  m.SeasonsRowListControl.seasonContent = "SeasonsFinalData"

        ' if(details.seasons?.Items() <> invalid)
        '     SeasonsFinalData = []
        '     firstTime = true
        '     for each item in details.seasons.Items()
        '         Seasons = []
        '         if(firstTime = true)
        '             m.selectedFirstSeasonData = item.value
        '             firstTime = false
        '         end if
        '         SeasonData = { "title" : item.key, "films" : item.value }
        '         SeasonsFinalData.push(SeasonData)
        '     end for
        ' end if
        ' m.SeasonsRowListControl.seasonContent = SeasonsFinalData
        ' FillSeasonEpisodes(m.selectedFirstSeasonData)

    end if
    if(m.Scene.DeeplinkingMediaType = "movie" and m.Scene.DeeplinkingContentID <> invalid and m.Scene.DeeplinkingContentID <> "")
        on_bwatchNowBtn_button_pressed()
        m.Scene.DeeplinkingMediaType = ""
        m.Scene.DeeplinkingContentID = ""
    end if
end sub

sub FillSeasonEpisodes(data as dynamic)
    singleEpisode = []
    if data <> invalid then
        singleEpisode.push(data)
        m.EpisodesRowListControl.episodesContent = singleEpisode
    end if

end sub

sub SetupFonts()
    m.filmTitleLabel.font = m.fonts.Nunitobold40
    m.filmSynopsysLabel.font = m.fonts.NunitoRegular26
    m.filmCreditsLabel.font = m.fonts.NunitoRegular26
    m.filmYearLabel.font = m.fonts.NunitoRegular30
    m.filmTimeLabel.font = m.fonts.NunitoRegular30
    m.filmBulletLabel.font = m.fonts.NunitoRegular30
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "DetailView : Focus child change"
    if(m.top.hasFocus())
        if(m.DetailGrp.opacity > 0)
            m.DetailBtnGrp.setFocus(true)
        else
            m.EpisodesRowListControl.setFocus(true)
        end if
    end if
end sub


function onKeyEvent(key as string, press as boolean) as boolean
    result = false
    if press then
        if key = "up"
            if(m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain())
                SetFocus(m.DetailBtnGrp)
                HideSeasonEpisodeDetails()
            else if(m.EpisodesRowListControl.hasFocus() or m.EpisodesRowListControl.IsInFocusChain())
                SetFocus(m.SeasonsRowListControl)
            end if
            result = true
        else if key = "right"
            result = true
        else if key = "down"
            if(m.DetailBtnGrp.hasFocus() or m.DetailBtnGrp.IsInFocusChain())
                if(m.SeasonsRowListControl <> invalid and m.isFilmDetail = false)
                    SetFocus(m.SeasonsRowListControl)
                end if
            else if(m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain())
                SetFocus(m.EpisodesRowListControl)
            end if
            result = true
        else if key = "left"
            result = true
        end if
    end if
    return result
end function
