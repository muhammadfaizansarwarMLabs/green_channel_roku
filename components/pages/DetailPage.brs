sub init()
    print "DetailPage : Init"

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
    m.SeasonsRowListControl.observeField("focusedChild","OnSeasonFocusChildChange")
    m.SeasonsRowListControl.observeField("selectedRowItem","OnSeasonSelected")
    m.videoPlayerControl.observeField("isVideoPlayerStopped","OnVideoPlayerStopped")
    m.EpisodesRowListControl.observeField("rowItemSelected","OnEpisodeSelected")
    m.top.observeField("focusedChild","OnFocusedChild")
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
        m.mainScenePreloader.translation="[880, 540]"
        m.mainScenePreloaderLbl.translation="[0, 600]"
    end if
end sub

sub OnEpisodeSelected(event as dynamic)
    m.EpisodeIndexData = event.getData()
    childRow = m.EpisodesRowListControl.content.getChild(m.EpisodeIndexData[0])
    childNode = childRow.getChild(m.EpisodeIndexData[1])
    if(childNode.selectionStatus = 0)
        if(isUserValid())
            if(m.RegistryManager.GetUserInfo().subscription_enabled = true or m.Scene.hasRokuAccess = true)
                print"EPISODE ID: " childNode
                m.videoPlayerControl.film_id_play = childNode.id.ToInt()
                m.videoPlayerControl.videoUrl = childNode.film_url
                m.videoPlayerControl.videoName = childNode.title
                m.videoPlayerControl.videoDuration = childNode.duration
                m.videoPlayerControl.videoOpenState = "EPISODE"
                m.videoPlayerControl.isTrailer = false
                m.videoPlayerControl.visible = true
                m.videoOpenState = "EPISODE"
            else
                m.Scene.callFunc("ShowSubscriptionPage",false)
                m.Scene.callFunc("hideTopBar")
            end if
        else
            m.Scene.callFunc("ShowSelectionPage", false, true)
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
      m.CustomInformationDialog.observeField("isBackPressed","DescriptionDialogBackPressed")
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
    print "lastpositioninsecond: "m.videoPlayerControl.lastPositionInSecond
    print"videoPlayerControl.film_id_play : "m.videoPlayerControl.film_id_play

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
    'print "seasons : "seasons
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

sub on_bwatchNowBtn_button_pressed()
    print "Watch Now Pressed"
    details = m.top.detailData
    if(isUserValid())
        if(m.RegistryManager.GetUserInfo().subscription_enabled = true or m.Scene.hasRokuAccess = true)
            if(details.isFilm = true)
                final_film_id = 0
                if(type(details.id) = "roString")
                    final_film_id = details.id.ToInt()
                else
                    final_film_id = details.id
                end if
                m.videoPlayerControl.film_id_play = final_film_id
                m.videoPlayerControl.videoUrl = details.film_url
                m.videoPlayerControl.videoName = details.title
                m.videoPlayerControl.videoDuration = details.duration
                m.videoPlayerControl.videoOpenState = "WATCHNOW"
                m.videoPlayerControl.isTrailer = false
                m.videoPlayerControl.visible = true
                m.videoOpenState = "WATCHNOW"
                'getVideoPositionAPI(final_film_id)
            else
                print"FILM ID : " type(m.selectedFirstSeasonData.episodes[0].id)
                if(type(m.selectedFirstSeasonData.episodes[0].id) = "roString")
                    final_film_id = m.selectedFirstSeasonData.episodes[0].id.ToInt()
                else
                    final_film_id = m.selectedFirstSeasonData.episodes[0].id
                end if
                m.videoOpenState = "WATCHNOW"
                m.videoPlayerControl.film_id_play = final_film_id
                m.videoPlayerControl.videoUrl = m.selectedFirstSeasonData.episodes[0].film_url
                m.videoPlayerControl.videoName = m.selectedFirstSeasonData.episodes[0].title
                m.videoPlayerControl.videoDuration = m.selectedFirstSeasonData.episodes[0].duration_mins
                m.videoPlayerControl.videoOpenState = "WATCHNOW"
                m.videoPlayerControl.isTrailer = false
                m.videoPlayerControl.visible = true

                'getVideoPositionAPI(final_film_id)
            end if
        else
            m.Scene.callFunc("ShowSubscriptionPage",false)
            m.Scene.callFunc("hideTopBar")
        end if
    else
        m.Scene.callFunc("ShowSelectionPage", false, true)
        m.Scene.callFunc("hideTopBar")
    end if
