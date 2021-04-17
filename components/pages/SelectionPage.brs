sub init()
    print "SelectionPage : Init"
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
end sub

sub SetControls()
    m.SelectionButtonGroup = m.top.findNode("SelectionButtonGroup")
    m.SelectionButtonGroup.setFocus(true)

    m.BrowseBtnGrp = m.top.findNode("BrowseBtnGrp")

    m.bBrowseBtn = m.top.findNode("browseBtn")
    m.bBrowseBtn.title = "BROWSE CONTENT"

    m.bFreeForBtn = m.top.findNode("freeForBtn")
    m.bFreeForBtn.title = "SUBSCRIBE NOW"

    m.bLoginBtn = m.top.findNode("loginBtn")
    m.bLoginBtn.title = "SIGN IN"

end sub

sub SetObservers()
    m.bBrowseBtn.observeField("selected", "on_bBrowseBtn_button_pressed")
    m.bFreeForBtn.observeField("selected", "on_bFreeForBtn_button_pressed")
    m.bLoginBtn.observeField("selected", "on_bLoginBtn_button_pressed")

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

sub on_bBrowseBtn_button_pressed()
    print"browse"
    CallGuestAPI()
    'm.Scene.callFunc("DeleteControls")
    'm.Scene.callFunc("CreateTopBar")
    'm.Scene.callFunc("ShowHomePage",true)
    'm.RegistryManager.SaveOpenMode("BROWSE")
end sub

sub CallGuestAPI()
    ShowHideLoader(true)
    m.enterWithGuest = CreateObject("roSGNode", "UserServiceAction")
    m.enterWithGuest.functionName = "GuestUser"
    m.enterWithGuest.ObserveField("result", "OnGuestAPIResponse")
    m.enterWithGuest.control = "RUN"
end sub

sub OnGuestAPIResponse(event as dynamic)
    print "OnGuestAPIResponse : "
    response = event.getData()
    if response.ok = true AND response.data <> invalid
        print "success response API: "
        m.headers = response.headers
        SetCookieToRegistry()
        m.RegistryManager.SaveOpenMode("BROWSE")
        m.Scene.callFunc("DeleteControls")
        m.Scene.callFunc("CreateTopBar")
        m.Scene.callFunc("ShowHomePage",true)
    else

    end if
    ShowHideLoader(false)
    m.enterWithGuest = invalid
end sub

function SetCookieToRegistry()
    cookieValueString = ""

    For each item in m.headers
        if item["set-cookie"] <> invalid then
          cookieValue = GetCookieObject(item["set-cookie"])
          if cookieValue <> invalid then
            cookieValueString = cookieValueString+cookieValue
          end if
        end if
    End For
    if cookieValueString <> invalid and cookieValueString <> "" then
        print "---------- SetHeaderAndSave -----" 
        m.RegistryManager.SaveGuestCookies(cookieValueString)
        GlobalSet("guestCookie",cookieValueString)
    end if

end function

function GetCookieObject(cookie as dynamic) as string
  cookieValue = cookie.split(";")

  For each item in cookieValue
    cookieKeyValue = item.split("=")
    if cookieKeyValue.count() > 1 then
      key = cookieKeyValue[0].trim()
      value = cookieKeyValue[1].trim()
      if(key = "CloudFront-Policy" or key = "CloudFront-Signature" or key = "CloudFront-Key-Pair-Id" or key = "wordpress_logged_in_2295037acc3982a92b8e33b11be5ebaf") then
          return Key+"="+value+"; "
      end if
    end if
  End For

  return ""
end function

sub on_bLoginBtn_button_pressed()
  'm.top.selectedButton = 1
  print"Login Pressed"
  m.Scene.callFunc("ShowLoginPage", false)
end sub


sub on_bFreeForBtn_button_pressed()
    m.Scene.callFunc("ShowSubscriptionPage",false)
end sub

sub SetupFonts()

end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "SelectionPage : Focus child change"
    if(m.top.hasFocus())
        m.SelectionButtonGroup.setFocus(true)
    end if

end sub


function onKeyEvent(key as String, press as Boolean) as Boolean
    result = false
    if press then
        print "keyevent SelectionPage => " key " "press

        if key = "up"
            if(m.SelectionButtonGroup.hasFocus() or m.SelectionButtonGroup.IsInFocusChain())
                m.BrowseBtnGrp.setFocus(true)
                result = true
            end if
            result = true
        else if key = "right"

        else if key = "down"
            if(m.BrowseBtnGrp.hasFocus() or m.BrowseBtnGrp.IsInFocusChain())
                m.SelectionButtonGroup.setFocus(true)
                result = true
            end if
            result = true
        end if
    end if
    return result
end function
