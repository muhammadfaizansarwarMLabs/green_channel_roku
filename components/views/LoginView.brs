sub init()

    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
    CreateBusySpinnerControls()
    getUserData()

end sub

sub SetLocals()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()

    m.errorPopUpOpen = false
end sub

sub SetControls()
    m.LoginButtonGroup = m.top.findNode("LoginButtonGroup")
    m.LoginButtonGroup.setFocus(true)
    m.userNameBtn = m.top.findNode("userNameBtn")
    m.passwordBtn = m.top.findNode("passwordBtn")
    m.doLoginBtn = m.top.findNode("doLoginBtn")

    m.textUserNameValueLbl = m.top.findNode("textUserNameValueLbl")
    m.textPasswordValueLbl = m.top.findNode("textPasswordValueLbl")
end sub

sub SetObservers()
    m.userNameBtn.title = " "
    m.userNameBtn.observeField("selected", "on_buserNameBtn_button_pressed")
    m.passwordBtn.title = " "
    m.passwordBtn.observeField("selected", "on_bpasswordBtn_button_pressed")
    m.doLoginBtn.title = "LOG IN"
    m.doLoginBtn.observeField("selected", "on_bdoLoginBtn_button_pressed")

    m.top.observeField("focusedChild", "OnFocusedChild")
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

sub getUserData()
    m.channelStore = CreateObject("roSGNode", "ChannelStore")
    reguestedUserData = "email"
    requestedUserDataInfoObject = {
        "context": "signin"
    }
    requestedUserDataInfo = CreateObject("roSGNode", "ContentNode")
    requestedUserDataInfo.update(requestedUserDataInfoObject, true)
    m.channelStore.update({
        requestedUserData: reguestedUserData
        requestedUserDataInfo: requestedUserDataInfo
        command: "getUserData"
    })
    m.channelStore.observeField("userData", "onRokuUserDataRequested")

end sub

sub onRokuUserDataRequested(event)
    userData = event.getData()

    if userData <> invalid and userData.email <> invalid
        m.top.userName = userData.email
        m.textUserNameValueLbl.text = userData.email
    end if

    if (m._channelStore) <> invalid
        m._channelStore = invalid
    end if

end sub

sub ShowHideLoader(isShow as boolean, message = "" as string, isCenter = false as boolean, isRight = false as boolean, isBottom = false as boolean)

    m.scene.IsLoadingData = isShow
    m.mainScenePreloaderGroup.visible = isShow
    m.mainScenePreloaderGroup.setFocus(isShow)
    if (isShow = false)

    end if

    m.mainScenePreloaderLbl.text = message

    if (isCenter = true)
        m.mainScenePreloader.translation = "[880, 540]"
        m.mainScenePreloaderLbl.translation = "[0, 600]"
    end if
end sub

sub on_buserNameBtn_button_pressed()
    m.stateOfKeyboard = "username"
    userNameText = m.top.userName
    ShowDialogKeyboard(userNameText, "username")
end sub

sub on_bpasswordBtn_button_pressed()
    m.stateOfKeyboard = "password"
    passwordText = m.top.password
    ShowDialogKeyboard(passwordText, "password")
end sub

sub on_bdoLoginBtn_button_pressed()
    doValidateLogin()
end sub

sub ShowDialogKeyboard(preEnteredText as string, title as string) as object
    dialog = createObject("roSGNode", "StandardKeyboardDialog")
    dialog.buttons = ["OK", "Cancel"]
    dialog.title = UCase(title)
    dialog.text = preEnteredText
    dialog.textEditBox.voiceEnabled = true

    if(title = "password")
        dialog.textEditBox.secureLastCharacter = true
        dialog.textEditBox.secureMode = true
    else
        dialog.textEditBox.secureLastCharacter = false
        dialog.textEditBox.secureMode = false
    end if

    ' palette here
    customPalette = createObject("roSGNode", "RSGPalette")

    ' Login keyboard colours palette:
    customPalette.colors = {
        DialogBackgroundColor: "0x303030FF",
        DialogItemColor: "0x000000FF",
        DialogTextColor: "0xFFFFFFFF",
        DialogFocusColor: "0xFFFFFFFF",
        DialogFocusItemColor: "0x000000FF",
        DialogSecondaryTextColor: "0xFFFFFF66",
        DialogSecondaryItemColor: "0xFFFFFFFF",
        DialogInputFieldColor: "0x4F4F4FFF",
        DialogKeyboardColor: "0x4F4F4FFF",
        DialogFootprintColor: "0x333333FF"
    }
    dialog.palette = customPalette

    dialog.textEditBox.cursorPosition = Len(preEnteredText)
    dialog.observeField("buttonSelected", "DialogKeyboardButtonSelected")
    m.Scene.dialog = dialog
end sub

sub DialogKeyboardButtonSelected(event as object)
    bIndex = m.Scene.dialog.buttonSelected

    if (bIndex = 0) then
        SetTextAndCallLogin(m.Scene.dialog.text)
    else if (bIndex = 1) then

    end if

    m.Scene.dialog.close = true
end sub