end sub


sub on_btrailerBtn_button_pressed()
    print "Trailer Pressed"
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

function isUserValid() as Boolean
    if(m.RegistryManager.GetUserInfo() <> invalid)
        return true
    end if
    return false
end function

sub OnDetailDataChanged()
    details = m.top.detailData
    m.pVideoImage.uri = details.poster_url
    m.filmTitleLabel.text = UCase(details.title.ToStr())
    m.filmYearLabel.text = details.production_year
    m.filmTimeLabel.text = details.duration.Tostr() +" min"
    m.filmSynopsysLabel.text = details.synopsis
    m.series_production_year = details.production_year
    m.EpisodesRowListControl.EpisodeYear = m.series_production_year
    m.watchNowBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
    m.watchNowBtn.isZoom="false"
    m.watchNowBtn.translation = "[0,0]"
    m.watchNowBtn.width="450"
    m.watchNowBtn.height="80"
    m.watchNowBtn.title = "WATCH NOW"
    m.watchNowBtn.observeField("selected", "on_bwatchNowBtn_button_pressed")
    if(details.trailer_url <> invalid and details.trailer_url <> "")
        m.trailerBtn = m.DetailBtnGrp.CreateChild("RectangularButton")
        m.trailerBtn.isZoom="false"
        m.trailerBtn.translation = "[0,0]"
        m.trailerBtn.width="450"
        m.trailerBtn.height="80"
        m.trailerBtn.title = "TRAILER"
        m.trailerBtn.observeField("selected", "on_btrailerBtn_button_pressed")
    end if
    m.DetailBtnGrp.setFocus(true)
    m.isFilmDetail = details.isFilm
    if(details.isFilm = false)
        if(details.seasons.Items() <> invalid)
            SeasonsFinalData = []
            firstTime = true
            for each item in details.seasons.Items()
                Seasons = []
                if(firstTime = true)
                    m.selectedFirstSeasonData = item.value
                    firstTime = false
                end if
                SeasonData = { "title" : item.key, "films" : item.value }
                SeasonsFinalData.push(SeasonData)
            end for
        end if
        m.SeasonsRowListControl.seasonContent = SeasonsFinalData
        FillSeasonEpisodes(m.selectedFirstSeasonData)
    end if
    if(m.Scene.DeeplinkingMediaType ="movie" AND m.Scene.DeeplinkingContentID <> invalid AND m.Scene.DeeplinkingContentID <> "")
        on_bwatchNowBtn_button_pressed()
        m.Scene.DeeplinkingMediaType = ""
        m.Scene.DeeplinkingContentID = ""
    end if
end sub

sub FillSeasonEpisodes(data as dynamic)
    m.EpisodesRowListControl.episodesContent = data.episodes
end sub

sub SetupFonts()
    m.filmTitleLabel.font = m.fonts.Nunitobold40
    m.filmSynopsysLabel.font = m.fonts.NunitoRegular26
    m.filmYearLabel.font = m.fonts.NunitoRegular30
    m.filmTimeLabel.font = m.fonts.NunitoRegular30
    m.filmBulletLabel.font = m.fonts.NunitoRegular30
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "DetailPage : Focus child change"
    if(m.top.hasFocus())
        if(m.DetailGrp.opacity > 0)
            m.DetailBtnGrp.setFocus(true)
        else
            m.EpisodesRowListControl.setFocus(true)
        end if
    end if

end sub


function onKeyEvent(key as String, press as Boolean) as Boolean

    result = false
    if press then
        print "keyevent DetailPage => " key " "press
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
                if(m.SeasonsRowListControl <> invalid and m.isFilmDetail=false)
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
