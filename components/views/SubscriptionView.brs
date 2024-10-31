sub init()
    '  "SubscriptionView : Init"
    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
    CreateBusySpinnerControls()
    Initialize()
    
end sub

sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()

    'informatio dialog'
    m.informationPopUpOpen = false
    m.errorPopUpOpen = false
end sub

sub SetControls()
    m.mainSubscriptionGrp = m.top.findNode("mainSubscriptionGrp")
    m.subscriptionViewLabel = m.top.findNode("subscriptionViewLabel")
    m.descriptionTextLabel = m.top.findnode("descriptionTextLabel")
    m.conditionalTextLabel = m.top.findNode("conditionalTextLabel")
    m.SubscriptionButtonGroup = m.top.findNode("SubscriptionButtonGroup")
    ' m.SubscriptionButtonGroup.setFocus(true)

    m.startSubscription = m.top.findNode("startSubscription")
    ' m.termsOfUse = m.top.findNode("termsOfUse")
    ' m.privacyPolicy = m.top.findNode("privacyPolicy")

    m.startSubscription.title = "START YOUR SUBSCRIPTION"
    ' m.termsOfUse.title = "TERMS OF USE"
    ' m.privacyPolicy.title = "PRIVACY POLICY"
end sub

sub SetObservers()
    m.startSubscription.observeField("selected", "on_bstartSubBtn_button_pressed")
    ' m.termsOfUse.observeField("selected", "on_btermsBtn_button_pressed")
    ' m.privacyPolicy.observeField("selected", "on_bprivacyBtn_button_pressed")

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

sub Initialize()
    mainSubscriptionGrpRect = m.mainSubscriptionGrp.boundingRect()
    Centerx = (1920 - mainSubscriptionGrpRect.width) / 2
    Centery = (1080 - mainSubscriptionGrpRect.height) / 2
    m.mainSubscriptionGrp.translation = [ Centerx, Centery ]
end sub

sub on_bstartSubBtn_button_pressed()
    if(m.RegistryManager.GetUserInfo() <> invalid)
      m.Scene.callFunc("ShowQrView",false)
     else
        m.Scene.callFunc("ShowRegistrationView", false)
    end if
end sub

' sub on_btermsBtn_button_pressed()
'     getTemsOfUseAPI()
' end sub

' sub on_bprivacyBtn_button_pressed()
'     getPrivacyPolicyAPI()
' end sub

' sub getPrivacyPolicyAPI()
'     ShowHideLoader(true)
'     m.getTOSData = CreateObject("roSGNode", "ContentServiceAction")
'     m.getTOSData.functionName = "GetUserPrivacyPolicy"
'     m.getTOSData.ObserveField("result", "OnGetPrivacyAPIResponse")
'     m.getTOSData.control = "RUN"
' end sub

' sub OnGetPrivacyAPIResponse(event as dynamic)
'      response = event.getData()

'     if response.ok = true AND response.data <> invalid
'         m.privacyData = response.data.data.header + response.data.data.body + response.data.data.footer
'         ShowHidePrivacyPolicyDialog()
'     else

'     end if
'     m.getTOSData = invalid
'     ShowHideLoader(false)
' end sub

' sub getTemsOfUseAPI()
'     ShowHideLoader(true)
'     m.getTOSData = CreateObject("roSGNode", "ContentServiceAction")
'     m.getTOSData.functionName = "GetUserTemsOfService"
'     m.getTOSData.ObserveField("result", "OnGetTOSAPIResponse")
'     m.getTOSData.control = "RUN"
' end sub

sub OnGetTOSAPIResponse(event as dynamic)
    response = event.getData()

    if response.ok = true AND response.data <> invalid
        m.tosData = response.data.data
        ' ShowHideTermsOfUseDialog()
    else

    end if
    m.getTOSData = invalid
    ShowHideLoader(false)
end sub

