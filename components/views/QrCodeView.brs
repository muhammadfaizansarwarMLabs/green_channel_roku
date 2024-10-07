sub init()
    SetLocals()
    SetControls()
    CreateBusySpinnerControls()
    SetObservers()
 end sub


sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")

    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager =  CreateRegistryManager()
    
    'informatio dialog'
    m.informationPopUpOpen = false
    m.errorPopUpOpen = false
end sub


sub SetControls()
    m.qrMainGroup = m.top.findNode("qrMainGroup")
    m.subscriptionViewLabel = m.top.findNode("subscriptionViewLabel")
  
    m.VerifyButtonGroup = m.top.findNode("VerifyButtonGroup")
 
    m.verifyBtn = m.top.findNode("verifyBtn")
    m.verifyBtn.title = "VERIFY"

    m.subscriptionViewLabel.font = m.fonts.NunitoExtrabold50

    m.VerifyButtonGroup.setFocus(true)

end sub

sub SetObservers()
    m.verifyBtn.observeField("selected", "verifyBtnPressed")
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

    if (isCenter = false)
        m.mainScenePreloader.translation="[880, 540]"
        m.mainScenePreloaderLbl.translation="[0, 600]"
    end if
end sub



sub getUserValidation()
    m.getUserData = CreateObject("roSGNode", "UserServiceAction")
    m.getUserData.functionName = "ValidateUser"
    m.getUserData.ObserveField("result", "OnUserValidate")
    m.getUserData.control = "RUN"
    ShowHideLoader(true)

end sub

sub OnUserValidate(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.userReponse = response.data.data
        m.userResponseMemberShip = LCase(m.userReponse.membership_type)
        ShowHideLoader(false)
        if (m.userReponse <> invalid and m.userResponseMemberShip <> "none")
            m.Scene.startIAPFlow = true
        else 
        
             m.Scene.startIAPFlowFalse=true
        end if

    end if


end sub



sub verifyBtnPressed(evt as object)
    btnIndex = evt.getData()
    getUserValidation()
 end sub

 sub OnFocusedChild()
    ? "QrCodeView : Focus child change"
    if(m.top.hasFocus())
        m.VerifyButtonGroup.setFocus(true)
    end if
end sub


 function onKeyEvent(key as String, press as Boolean) as Boolean


    result = false
    if press then

        if key = "ok"
            result = true
        else if key = "right"
            result = true
        else if key = "down"
            result = true
        else if key = "up"
            result = true
        end if
    end if
    return result
end function
















