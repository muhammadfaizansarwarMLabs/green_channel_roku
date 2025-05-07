
sub init()
    m.InitConfigs = GlobalGet("InitConfigs")

    m.Scene = m.top.getScene()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")

    m.videoPlayer = m.top.findNode("videoPlayer")
    m.videoPlayer.observeField("state", "OnVideoPlayerStatusChange")

    m.totalWatchedSeconds = 0 ' Track total watched seconds
    m.timerInterval = 60 ' Timer interval in seconds
    m.timerElapsedTime = 0 ' Initialize elapsed time to 0
    m.isTimerRunning = false ' Track if the timer is running

    m.lastPlayError = false
    m.isPlaybackStarted = false

    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()
    m.top.observeField("visible", "onVisibleChange")
    SetupFonts()
    SetupColor()
    SetupAlignmentCenter()
end sub

sub SetupFonts()
    ' Your font setup code here
end sub

sub SetupColor()
    m.videoPlayer.retrievingBar.filledBarBlendColor = m.theme.PrimaryAccentColor
    m.videoPlayer.trickPlayBar.filledBarBlendColor = m.theme.PrimaryAccentColor
    m.videoPlayer.bufferingBar.filledBarBlendColor = m.theme.PrimaryAccentColor
end sub

sub SetupAlignmentCenter()
    ' Your alignment setup code here
end sub

sub onVisibleChange(event as object)
    if m.top.visible = true then
        m.headers = invalid
        m.videoPlayer.observeField("position", "OnVideoPositionChanged")
        videoUrl = m.top.videoUrl
        SetupVideo(videoUrl)
        PlayVideo(0)

    end if
end sub

function SetupVideo(streamUrl as string)
    m.lastPlayError = false
    videoContent = createObject("RoSGNode", "ContentNode")
    videoContent.url = streamUrl

    videoContent.title = m.top.videoName
    videoContent.streamformat = "auto"

    videocontent.live = false
    if(m.RegistryManager.GetUserInfo() <> invalid)
        cookieValueString = m.RegistryManager.GetCookies()
        m.videoPlayer.AddHeader("Cookie", cookieValueString)
        m.videoPlayer.AddHeader("TGC-API-Authorization", "49fea825d63188d87b8f3ee0d961482a")
    else
        cookieValueString = m.RegistryManager.GetGuestCookies()
        m.videoPlayer.AddHeader("Cookie", cookieValueString)
    end if

    length = Len(streamUrl)
    mpdPos = Instr(1, streamUrl, ".mpd")

    ' TODO: take this from API'
    drmProxy = GlobalGet("drmProxy")

    m.VideoStreamLicenseUrl = ""
    if (drmProxy <> invalid and drmProxy <> "")
        m.VideoStreamLicenseUrl = drmProxy
    end if

    ' Check if stream is MPD that means its DRM stream'
    if ((mpdPos = (length - 3)) and m.VideoStreamLicenseUrl <> "")
        drmParams = {
            keySystem: "Widevine"
            licenseServerURL: m.VideoStreamLicenseUrl
        }
        videoContent.drmParams = drmParams
    end if

    m.videoPlayer.enableTrickPlay = true
    m.videoPlayer.visible = true
    m.videoPlayer.content = videoContent
end function

sub PlayVideo(position as integer)
    if(position > 0 and m.top.isTrailer = false)
        m.videoPlayer.seek = position
    end if
    m.videoPlayer.control = "play"

    m.videoPlayer.setFocus(true)

end sub

sub OnVideoPlayerStatusChange(event as dynamic)
    m.videoStatus = event.GetData()
    m.lastVideoStatus = m.videoStatus
    if m.videoStatus = "finished" and m.top.isTrailer = false then
        if m.top.videoUrl <> invalid and m.top.isTrailer = false then
            m.top.lastPositionInSecond = m.videoPlayer.duration
            ClosePlayer()
        end if
        StopTimer()
    else if m.videoStatus = "finished" and m.top.isTrailer = true then

        ClosePlayer()

    else if m.videoStatus = "error" and m.top.isTrailer = false

        if m.top.videoUrl <> invalid and m.top.isTrailer = false then
            m.top.lastPositionInSecond = m.videoPlayer.position
        end if
        StopTimer()
        print"Inside error"
        ClosePlayer()
    else if m.videoStatus = "error" and m.top.isTrailer = true
        ClosePlayer()

    else if m.videoStatus = "buffering" or m.videoStatus = "stopped" and m.top.isTrailer = false
        ' Handle buffering/stopped states - pause timer but don't close player
        PauseTimer()

    else if m.videoStatus = "paused" and m.top.isTrailer = false
        PauseTimer()

    else if m.videoStatus = "playing" and m.top.isTrailer = false

        if m.isPlaybackStarted = false and m.top.isTrailer = false
            callStartViewerAPI()
            m.isPlaybackStarted = true
        end if
        StartTimer()
    end if
end sub