' sub ShowHideTermsOfUseDialog()
'   ? "Subscription View : ShowHideTermsOfUseDialog "
'   if (m.informationPopUpOpen = false) then
'       m.mainSubscriptionGrp.visible = false
'       ' Create  Dialog'
'       m.CustomInformationDialog = CreateObject("roSGNode", "CustomInformationDialog")
'       m.CustomInformationDialog.id = "TermsOfUseDialog"
'       m.CustomInformationDialog.textHeader = "TERMS OF USE"
'       m.CustomInformationDialog.textDescription = m.tosData.ToStr()
'       m.top.appendChild(m.CustomInformationDialog)
'       m.CustomInformationDialog.SetFocus(true)
'       m.CustomInformationDialog.observeField("isBackPressed","TermsDialogBackPressed")
'       m.informationPopUpOpen = true
'   else
'     '   m.mainSubscriptionGrp.visible = true
'       if (m.CustomInformationDialog <> invalid) then
'           m.top.removeChild(m.CustomInformationDialog)
'       end if
'       m.SubscriptionButtonGroup.setFocus(true)
'       m.SubscriptionButtonGroup.manual_focus_index = 1
'       m.informationPopUpOpen = false
'   end if
' end sub

' sub ShowHidePrivacyPolicyDialog()
'   if (m.informationPopUpOpen = false) then
'       m.mainSubscriptionGrp.visible = false
'       ' Create Dialog'
'       m.CustomInformationDialog = CreateObject("roSGNode", "CustomInformationDialog")

'       m.CustomInformationDialog.id = "PrivacyPolicyDialog"
'       m.CustomInformationDialog.textHeader = "PRIVACY POLICY"
'       m.CustomInformationDialog.textDescription = m.privacyData

'       m.top.appendChild(m.CustomInformationDialog)
'       m.CustomInformationDialog.SetFocus(true)
'       m.CustomInformationDialog.observeField("isBackPressed","PrivacyDialogBackPressed")
'       m.informationPopUpOpen = true

'   else
'     '   m.mainSubscriptionGrp.visible = true
'       if (m.CustomInformationDialog <> invalid) then
'           m.top.removeChild(m.CustomInformationDialog)
'       end if
'       m.SubscriptionButtonGroup.setFocus(true)
'       m.SubscriptionButtonGroup.manual_focus_index = 2
'       m.informationPopUpOpen = false
'   end if
' end sub

' sub PrivacyDialogBackPressed()
'     if(m.CustomInformationDialog.isBackPressed = true)
'         ShowHidePrivacyPolicyDialog()
'     end if
' end sub


' sub TermsDialogBackPressed()
'     if(m.CustomInformationDialog.isBackPressed = true)
'         ShowHideTermsOfUseDialog()
'     end if
' end sub

sub SetupFonts()
    m.conditionalTextLabel.font = m.fonts.NunitoRegular26
    m.conditionalTextLabel.text = "By starting your scubscription you agree to our TERMS OF USE and PRIVACY POLICY"
    m.subscriptionViewLabel.font = m.fonts.NunitoExtrabold50
    m.descriptionTextLabel.font = m.fonts.NunitoRegular26
    trialDays = m.Scene.productFreeTrialQuantity
    if (trialDays > 0)
        m.descriptionTextLabel.text = "We give a voice to all living things. Are you ready to listen? Join us today and enjoy " + m.Scene.productFreeTrialQuantity.tostr() + " " + LCase(m.Scene.productFreeTrialType) + " of free access to The Green Channel. Then, pay only " + m.Scene.productPrice + " per month to continue exploring our thoughtfully curated collection of award-winning documentaries dealing with today's most urgent environmental questions — and solutions. When you join The Green Channel, you're joining a community of people who care and who have committed to giving back. We give back a portion of every subscription fee to fund the future of environmental filmmaking."
    else
        m.descriptionTextLabel.text = "We give a voice to all living things. Are you ready to listen? Join us today and enjoy The Green Channel. Then, pay only " + m.Scene.productPrice + " per month to continue exploring our thoughtfully curated collection of award-winning documentaries dealing with today's most urgent environmental questions — and solutions. When you join The Green Channel, you're joining a community of people who care and who have committed to giving back. We give back a portion of every subscription fee to fund the future of environmental filmmaking."
    end if
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "SubscriptionView : Focus child change"
    if(m.top.hasFocus())
        m.SubscriptionButtonGroup.setFocus(true)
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