sub doValidateLogin()
    if len(m.top.userName.trim()) > 0 and len(m.top.password.trim()) > 0:
        CallSignInWithPassword(m.top.userName, m.top.password)
    else if len(m.top.userName.trim()) <= 0
        ShowHideErrorDialog()
    else if len(m.top.password.trim()) <= 0
        ShowHideErrorDialog()
    end if
end sub

sub CallSignInWithPassword(username as string, password as string)
    ShowHideLoader(true)
    m.signInWithPassword = CreateObject("roSGNode", "UserServiceAction")
    m.signInWithPassword.username = username
    m.signInWithPassword.password = password

    m.signInWithPassword.functionName = "LoginUser"
    m.signInWithPassword.ObserveField("result", "OnSignInWithPasswordAPIResponse")
    m.signInWithPassword.control = "RUN"
end sub

sub OnSignInWithPasswordAPIResponse(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.RegistryManager.SaveUserInfo(response.data.data)

        m.headers = response.headers
        for each header in m.headers
        end for

        SetCookieToRegistry()
        m.RegistryManager.SaveOpenMode("LOGGEDIN")
        m.RegistryManager.SaveUserName(m.top.userName)
        m.RegistryManager.SaveUserPassword(m.top.password)
        if(m.RegistryManager.GetUserInfo()[0].subscription_enabled = true or m.Scene.isForStartIAP = false)
            'm.RegistryManager.GetUserInfo().subscription_enabled = true or m.Scene.hasRokuAccess = true or m.Scene.isForStartIAP = false'
            m.Scene.callFunc("DeleteControls")
            m.Scene.callFunc("CreateTopBar")
            m.Scene.callFunc("ShowHomeView", true)
        else
            m.Scene.ObserveField("IAPNoBtnSelected", "onIAPNoBtnPress")
            m.Scene.startIAPFlow = true
        end if
    else
        ShowHideErrorDialog()
    end if
    ShowHideLoader(false)
    m.signInWithPassword = invalid
end sub

sub onIAPNoBtnPress()
    m.Scene.callFunc("DeleteControls")
    m.Scene.callFunc("CreateTopBar")
    m.Scene.callFunc("ShowHomeView", true)
    m.Scene.unobserveField("IAPNoBtnSelected")

end sub

function SetCookieToRegistry()
    cookieValueString = ""

    For each item in m.headers
        if item["set-cookie"] <> invalid then
            cookieValue = GetCookieObject(item["set-cookie"])

            if cookieValue <> invalid then
                cookieValueString = cookieValueString + cookieValue
            end if
        end if
    end for
    if cookieValueString <> invalid and cookieValueString <> "" then
        m.RegistryManager.SaveCookies(cookieValueString)
        GlobalSet("userCookie", cookieValueString)
    end if

end function

function GetCookieObject(cookie as dynamic) as string

    cookieValue = cookie.split(";")


    For each item in cookieValue

        cookieKeyValue = item.split("=")

        if cookieKeyValue.count() > 1 then
            key = cookieKeyValue[0].trim()
            value = cookieKeyValue[1].trim()



            if(key = "CloudFront-Policy" or key = "CloudFront-Signature" or key = "CloudFront-Key-Pair-Id" or key = "CloudFront-Key-Pair-Id" or InStr(1, key, "wordpress_logged_in") > 0) then
                return key + "=" + value + "; "
            end if
        end if
    end for

    return ""
end function

sub ShowHideErrorDialog()
    if (m.errorPopUpOpen = false) then
        ' Create  Dialog'
        m.ErrorDialog = CreateObject("roSGNode", "ErrorDialog")

        m.ErrorDialog.id = "ErrorDialog"
        m.informationHeader = m.ErrorDialog.findNode("informationMainLabel")
        m.informationText = m.ErrorDialog.findNode("descriptionLabel")
        m.informationHeader.text = "LOG IN ERROR"
        m.informationText.text = "The email address and or password  you have provided is invalid. Please check your credetials and try again"

        m.top.appendChild(m.ErrorDialog)
        m.ErrorDialog.setFocus(true)
        m.errorPopUpOpen = true
    else
        if (m.ErrorDialog <> invalid) then
            m.top.removeChild(m.ErrorDialog)
        end if
        m.LoginButtonGroup.setFocus(true)
        m.LoginButtonGroup.manual_focus_index = 2
        m.errorPopUpOpen = false
    end if
end sub

sub SetFocusOnTextBox()
    if(m.stateOfKeyboard = "username")
        SetFocus(m.LoginButtonGroup)
        m.LoginButtonGroup.manual_focus_index = 0
    else
        SetFocus(m.LoginButtonGroup)
        m.LoginButtonGroup.manual_focus_index = 1
    end if
end sub

sub SetTextAndCallLogin(enteredText as string)

    if(m.stateOfKeyboard = "username")
        m.top.userName = enteredText
        m.textUserNameValueLbl.text = enteredText
    else
        m.top.password = enteredText
        m.textPasswordValueLbl.text = enteredText
    end if
    SetFocusOnTextBox()

end sub

sub SetupFonts()

end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "LoginView : Focus child change"
    if(m.top.hasFocus())
        m.LoginButtonGroup.setFocus(true)
    end if
end sub


function onKeyEvent(key as string, press as boolean) as boolean
    result = false
    if press then

        if key = "ok"

        else if key = "right"

        end if
    end if
    return result
end function
