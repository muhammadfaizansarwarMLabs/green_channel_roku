sub init()
    print "ErrorDialog : Init"
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.informationMainLabel = m.top.findNode("informationMainLabel")
    m.descriptionLabel = m.top.findNode("descriptionLabel")
    m.TryAgainBtnGrp = m.top.findNode("TryAgainBtnGrp")
    m.TryAgainBtnGrp.setFocus(true)
    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()

    m.yesBtn = m.top.findNode("yesBtn")
    m.yesBtn.title = "YES"
    m.yesBtn.observeField("selected", "on_byesBtn_button_pressed")
    m.noBtn = m.top.findNode("noBtn")
    m.noBtn.title = "NO"
    m.noBtn.observeField("selected", "on_bnoBtn_button_pressed")

    CreateBusySpinnerControls()
    SetupFonts()
    setupColor()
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

sub on_byesBtn_button_pressed()
    print "yes pressed."
    CallLogoutAPI()
end sub

sub CallLogoutAPI()
    ShowHideLoader(true)
    m.CallLogout = CreateObject("roSGNode", "UserServiceAction")
    m.CallLogout.functionName = "LogoutUser"
    m.CallLogout.ObserveField("result", "OnLogoutAPIResponse")
    m.CallLogout.control = "RUN"
end sub

sub OnLogoutAPIResponse(event as dynamic)
    print "OnLoginAPIResponse : "
    response = event.getData()

    if response.ok = true AND response.data <> invalid
        print "Logout Success"
    else
        print "Logout Failed"
    end if

    m.RegistryManager.ClearUserInfo()
    m.RegistryManager.ClearCookies()
    m.Scene.callFunc("ShowSelectionView",true)
    m.Scene.callFunc("DeleteControls")

    ShowHideLoader(false)
    m.CallLogout = invalid
end sub

sub on_bnoBtn_button_pressed()
    parentObj = m.top.getParent()
    parentObj.callFunc("ShowHideLogoutConfirmationDialog")
end sub

sub SetupFonts()
    m.informationMainLabel.font = m.fonts.NunitoExtrabold50
    m.informationMainLabel.text = "SIGN OUT"
    m.descriptionLabel.font = m.fonts.NunitoRegular26
    m.descriptionLabel.text = "You will need to sign back in to enjoy The Green Channel TV contents. Are you sure you want to sign out?"
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "ErrorDialog : Focus child change"
    if(m.top.hasFocus())
        m.TryAgainBtnGrp.setFocus(true)
    end if
end sub


function onKeyEvent(key as String, press as Boolean) as Boolean
    print "keyevent ErrorDialog => " key " "press
    result = false
    if press then
        if key = "ok"

        else if key = "right" or key = "left" or key = "up" or key = "down"
            result = true
        else if key = "back"
            m.top.isBackPressed = true
            result = true

        end if
    end if
    return result
end function
