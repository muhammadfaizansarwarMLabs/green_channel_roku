sub init()
    print "[VideoPlayer] [Init]"
    m.InitConfigs = GlobalGet("InitConfigs")

    m.Scene = m.top.getScene()

    m.theme = GlobalGet("Theme")
    m.fonts = GlobalGet("Fonts")

    m.videoUrl = invalid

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
        m.videoUrl = invalid
        videoUrl = m.top.videoUrl
        PlayVideo(videoUrl)
    end if
end sub

sub OnVideoPlayerStatusChange(event as dynamic)
    videoStatus = event.GetData()
    m.lastVideoStatus = videoStatus
    if videoStatus = "finished" then
      if m.top.videoUrl <> invalid  Then
          ClosePlayer()
      end if

    else if videoStatus = "error"
        print"Inside error"
        ClosePlayer()
    end if
end sub

Sub ClosePlayer()

  m.top.videoUrl = invalid
  m.videoPlayer.visible = false
  m.videoPlayer.control = "stop"
  m.videoPlayer.content = invalid
  m.top.isVideoPlayerStopped = true

end Sub

function PlayVideo(streamUrl as string)
    m.lastPlayError = false
    Print "[VideoPlayer] [PlayVideo] =====> "PlayVideo
    videoContent = createObject("RoSGNode", "ContentNode")
    videoContent.url = streamUrl
    videoContent.title = m.top.videoName
    videoContent.streamformat = "auto"

    videocontent.live = false

    cookieValueString = m.RegistryManager.GetCookies()
    m.videoPlayer.AddHeader("Cookie", cookieValueString)
    m.videoPlayer.enableTrickPlay = true
    m.videoPlayer.visible = true
    m.videoPlayer.content = videoContent
    m.videoPlayer.control = "play"
    m.videoPlayer.setFocus(true)


end function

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
                m.currentPlayTitleGrp.visible = true
                m.videoPlayer.control = "pause"
            else
                m.currentPlayTitleGrp.visible = false
                m.videoPlayer.control = "resume"
            end if
        else if key = "back"
            ClosePlayer()
            result = true
        else if key = "down" or key = "up" or key = "left" or key = "right" then
              result = true
        end if
    end if
    return result

end function
