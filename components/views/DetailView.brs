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
    m.filmTotalSeasons = m.top.FindNode("filmTotalSeasons")
    m.filmLanguage = m.top.FindNode("filmLanguage")
    m.timeAndYearGrp = m.top.FindNode("timeAndYearGrp")
    m.noEpisodesLabel = m.top.FindNode("noEpisodesLabel")


    m.episodeExpiryDate = m.top.FindNode("episodeExpiryDate")
    m.isFree = m.top.FindNode("isFree")

    m.episodeNo = m.top.FindNode("episodeNo")

    m.filmReleaseDate = m.top.FindNode("filmReleaseDate")
    m.filmBulletLabel = m.top.findNode("filmBulletLabel")

    m.seasonDetailGrp = m.top.findNode("seasonDetailGrp")
    m.videoPlayerControl = m.top.findNode("videoPlayerControl")
    m.DetailGrp = m.top.findNode("DetailGrp")
    m.mainLayout = m.top.findNode("mainLayout")


    m.releaseDate = m.top.findNode("releaseDate")
    m.totalSeasons = m.top.findNode("totalSeasons")
    m.seriesGenres = m.top.findNode("seriesGenres")

end sub

sub SetObservers()
    m.videoPlayerControl.observeField("isVideoPlayerStopped", "OnVideoPlayerStopped")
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

sub OnVideoPlayerStopped()
    if(m.videoOpenState = "WATCHNOW")
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 0
    else if(m.videoOpenState = "EPISODE")
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
    else
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 1
    end if

    m.videoPlayerControl.lastPositionInSecond = 0
    m.videoPlayerControl.film_id_play = 0
end sub




sub getSpecificFilmAPI(id as integer)

    m.getFilmData = CreateObject("roSGNode", "ContentServiceAction")
    m.getFilmData.functionName = "GetUserSpecificFilm"
    m.getFilmData.film_id = id
    m.getFilmData.ObserveField("result", "OnGetFilmsSpecificAPIResponse")
    m.getFilmData.control = "RUN"
end sub


sub getUserValidation()
    m.getUserData = CreateObject("roSGNode", "UserServiceAction")
    m.getUserData.functionName = "ValidateUser"
    m.getUserData.ObserveField("result", "OnUserValidate")
    m.getUserData.control = "RUN"
    ' ShowHideLoader(true)
end sub

sub SetupFonts()
    m.filmTitleLabel.font = m.fonts.Nunitobold40
    m.filmSynopsysLabel.font = m.fonts.NunitoRegular26
    m.filmCreditsLabel.font = m.fonts.NunitoRegular20
    m.filmYearLabel.font = m.fonts.NunitoRegular30
    m.filmTimeLabel.font = m.fonts.NunitoRegular30
    m.filmBulletLabel.font = m.fonts.NunitoRegular30
    m.filmLanguage.font = m.fonts.Nunitobold20
    m.episodeExpiryDate.font = m.fonts.Nunitobold20
    m.filmTotalSeasons.font = m.fonts.Nunitobold20
    m.filmReleaseDate.font = m.fonts.Nunitobold20
    m.episodeExpiryDate.font = m.fonts.Nunitobold20
    m.episodeNo.font = m.fonts.Nunitobold20
    m.isFree.font = m.fonts.Nunitobold26
    m.releaseDate.font = m.fonts.NunitoRegular30
    m.totalSeasons.font = m.fonts.NunitoRegular30
    m.seriesGenres.font = m.fonts.NunitoRegular30

    ' m.seasonsLabel.font = m.fonts.NunitoSemibold36

end sub

