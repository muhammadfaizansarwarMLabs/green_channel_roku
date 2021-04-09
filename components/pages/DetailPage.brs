sub init()
    print "DetailPage : Init"

    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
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
end sub

sub SetObservers()
    m.SeasonsRowListControl.observeField("focusedChild","OnSeasonFocusChildChange")
    m.videoPlayerControl.observeField("isVideoPlayerStopped","OnVideoPlayerStopped")
    m.top.observeField("focusedChild","OnFocusedChild")
end sub

sub OnVideoPlayerStopped()
    if(m.videoOpenState = "WATCHNOW")
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 0
    else
        m.videoPlayerControl.visible = false
        m.DetailBtnGrp.setFocus(true)
        m.DetailBtnGrp.manual_focus_index = 1
    end if
end sub

sub OnSeasonFocusChildChange()
    if((m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain()) and m.rowListAnim)
        'ShowSeasonEpisodeDetails()
        'm.rowListAnim = false
    end if
end sub

sub ShowSeasonEpisodeDetails()
    if m.RowListUpAnimation.control = "start"
          m.RowListUpAnimation.control = "stop"
    end if
    m.RowListDownAnimation.control = "start"
end sub

sub on_bwatchNowBtn_button_pressed()
    print "Watch Now Pressed"
    details = m.top.detailData
    if(isUserValid())
        if(details.isFilm = true)
            m.videoPlayerControl.videoUrl = details.film_url
            m.videoPlayerControl.videoName = details.title
            m.videoPlayerControl.visible = true
            m.videoOpenState = "WATCHNOW"
        end if
    else
        m.Scene.callFunc("ShowSelectionPage",false)
        m.Scene.callFunc("hideTopBar")
    end if
end sub


sub on_btrailerBtn_button_pressed()
    print "Trailer Pressed"
    details = m.top.detailData
    if(isUserValid())
        if(details.isFilm = true)
            m.videoPlayerControl.videoUrl = details.trailer_url
            m.videoPlayerControl.videoName = details.title
            m.videoPlayerControl.visible = true
            m.videoOpenState = "TRAILER"
        end if
    else
        m.Scene.callFunc("ShowSelectionPage",false)
        m.Scene.callFunc("hideTopBar")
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
    m.isFilmDetail = true 'details.isFilm
    if(details.isFilm = false)
        if(details.seasons.Items() <> invalid)
            SeasonsFinalData = []
            firstTime = true
            for each item in details.seasons.Items()
                Seasons = []
                if(firstTime = true)
                    selectedSeasonData = item.value
                    firstTime = false
                end if
                SeasonData = { "title" : item.key, "films" : item.value }
                SeasonsFinalData.push(SeasonData)
            end for
        end if
        'm.SeasonsRowListControl.seasonContent = SeasonsFinalData
        'FillSeasonEpisodes(selectedSeasonData)
    end if
end sub

sub FillSeasonEpisodes(data as dynamic)
    print "episodessssssss : " data.episodes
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
        m.DetailBtnGrp.setFocus(true)
    end if

end sub


function onKeyEvent(key as String, press as Boolean) as Boolean

    result = false
    if press then
        print "keyevent DetailPage => " key " "press
        if key = "up"
            if(m.SeasonsRowListControl.hasFocus() or m.SeasonsRowListControl.IsInFocusChain())
                SetFocus(m.DetailBtnGrp)
            end if
            result = true
        else if key = "right"
            result = true
        else if key = "down"
            if(m.DetailBtnGrp.hasFocus() or m.DetailBtnGrp.IsInFocusChain())
                if(m.SeasonsRowListControl <> invalid and m.isFilmDetail=false)
                    SetFocus(m.SeasonsRowListControl)
                end if
            end if
            result = true
        else if key = "left"
            result = true
        end if
    end if
    return result
end function