sub callStartViewerAPI()
    m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesDataEpi.functionName = "GetUserViewerShipStart"
    m.seriesDataEpi.sku = m.top.video_sku
    m.seriesDataEpi.seasonNo = m.top.videoSeason
    m.seriesDataEpi.episodeNo = m.top.videoEpisode_number
    m.seriesDataEpi.position = 0
    m.seriesDataEpi.duration = m.videoPlayer.duration
    m.seriesDataEpi.content_type = m.top.videoContent_type

    m.seriesDataEpi.ObserveField("result", "OnGetUserViewerShipStartAPIResponse")
    m.seriesDataEpi.control = "RUN"
end sub


sub OnGetUserViewerShipStartAPIResponse(event as dynamic)
    m.sessionId = event.GetData().data.data.session_id

end sub

sub StartTimer()
    print "timer start"
    if m.isTimerRunning = false
        m.isTimerRunning = true
        m.timerTask = CreateObject("roSGNode", "TimerTask")
        m.timerTask.timerInterval = m.timerInterval
        m.timerTask.timerElapsedTime = m.timerElapsedTime
        m.timerTask.observeField("fire", "callUpdateViewerAPI")
        m.timerTask.control = "RUN"
    end if
end sub

sub PauseTimer()
    if m.isTimerRunning
        m.isTimerRunning = false
        if m.timerTask <> invalid
            m.timerElapsedTime = m.timerTask.timerElapsedTime
            m.timerTask.control = "STOP"
            m.timerTask = invalid
        end if
    end if
end sub

sub StopTimer()
    m.isTimerRunning = false
    m.timerElapsedTime = 0
    if m.timerTask <> invalid
        m.timerElapsedTime = m.timerTask.timerElapsedTime
        m.timerTask.control = "STOP"
        m.timerTask = invalid
    end if

end sub

sub callUpdateViewerAPI()
    if m.isTimerRunning
        m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
        m.seriesDataEpi.functionName = "GetUserViewerShipUpdate"
        m.seriesDataEpi.position = m.videoPlayer.position
        m.seriesDataEpi.sessionId = m.sessionId
        m.seriesDataEpi.watchedSecond = m.timerInterval
        m.seriesDataEpi.ObserveField("result", "OnGetUserViewerShipUpdateAPIResponse")
        m.seriesDataEpi.control = "RUN"
        m.timerTask.fire = false

    end if
end sub

sub OnGetUserViewerShipUpdateAPIResponse(event as dynamic)
    m.total_watched_seconds = event.GetData().data.data.total_watched_seconds
    m.completed = event.GetData().data.data.completed
    ? " update timer", m.total_watched_seconds

end sub


sub callEndViewerAPI()

    if m.timerTask <> invalid and m.timerTask.timerElapsedTime <> invalid
        if m.total_watched_seconds = invalid
            m.finalWatchedSec = m.timerTask.timerElapsedTime
        else
            m.finalWatchedSec = m.total_watched_seconds
        end if
    else if m.timerTask = invalid or m.timerTask.timerElapsedTime = invalid
        if m.total_watched_seconds <> invalid
            m.finalWatchedSec = m.total_watched_seconds
        else
            m.finalWatchedSec = Cint(m.videoPlayer.position)
        end if
    end if

    m.seriesDataEpi = CreateObject("roSGNode", "ContentServiceAction")
    m.seriesDataEpi.functionName = "GetUserViewerShipEnd"
    m.seriesDataEpi.position = m.videoPlayer.position
    m.seriesDataEpi.sessionId = m.sessionId
    m.seriesDataEpi.watchedSecond = m.finalWatchedSec
    m.seriesDataEpi.ObserveField("result", "OnGetUserViewerShipEndAPIResponse")
    m.seriesDataEpi.control = "RUN"

end sub

sub OnGetUserViewerShipEndAPIResponse(event as dynamic)
    print " finally the report of fininsh call::::::::::::::::::::::", event.GetData().data.data
end sub

sub ClosePlayer()
    ' Unobserve fields and clean up player
    m.videoPlayer.unobserveField("position")
    m.top.videoUrl = invalid
    m.videoPlayer.visible = false
    m.videoPlayer.control = "stop"
    m.videoPlayer.content = invalid
    m.top.isVideoPlayerStopped = true
    m.top.videoStartPosition = 0
    m.isPlaybackStarted = false
    if m.sessionId <> invalid and m.sessionId <> ""
        callEndViewerAPI()
    end if
    StopTimer()
end sub

function OnDeletePage(event as dynamic)
    if event.GetData() then
        ClosePlayer()
    end if
end function

function onKeyEvent(key as string, press as boolean) as boolean
    result = false
    if press
        if key = "OK" or key = "play" then
            if m.videoPlayer.state = "playing" then
                m.videoPlayer.control = "pause"
            else
                m.videoPlayer.control = "resume"
            end if
        else if key = "back"
            m.top.lastPositionInSecond = Cint(m.videoPlayer.position)
            ClosePlayer()
            result = true
        else if key = "down" or key = "up" or key = "left" or key = "right" then
            result = true
        end if
    end if
    return result
end function