sub OnUserValidate(event as dynamic)
    response = event.getData()
    if response.ok = true and response.data <> invalid
        m.userReponse = response.data.data
        m.userResponseMemberShip = LCase(m.userReponse.membership_type)
        ShowHideLoader(false)

        detailedData = m.top.detailData
        sku = detailedData.sku
        isItFilm = detailedData.isfilm
        isEpisode = detailedData.episode_location
        if not sku = invalid
            if Type(sku) = "roString" or Type(sku) = "string"
                sku = sku.ToInt()
            end if

            if (isItFilm = true)
                getSpecificFilmAPI(sku)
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
            m.detailed_Is_Free = m.detailedResponse.is_free
            m.RegistryInfo = m.RegistryManager.GetUserInfo()[0].subscription_enabled

            if(m.detailedResponse <> invalid)
                sku = m.detailedResponse.sku
                if(type(sku) = "roString") or Type(sku) = "string"
                    sku = sku.ToInt()

                end if
                if (m.detailed_Is_Free = "1" or LCase(m.userResponseMemberShip) <> "none") and (m.detailedResponse.film_location <> "" or m.detailedResponse.film_location = invalid)
                    m.videoPlayerControl.film_id_play = sku
                    m.videoPlayerControl.video_sku = sku
                    m.videoPlayerControl.videoUrl = m.detailedResponse.film_location
                    m.videoPlayerControl.videoName = m.detailedResponse.name
                    m.videoPlayerControl.videoContent_type = "film"
                    m.videoPlayerControl.videoDuration = m.detailedResponse.runtime
                    m.videoPlayerControl.videoStartPosition = 1.1
                    m.videoPlayerControl.videoOpenState = "WATCHNOW"
                    m.videoPlayerControl.isTrailer = false
                    m.videoPlayerControl.visible = true
                    m.videoOpenState = "WATCHNOW"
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
    ? "details", details

    if(details.isFilm = true)
        isAvailable = "Paid"
        if details.is_free = "1" then isAvailable = "Free"
        m.pVideoImage.uri = details.poster_url
        m.filmTitleLabel.text = UCase(details.title.ToStr())
        m.filmYearLabel.text = details.production_year
        m.filmTimeLabel.text = details.duration.ToStr() + " mins"
        m.filmSynopsysLabel.text = details.synopsis
        m.filmCreditsLabel.text = details.credits
        m.isFree.text = isAvailable

        m.filmDetailGrp.removeChild(m.filmTotalSeasons)
        m.filmDetailGrp.removeChild(m.filmReleaseDate)
        m.filmDetailGrp.removeChild(m.episodeExpiryDate)
        m.filmDetailGrp.removeChild(m.episodeNo)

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
    else
        isAvailable = "Paid"
        if details.is_free = "1" then isAvailable = "Free"
        m.pVideoImage.uri = details.thumbnail_url
        m.filmTitleLabel.text = UCase(details.name.ToStr())
        m.filmCreditsLabel.text = details.credits
        m.filmSynopsysLabel.text = details.synopsis
        m.filmReleaseDate.text = "Release Date : " + details.release_date
        m.episodeExpiryDate.text = "Expiry Date :  " + details.expiry_date

        m.filmTotalSeasons.text = "Total Seasons : " + details.total_seasons.toStr()

        m.filmLanguage.text = "Language : " + details.language
        m.isFree.text = isAvailable
        m.filmDetailGrp.removeChild(m.episodeNo)
        m.filmDetailGrp.removeChild(m.timeAndYearGrp)
        m.watchNowBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
        m.watchNowBtn.isZoom = "false"
        m.watchNowBtn.translation = "[0,0]"
        m.watchNowBtn.width = "450"
        m.watchNowBtn.height = "80"
        m.watchNowBtn.title = "WATCH NOW"
        m.watchNowBtn.visible = true
        m.DetailBtnGrp.setFocus(true)
        m.isFilmDetail = false
        m.watchNowBtn.observeField("selected", "on_bwatchNowBtn_button_pressed_epi")

    end if

end sub


sub on_bwatchNowBtn_button_pressed_epi(event as dynamic)
    if(event.getData() <> invalid) then
        m.Scene.callFunc("ShowEpisodesView", m.top.detailData, false, "series")
        m.Scene.callFunc("hideTopBar")

    end if
end sub

sub setupColor()
end sub

sub OnFocusedChild()
    if(m.top.hasFocus())
        if(m.DetailGrp.opacity > 0)
            m.DetailBtnGrp.setFocus(true)

        end if
    end if
end sub






