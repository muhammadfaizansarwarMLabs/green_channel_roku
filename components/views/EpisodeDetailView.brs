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

sub SetupFonts()

    m.filmLanguage.font = m.fonts.Nunitobold20
    m.filmCreditsLabel.font = m.fonts.NunitoRegular20
    m.filmSynopsysLabel.font = m.fonts.NunitoRegular26
    m.episodeExpiryDate.font = m.fonts.Nunitobold20
    m.filmTitleLabel.font = m.fonts.Nunitobold40
    m.filmReleaseDate.font = m.fonts.Nunitobold20
    m.isFree.font = m.fonts.Nunitobold26
    m.episodeNo.font = m.fonts.Nunitobold20

end sub

sub SetControls()
    m.DetailBtnGrp = m.top.findNode("DetailBtnGrp")
    m.pVideoImage = m.top.findNode("pVideoImage")
    m.filmReleaseDate = m.top.FindNode("filmReleaseDate")
    m.isFree = m.top.FindNode("isFree")
    m.filmTitleLabel = m.top.findNode("filmTitleLabel")
    m.episodeExpiryDate = m.top.FindNode("episodeExpiryDate")
    m.episodeNo = m.top.FindNode("episodeNo")
    m.filmSynopsysLabel = m.top.findNode("filmSynopsysLabel")
    m.filmCreditsLabel = m.top.findNode("filmCreditsLabel")
    m.filmLanguage = m.top.FindNode("filmLanguage")
    m.DetailGrp = m.top.findNode("DetailGrp")
    m.videoPlayerControl = m.top.findNode("videoPlayerControl")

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

sub getUserValidation()
    m.getUserData = CreateObject("roSGNode", "UserServiceAction")
    m.getUserData.functionName = "ValidateUser"
    m.getUserData.ObserveField("result", "OnUserValidate")
    m.getUserData.control = "RUN"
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

        end if
        if (isEpisode <> invalid) then
            'code here for play
            if(isUserValid())
                if((m.RegistryManager.GetUserInfo()[0].subscription_enabled = true or detailedData.is_free = "1") and (isEpisode <> "" or isEpisode = invalid)) 'or m.Scene.hasRokuAccess = true)
                    m.videoPlayerControl.film_id_play = detailedData.sku
                    m.videoPlayerControl.videoUrl = detailedData.episode_location
                    m.videoPlayerControl.videoEpisode_number = detailedData.episode_number
                    m.videoPlayerControl.videoSeason = detailedData.season
                    m.videoPlayerControl.video_sku = detailedData.series_sku
                    m.videoPlayerControl.videoContent_type = "episode"
                    m.videoPlayerControl.videoName = detailedData.name
                    m.videoPlayerControl.videoDuration = detailedData.runtime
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
        end if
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
    if (details.episode_location <> invalid and details.episode_number <> invalid)

        isAvailable = "Paid"
        if details.is_free = "1" then isAvailable = "Free"
        m.pVideoImage.uri = details.thumbnail_url
        m.filmTitleLabel.text = UCase(details.name.ToStr())
        m.filmCreditsLabel.text = details.credits
        m.filmSynopsysLabel.text = details.synopsis
        m.filmReleaseDate.text = "Release Date : " + details.release_date
        m.filmLanguage.text = "Language : " + details.language
        m.episodeNo.text = "Episode No :  " + details.episode_number
        m.episodeExpiryDate.text = "Expiry Date :  " + details.expiry_date
        m.isFree.text = isAvailable
        m.watchNowBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
        m.watchNowBtn.isZoom = "false"
        m.watchNowBtn.translation = "[0,0]"
        m.watchNowBtn.width = "450"
        m.watchNowBtn.height = "80"
        m.watchNowBtn.title = "WATCH NOW"
        m.watchNowBtn.observeField("selected", "on_bwatchNowBtn_button_pressed")
        m.DetailBtnGrp.setFocus(true)

    end if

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


