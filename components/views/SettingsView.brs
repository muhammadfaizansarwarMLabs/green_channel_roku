sub init()
    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
    CreateBusySpinnerControls()
    Initialize()

    SetupFonts()
    setupColor()
end sub

sub Initialize()
    if(m.RegistryManager.GetUserInfo() <> invalid)
        m.userDetailGrp.visible = true
        ' labelListData = ["TERMS OF USE","PRIVACY POLICY","SIGN OUT"]
        labelListData = ["SIGN OUT"]

        ' temp change below
        m.userNameText.text = m.RegistryManager.GetUserInfo()[0].username
        m.emailText.text = m.RegistryManager.GetUserInfo()[0].email
    else
        m.userDetailGrp.visible = false
        ' labelListData = ["TERMS OF USE","PRIVACY POLICY","SIGN IN"]
        labelListData = ["SIGN IN"]

    end if
    labelData = {
        "result" : labelListData
        "page" : "settings"
    }
    openLabelList(labelData)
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
    m.SettingsLabellist = m.top.findNode("SettingsLabellist")
    m.userDetailGrp = m.top.findNode("userDetailGrp")
    m.userNameLbl = m.top.findNode("userNameLbl")
    m.userNameText = m.top.findNode("userNameText")
    m.emailTextLbl = m.top.findNode("emailTextLbl")
    m.emailText = m.top.findNode("emailText")
    m.mainSettingPageGrp = m.top.findNode("mainSettingPageGrp")
end sub


sub SetObservers()
    m.SettingsLabellist.observeField("selectedCategory","OnCategorySelected")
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

sub OnCategorySelected(event as dynamic)
    data = event.getData()
    ' if(data = "TERMS OF USE")
    '     getTemsOfUseAPI()

    ' else if(data = "PRIVACY POLICY")
    '     getPrivacyPolicyAPI()
     if(data = "SIGN OUT")
        ShowHideLogoutConfirmationDialog()
    else if(data = "SIGN IN")
        m.Scene.callFunc("hideTopBar")
        m.Scene.callFunc("ShowLoginView",false)
    end if
end sub

' sub getTemsOfUseAPI()
'     ShowHideLoader(true)
'     m.getTOSData = CreateObject("roSGNode", "ContentServiceAction")
'     m.getTOSData.functionName = "GetUserTemsOfService"
'     m.getTOSData.ObserveField("result", "OnGetTOSAPIResponse")
'     m.getTOSData.control = "RUN"
' end sub

' sub OnGetTOSAPIResponse(event as dynamic)
'     response = event.getData()

'     if response.ok = true AND response.data <> invalid
'         m.tosData = response.data.data
'         ShowHideTermsOfUseDialog()
'     else

'     end if
'     m.getTOSData = invalid
'     ShowHideLoader(false)
' end sub

' sub getPrivacyPolicyAPI()
'     ShowHideLoader(true)
'     m.getTOSData = CreateObject("roSGNode", "ContentServiceAction")
'     m.getTOSData.functionName = "GetUserPrivacyPolicy"
'     m.getTOSData.ObserveField("result", "OnGetPrivacyAPIResponse")
'     m.getTOSData.control = "RUN"
' end sub

' sub OnGetPrivacyAPIResponse(event as dynamic)
'     response = event.getData()

'     if response.ok = true AND response.data <> invalid
'         m.privacyData = response.data.data.header + response.data.data.body + response.data.data.footer
'         ShowHidePrivacyPolicyDialog()
'     else

'     end if
'     m.getTOSData = invalid
'     ShowHideLoader(false)
' end sub

' sub ShowHideTermsOfUseDialog()
'   if (m.informationPopUpOpen = false) then
'       m.mainSettingPageGrp.visible = false
'       ' Create  Dialog'
'       m.CustomInformationDialog = CreateObject("roSGNode", "CustomInformationDialog")

