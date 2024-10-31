sub init()
    m.InitConfigs = GlobalGet("InitConfigs")

    m.Scene = m.top.getScene()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")

    m.videoPlayer = m.top.findNode("videoPlayer")
    m.videoPlayer.observeField("state", "OnVideoPlayerStatusChange")


    m.lastPlayError = false

    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()
    m.top.observeField("visible", "onVisibleChange")
    SetupFonts()
    SetupColor()
    SetupAlignmentCenter()
end sub

sub SetupFonts()

end sub

sub SetupColor()
    m.videoPlayer.retrievingBar.filledBarBlendColor = m.theme.PrimaryAccentColor
    m.videoPlayer.trickPlayBar.filledBarBlendColor = m.theme.PrimaryAccentColor
    m.videoPlayer.bufferingBar.filledBarBlendColor = m.theme.PrimaryAccentColor
end sub

sub SetupAlignmentCenter()

end sub

sub onVisibleChange(event as object)
    if m.top.visible = true then
        m.headers = invalid
        m.videoPlayer.observeField("position","OnVideoPositionChanged")
        videoUrl = m.top.videoUrl
        ' PRINT "WHAT IS VIDEO URL..≥.........../..,", videoUrl
        SetupVideo(videoUrl)
        ' if(m.top.film_id_play <> 0)
        '     getVideoPositionAPI(m.top.film_id_play)
        ' else
        '     PlayVideo(0)
        ' end if
        ' TODO:::::  abi mn yaha pay 0 set kia he k jab b video play ho 0sec sy play ho kal kop jab video player ki api chali to isko dynamic krna pr skta HexToAscii.addFields.addFields.addFields. 
            PlayVideo(0)           
 
        '   PlayVideo(m.top.film_id_play)

    end if
end sub

function SetupVideo(streamUrl as string)
    m.lastPlayError = false
    ' Print "[VideoPlayer] [SetupVideo] =====> "streamUrl
    videoContent = createObject("RoSGNode", "ContentNode")
    videoContent.url = streamUrl

    videoContent.title = m.top.videoName
    videoContent.streamformat = "auto"

    videocontent.live = false
    if(m.RegistryManager.GetUserInfo() <> invalid)
        cookieValueString = m.RegistryManager.GetCookies()
        m.videoPlayer.AddHeader("Cookie", cookieValueString)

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
    if (drmProxy <> invalid AND drmProxy <> "")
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

' sub getVideoPositionAPI(id as integer)
'     m.getPositionData = CreateObject("roSGNode", "ContentServiceAction")
'     m.getPositionData.film_id = id
'     m.getPositionData.functionName = "GetUserFilmsSavePosition"
'     m.getPositionData.ObserveField("result", "OnGetVideoPositionAPIResponse")
'     m.getPositionData.control = "RUN"
' end sub

sub OnGetVideoPositionAPIResponse(event as dynamic)
    response = event.getData()
    if response.ok = true AND response.data <> invalid AND response.data.data <> invalid
    
        position_seconds = response.data.data.position_seconds
        progressPercentageValue = (100 *  position_seconds) / (m.top.videoDuration * 60)
        if(progressPercentageValue < 98)
            PlayVideo(position_seconds)
        else
            PlayVideo(0)
        end if
    else
        PlayVideo(0)
    end if
    m.getPositionData = invalid
end sub

sub PlayVideo(position as integer)
    if(position > 0 and m.top.isTrailer = false)
        m.videoPlayer.seek = position
    end if
    m.videoPlayer.control = "play"
    m.videoPlayer.setFocus(true)
end sub

' sub OnVideoPositionChanged(event as object)
'     m.videoPos = event.getData() \ 1
'     if(m.top.film_id_play <> 0)
'         if(Cint(m.videoPos) MOD m.InitConfigs.videoInterval = 0)
'             print "Position : "Cint(m.videoPlayer.position)
'             saveVideoPositionAPI(m.top.film_id_play,Cint(m.videoPos))
'         end if
'     end if
' end sub

sub OnVideoPlayerStatusChange(event as dynamic)
    videoStatus = event.GetData()
    m.lastVideoStatus = videoStatus
    if videoStatus = "finished" then
      if m.top.videoUrl <> invalid  Then
          m.top.lastPositionInSecond = m.videoPlayer.duration
        '   if(m.top.film_id_play <> 0)
        '       saveVideoPositionAPI(m.top.film_id_play,m.videoPlayer.duration)
        '   end if
          ClosePlayer()
      end if

    else if videoStatus = "error"
        ' print"Inside error"
        ' print "errorCode : " m.videoPlayer.errorCode
        ' print "errorMsg : " m.videoPlayer.errorMsg
        ' print "errorStr : " m.videoPlayer.errorStr
        ' print "errorInfo : " m.videoPlayer.errorInfo
        ClosePlayer()
    else if videoStatus ="paused"
        ' print"Video paused : "m.videoPlayer.position
        ' if(m.top.film_id_play <> 0)
        '     saveVideoPositionAPI(m.top.film_id_play,Cint(m.videoPlayer.position))
        ' end if
    end if
end sub

' sub saveVideoPositionAPI(id as integer, position_seconds as integer)
'     if m.savePositionDataTask <> invalid Then
'         m.savePositionDataTask.control = "stop"
'     end if
'     m.savePositionDataTask = CreateObject("roSGNode", "ContentServiceAction")
'     m.savePositionDataTask.film_id = id
'     m.savePositionDataTask.position_seconds = position_seconds
'     m.savePositionDataTask.functionName = "SetUserFilmsSavePosition"
'     m.savePositionDataTask.ObserveField("result", "OnSaveVideoPositionAPIResponse")
'     m.savePositionDataTask.control = "RUN"
' end sub

' sub OnSaveVideoPositionAPIResponse(event as dynamic)
'     print "OnSaveVideoPositionAPIResponse : "
'     response = event.getData()
'     if response.ok = true AND response.data <> invalid
'         print"success"
'     else
'         print"failed"
'     end if
'     m.savePositionDataTask = invalid
' end sub

Sub ClosePlayer()
    m.videoPlayer.unobserveField("position")
    m.top.videoUrl = invalid
    m.videoPlayer.visible = false
    m.videoPlayer.control = "stop"
    m.videoPlayer.content = invalid
    m.top.isVideoPlayerStopped = true
    m.top.videoStartPosition = 0
end Sub

function OnDeletePage(event as dynamic)
    if event.GetData() Then
  	ClosePlayer()
    end if
end function


function onKeyEvent(key as String, press as Boolean) as Boolean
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
            ' if(m.top.film_id_play <> 0)
            '     saveVideoPositionAPI(m.top.film_id_play,Cint(m.videoPlayer.position))
            ' end if
            ClosePlayer()
            result = true
        else if key = "down" or key = "up" or key = "left" or key = "right" then
              result = true
        end if
    end if
    return result

end function