'       m.CustomInformationDialog.id = "TermsOfUseDialog"
'       m.CustomInformationDialog.textHeader = "TERMS OF USE"
'       m.CustomInformationDialog.textDescription = m.tosData.ToStr()

'       m.top.appendChild(m.CustomInformationDialog)
'       m.CustomInformationDialog.setFocus(true)
'       m.CustomInformationDialog.observeField("isBackPressed","TermsDialogBackPressed")
'       m.Scene.callFunc("hideTopBar")
'       m.informationPopUpOpen = true
'   else
'       m.mainSettingPageGrp.visible = true
'       if (m.CustomInformationDialog <> invalid) then
'           m.top.removeChild(m.CustomInformationDialog)
'       end if
'       m.Scene.callFunc("showTopBar")
'       SetFocus(m.SettingsLabellist)
'       m.informationPopUpOpen = false
'   end if
' end sub

' sub ShowHidePrivacyPolicyDialog()
'   if (m.informationPopUpOpen = false) then
'       m.mainSettingPageGrp.visible = false
'       ' Create Dialog'
'       m.CustomInformationDialog = CreateObject("roSGNode", "CustomInformationDialog")

'       m.CustomInformationDialog.id = "PrivacyPolicyDialog"
'       m.CustomInformationDialog.textHeader = "PRIVACY POLICY"
'       m.CustomInformationDialog.textDescription = m.privacyData

'       m.top.appendChild(m.CustomInformationDialog)
'       m.Scene.callFunc("hideTopBar")
'       m.CustomInformationDialog.SetFocus(true)
'       m.CustomInformationDialog.observeField("isBackPressed","PrivacyDialogBackPressed")
'       m.informationPopUpOpen = true
'   else
'       m.mainSettingPageGrp.visible = true
'       if (m.CustomInformationDialog <> invalid) then
'           m.top.removeChild(m.CustomInformationDialog)
'       end if
'       m.Scene.callFunc("showTopBar")
'       SetFocus(m.SettingsLabellist)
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

sub ConfirmationDialogBackPressed()
    if(m.ConfirmationDialog.isBackPressed = true)
        ShowHideLogoutConfirmationDialog()
    end if
end sub

sub ShowHideLogoutConfirmationDialog()
    if (m.errorPopUpOpen = false) then
        m.mainSettingPageGrp.visible = false
        ' Create  Dialog'
        m.ConfirmationDialog = CreateObject("roSGNode", "LogoutConfirmationDialog")

        m.ConfirmationDialog.id = "ConfirmationDialog"

        m.Scene.callFunc("hideTopBar")
        m.top.appendChild(m.ConfirmationDialog)
        m.ConfirmationDialog.setFocus(true)
        m.ConfirmationDialog.observeField("isBackPressed","ConfirmationDialogBackPressed")
        m.errorPopUpOpen = true
    else
        m.mainSettingPageGrp.visible = true
        if (m.ConfirmationDialog <> invalid) then
            m.top.removeChild(m.ConfirmationDialog)
        end if
        m.Scene.callFunc("showTopBar")
        SetFocus(m.SettingsLabellist)
        m.errorPopUpOpen = false
    end if
end sub

sub openLabelList( data as dynamic)
    m.SettingsLabellist.contentList = data
    SetFocus(m.SettingsLabellist)
end sub

sub SetupFonts()
    m.userNameText.font = m.fonts.NunitoRegular40
    m.emailText.font = m.fonts.NunitoRegular40
    m.userNameLbl.font = m.fonts.NunitoRegular50
    m.emailTextLbl.font = m.fonts.NunitoRegular50
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "SettingsView : Focus child change"
    if(m.top.hasFocus())
        m.Scene.callFunc("showTopBar")
        SetFocus(m.SettingsLabellist)
    end if
end sub


function onKeyEvent(key as String, press as Boolean) as Boolean
    result = false
    if press then

        if key = "ok"

        else if key = "right"
            result = true

        end if
    end if
    return result
end function
