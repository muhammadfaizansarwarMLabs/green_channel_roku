' ********** Copyright 2016 Roku Corp.  All Rights Reserved. **********
sub init()
    ' print "MainScene : Init"

    m.scene = m.top
    m.Scene = m.top.GetScene()

    m.scene.backgroundURI = "pkg:/images/tgc_roku_bg.png"

    m.InitConfigs = GlobalGet("InitConfigs")
    m.theme = GlobalGet("theme")
    m.ViewStackManager = CreateViewStackManager()
    m.RegistryManager = CreateRegistryManager()
    m.lastLabelListItemIndex = 0
    m.gPageContainer = m.top.findNode("gPageContainer")

    m.toastMessageTimer = m.top.FindNode("toastMessageTimer")
    m.toastMessageTimer.observeField("fire", "toastMessageTimerExpired")

    m.top.observeField("deepLinkingLand", "onDeepLinkingLand")
    m.appLaunchCompleteBeaconSent = false
    m.appDialogInitiateBeaconSent = false
    m.appDialogCompleteBeaconSent = false


    SetApiUrls()
    CreateFonts()
    CreateBusySpinnerControls()
    SetupBilling()


    m.InputTask = createObject("roSgNode", "inputTask")
    m.InputTask.observefield("inputData", "handleInputEvent")
    m.InputTask.control = "RUN"
end sub







sub handleInputEvent(msg)
    ' print "[MainScene][handleInputEvent] " msg

    if type(msg) = "roSGNodeEvent" and msg.getField() = "inputData"
        deeplink = msg.getData()
        if deeplink <> invalid
            handleDeeplinkWithInputEvent(deeplink)
        end if
    end if
end sub

sub handleDeeplinkWithInputEvent(deeplinkEvent)
    ' print "[MainScene][handleDeeplinkWithInputEvent] : " deeplinkEvent
    contentID = deeplinkEvent.contentId
    mediaType = deeplinkEvent.mediaType

    m.top.DeeplinkingContentID = ""
    m.top.DeeplinkingMediaType = ""

    if (contentID <> invalid and mediaType <> invalid and (Lcase(mediaType) = "episode" or Lcase(mediaType) = "movie" or LCase(mediaType) = "series"))' as String)) then
        DeleteControls()
        m.top.DeeplinkingContentID = contentID
        m.top.DeeplinkingMediaType = mediaType
        Initialize()
    end if
end sub


sub onDeepLinkingLand()
    ' print "[MainScene][onDeepLinkingLand] : "

    m.top.deepLinkingLand = false
    ' print "[MainScene][DeeplinkingContentID] : " m.top.DeeplinkingContentID
    ' print "[MainScene][DeeplinkingMediaType] : " m.top.DeeplinkingMediaType

    contentID = lcase(m.top.DeeplinkingContentID)
    mediaType = m.top.DeeplinkingMediaType

    isValidDeepLink = false

    if (contentID <> invalid and mediaType <> invalid) then
        if((Lcase(mediaType) = "episode" or Lcase(mediaType) = "movie" or LCase(mediaType) = "series")) then
            m.top.DeeplinkMsg = "Fetching details for provided id..."
            isValidDeepLink = true
        else
            m.top.DeeplinkMsg = "Provided mediaType is not supported."
        end if
    else
        if (contentID <> invalid or mediaType <> invalid) then
            m.top.DeeplinkMsg = "Wrong arguments provided for deeplinking."
        end if
    end if

    ' Show Toast Message'
    if (not IsNullOrEmpty(m.top.DeeplinkMsg)) then
        ShowDeeplinkDialog(m.top.DeeplinkMsg)
        m.toastMessageTimer.control = "start"
    end if

    if (not isValidDeepLink)
        m.top.DeeplinkingContentID = ""
        m.top.DeeplinkingMediaType = ""
    end if
end sub

sub toastMessageTimerExpired()
    ' print "[MainScene][toastMessageTimerExpired] : "
    if (m.top.DeeplinkingContentID = "" or m.closeDialogDuetoLoginViewDisplayed = true) then
        m.closeDialogDuetoLoginViewDisplayed = false
        m.top.DeeplinkMsg = ""
        m.toastMessageTimer.control = "stop"

        CloseDeeplinkDialog()
    end if
end sub



sub ChangeDeeplinkDialogMessage()
    if (m.top.dialog <> invalid)
        m.top.dialog.message = m.top.DeeplinkMsg
    end if
end sub

sub ShowDeeplinkDialog(message as string)
    dialog = createObject("roSGNode", "ProgressDialog")
    dialog.title = "Deeplinking..."
    dialog.message = message
    dialog.optionsDialog = false
    m.top.dialog = dialog
end sub

sub CloseDeeplinkDialog()
    if (m.top.dialog <> invalid) then
        m.top.dialog.close = true
    end if
    sendAppLaunchCompleteBeacon()
end sub

sub sendAppLaunchCompleteBeacon()
    if (m.appLaunchCompleteBeaconSent = false and (m.appDialogInitiateBeaconSent = false or m.appDialogCompleteBeaconSent = true))
        ' print "Sending AppLaunchComplete.................................................................."
        m.top.signalBeacon("AppLaunchComplete")
        m.appLaunchCompleteBeaconSent = true
    end if
end sub

sub sendAppDialogInitiateBeacon()
    if (m.appDialogInitiateBeaconSent = false)
        if (m.appLaunchCompleteBeaconSent = false)
            sendAppLaunchCompleteBeacon()
            ' print "Sending AppDialogInitiate.................................................................."
            m.top.signalBeacon("AppDialogInitiate")
        end if
        m.appDialogInitiateBeaconSent = true
    end if
end sub

sub sendAppDialogCompleteBeacon()
    if (m.appDialogCompleteBeaconSent = false and m.appDialogInitiateBeaconSent = true)
        ' print "Sending AppDialogComplete.................................................................."
        m.top.signalBeacon("AppDialogComplete")
        m.appDialogCompleteBeaconSent = true
    end if
end sub

sub CreateBusySpinnerControls()
    m.mainScenePreloaderGroup = m.top.findNode("mainScenePreloaderGroup")
    m.mainScenePreloaderLbl = m.top.findNode("mainScenePreloaderLbl")
    m.mainScenePreloaderLbl.text = "Please wait..."
    m.mainScenePreloader = m.top.FindNode("mainScenePreloader")
    m.mainScenePreloader.poster.uri = "pkg:/images/loader.png"
    m.mainScenePreloader.poster.width = "160"
    m.mainScenePreloader.poster.height = "160"
    m.mainScenePreloaderLbl.color = "#FFFFFF"
    'm.mainScenePreloaderLbl.font = m.fonts.Nunitobold30
end sub

sub ShowHideLoader(isShow as boolean, message = " " as string, isCenter = false as boolean, isRight = false as boolean, isBottom = false as boolean)

    m.scene.IsLoadingData = isShow
    m.mainScenePreloaderGroup.visible = isShow
    m.mainScenePreloaderGroup.setFocus(isShow)
    if (isShow = false)
        RestoreFocus()
    end if

    m.mainScenePreloaderLbl.text = message

    if (isCenter = true)
        m.mainScenePreloader.translation = "[880, 400]"
        m.mainScenePreloaderLbl.translation = "[0, 600]"
    end if
end sub

sub SetApiUrls()
    if (m.InitConfigs.IsProductionRelease = true)
        baseUrl = m.InitConfigs.baseUrlProd
        apiKey = m.InitConfigs.apiKeyProd
    else
        baseUrl = m.InitConfigs.baseUrlDev
        apiKey = m.InitConfigs.apiKeyDev
    end if

    GlobalSet("baseUrl", baseUrl)
    GlobalSet("apiKey", apiKey)
    if(m.RegistryManager.GetCookies() <> invalid)
        GlobalSet("userCookie", m.RegistryManager.GetCookies())
    end if
end sub

sub Initialize()

    if(m.RegistryManager.GetUserInfo() <> invalid)

        if(m.RegistryManager.GetUserName() <> invalid and m.RegistryManager.GetUserPassword() <> invalid)
            CallSignInWithPassword(m.RegistryManager.GetUserName(), m.RegistryManager.GetUserPassword())
        end if

    else if(m.RegistryManager.GetOpenMode() <> invalid and m.RegistryManager.GetOpenMode() <> "")
        ' print "Mode ::::" m.RegistryManager.GetOpenMode()
        if(m.RegistryManager.GetOpenMode() = "BROWSE")
            CallGuestAPI()
        end if
    else
        ShowSelectionView()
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
    ' print "OnLoginAPIResponse : "
    response = event.getData()

    if response.ok = true and response.data <> invalid
        m.RegistryManager.SaveUserInfo(response.data.data)
        m.headers = response.headers
        SetCookieToRegistry()
        m.RegistryManager.SaveOpenMode("LOGGEDIN")
        'm.Scene.callFunc("DeleteControls")
        m.Scene.callFunc("CreateTopBar")
        m.Scene.callFunc("ShowHomeView", true)

    else
        'ShowHideErrorDialog()
    end if
    ShowHideLoader(false)
    m.signInWithPassword = invalid
end sub

sub CallGuestAPI()
    ShowHideLoader(true)
    m.enterWithGuest = CreateObject("roSGNode", "UserServiceAction")
    m.enterWithGuest.functionName = "GuestUser"
    m.enterWithGuest.ObserveField("result", "OnGuestAPIResponse")
    m.enterWithGuest.control = "RUN"
end sub

sub OnGuestAPIResponse(event as dynamic)
    ' print "OnGuestAPIResponse : "
    response = event.getData()
    if response.ok = true and response.data <> invalid
        m.headers = response.headers
        SetGuestCookieToRegistry()
        m.RegistryManager.SaveOpenMode("BROWSE")
        'm.Scene.callFunc("DeleteControls")
        m.Scene.callFunc("CreateTopBar")
        m.Scene.callFunc("ShowHomeView", true)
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
                cookieValueString = cookieValueString + cookieValue
            end if
        end if
    end for
    if cookieValueString <> invalid and cookieValueString <> "" then
        m.RegistryManager.SaveCookies(cookieValueString)
        GlobalSet("userCookie", cookieValueString)
    end if

end function

function SetGuestCookieToRegistry()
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
        m.RegistryManager.SaveGuestCookies(cookieValueString)
        GlobalSet("guestCookie", cookieValueString)

    end if

end function

function GetCookieObject(cookie as dynamic) as string

    cookieValue = cookie.split(";")


    For each item in cookieValue

        cookieKeyValue = item.split("=")

        if cookieKeyValue.count() > 1 then
            key = cookieKeyValue[0].trim()
            value = cookieKeyValue[1].trim()

            ' if(key = "CloudFront-Policy" or key = "CloudFront-Signature" or key = "CloudFront-Key-Pair-Id" or key = "wordpress_logged_in_2295037acc3982a92b8e33b11be5ebaf" or key = "wordpress_logged_in_2f70d7078d6b22bdc694c0377f0632e5") then
            '     return Key + "=" + value + "; "
            ' end if


            if (key = "CloudFront-Policy" or  key = "CloudFront-Signature" or  key = "CloudFront-Key-Pair-Id" or InStr(1,key, "wordpress_logged_in") > 0) then
                return key + "=" + value + "; "
            end if
        end if
    end for

    return ""
end function


sub OnStartIAPFlow(event)
    ' response = event.getData()
    ' m.RegistryInfo = m.RegistryManager.GetUserInfo()[0].subscription_enabled

    ' if (m.userReponse <> invalid and m.userResponseMemberShip <> "none")
        ShowErrorMessageDialog("CONGRATULATIONS !", "You have subscribed successfully. Enjoy Green Channel !", true, false)
    ' else
    '     ShowErrorMessageDialog("CLICK TO CONTINUE", "Please Subscribe a Plan to Enjoy Green Channel !", false, true)
    ' end if

    ' print "response and  ", m.userResponseMemberShip




    m.top.startIAPFlow = false
end sub

sub OnStartIAPFlowFalse(event)

        ShowErrorMessageDialog("CLICK TO CONTINUE", "Please Subscribe a Plan to Enjoy Green Channel !", false, true)
        m.top.startIAPFlowFalse =false
end sub


sub SetupBilling()
    if(m.InitConfigs.IsProductionRelease = true)
        m.top.IAPID = m.InitConfigs.IAPIDProd
    else
        m.top.IAPID = m.InitConfigs.IAPIDDev
    end if
    ?"IAP ID: "m.top.IAPID
    ShowHideLoader(true)
    m.billing = m.top.FindNode("billing")
    m.billing.ObserveField("products", "On_Products_Fetched")
    m.billing.ObserveField("purchaseResult", "On_Purchased")
    m.billing.functionName = "GetProducts"
    m.billing.control = "RUN"
end sub

function On_Products_Fetched()
    subscriptions = []
    for each item in m.billing.products.validpurchased.list
        subscriptions.Push(item.code + " > " + item.name + " " + item.cost)
    end for

    ' print "Valid purchases :: " subscriptions

    availSubscriptions = []
    for each item in m.billing.products.availForPurchase.list
        ' print "item : " item
        availSubscriptions.Push(item.code + " > " + item.name + " " + item.cost)
    end for
    ' print "Avail purchases :: " availSubscriptions

    m.top.hasRokuAccess = ItemAlreadyPurchased(m.top.IAPID)

    ' print  "m.top.hasRokuAccess ::::: " m.top.hasRokuAccess
    ShowHideLoader(false)
    Initialize()
end function

function On_Purchased()
    if (m.billing.purchaseResult <> invalid and m.billing.purchaseResult.issuccess)
        m.top.hasRokuAccess = true
        m.Scene.callFunc("DeleteControls")
        'Need to add validate receipt API. here before login API
        CallValidateTransactionAPI(m.RegistryManager.GetUserName(), m.RegistryManager.GetUserPassword(), m.billing.purchaseResult.purchaseId)

    else
        ShowErrorMessageDialog("Error", "Failed to purchase subscription.", false)
    end if
end function

sub CallValidateTransactionAPI(username as string, password as string, purchaseId as string)
    ShowHideLoader(true)
    m.validateTransaction = CreateObject("roSGNode", "UserServiceAction")
    m.validateTransaction.username = username
    m.validateTransaction.password = password
    m.validateTransaction.applicationTransactionId = purchaseId
    m.validateTransaction.functionName = "ValidateTransaction"
    m.validateTransaction.ObserveField("result", "OnValidateTransactionAPIResponse")
    m.validateTransaction.control = "RUN"
end sub

sub OnValidateTransactionAPIResponse(event as dynamic)
    response = event.getData()

    if response.ok = true and response.data <> invalid
        if(response.data.data.validated = true)
            ShowErrorMessageDialog("Congratulations", "You have subscribed successfully. Enjoy!", false, true)
        else
            ShowErrorMessageDialog("Error", "Your subscription is successful but not able to validate receipt. please contact support.", false, true)
        end if
    else
        ShowErrorMessageDialog("Error", "Your subscription is successful but not able to validate receipt. please contact support.", false, true)
    end if
    ShowHideLoader(false)

    m.validateTransaction = invalid
end sub

sub checkPurchaseIDAvailableToPurchase(purchaseID as string) as boolean
    availForPurchase = false
    if (not IsNullOrEmpty(purchaseID))
        for each item in m.billing.products.availForPurchase.list
            if (purchaseID = item.code)
                m.IAPitemDescription = item.name + " for " + item.cost
                availForPurchase = true
                exit for
            end if
        end for

        if (availForPurchase = false)
            alreadyPurchased = false
            for each item in m.billing.products.validpurchased.list
                if (purchaseID = item.code)
                    alreadyPurchased = true
                    exit for
                end if
            end for
            if (alreadyPurchased = true)
            end if
        else
        end if
    else
    end if

    return availForPurchase
end sub

sub ItemAlreadyPurchased(itemCode) as boolean
    alreadyPurchased = false
    for each item in m.billing.products.validpurchased.list
        if (item.code = itemCode)
            alreadyPurchased = true
            exit for
        end if
    end for
    return alreadyPurchased
end sub

sub UpdatePurchaseStatus()
    'ItemAlreadyPurchased(card.product)
end sub

sub ShowErrorMessageDialog(titleText as string, messageText as string, isShowYesNoButtons as boolean, isTransactipAPIFail = false as boolean)
    buttons = []

    m.isShowYesNoButtons = isShowYesNoButtons

    if (isShowYesNoButtons = true)
        ' buttons.push(CreateButtonData("Yes", "yesBtn"))
        ' buttons.push(CreateButtonData("No", "cancelBtn"))
        buttons.push(CreateButtonData("OK", "okBtn"))

    else

        buttons.push(CreateButtonData("OK RIGHT", "okBtnRight"))
    end if



    if(isTransactipAPIFail = true)
        ShowMessageDialog(titleText, messageText, buttons, isTransactipAPIFail)
    else
        ShowMessageDialog(titleText, messageText, buttons)
    end if
end sub

' Message dialog button section'
sub messageDialogButtonGroup_ButtonSelected(event as dynamic)
    data = event.GetData()

    ' if (m.isShowYesNoButtons = true)
    ' 	m.isShowYesNoButtons = false

    '     if (data = "0") then
    '   if (m.SubscribeDialog = true)
    '       m.billing.purchaseID = m.top.IAPID
    '   end if
    ' 	else

    ' 	end if
    ' else

    ' end if

    m.SubscribeDialog = false

    ' Close dialog in all cases'
    CloseMessageDialog()
    m.Scene.startIAPFlow = false
    m.Scene.callFunc("ShowHomeView", true)

    m.top.IAPNoBtnSelected = true
end sub

sub messageDialogTransactionFailButtonGroup_ButtonSelected(event as dynamic)
    ' data = event.GetData()

    ' m.SubscribeDialog = false


    ' Close dialog in all cases'
    m.Scene.startIAPFlowFalse = false
    CloseMessageDialog()

    ' CallSignInWithPassword(m.RegistryManager.GetUserName(),m.RegistryManager.GetUserPassword())
end sub

sub ShowMessageDialog(titleText as string, messageText as string, buttons as object, isTransactipAPIFail = false as boolean)
    if (m.MessageDialog <> invalid) then
        m.top.removeChild(m.MessageDialog)
    end if

    ' Create Message Dialog'
    m.MessageDialog = CreateObject("roSGNode", "MessageDialog")
    m.MessageDialog.id = "MessageDialog"
    m.MessageDialog.buttons = buttons
    m.MessageDialog.title = titleText
    m.MessageDialog.message = messageText
    if(isTransactipAPIFail = true)
        m.MessageDialog.observeField("selectedButton", "messageDialogTransactionFailButtonGroup_ButtonSelected")
    else
        m.MessageDialog.observeField("selectedButton", "messageDialogButtonGroup_ButtonSelected")
    end if
    m.top.appendChild(m.MessageDialog)
    m.MessageDialog.setFocus(true)
end sub

sub CloseMessageDialog()
    ' Remove Exit Confirmation Related components'
    if (m.MessageDialog <> invalid) then
        m.top.removeChild(m.MessageDialog)
    else
        ' Do nothing'
    end if

    ' Focus top page' HBTODO
    m.ViewStackManager.FocusTop()
end sub

sub ShowHomeView(isReplace = false as boolean)
    m.HomeView = GetHomeViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.HomeView)
    else
        m.ViewStackManager.ShowScreen(m.HomeView)
    end if
    'setFocus(m.HomeView)
end sub


' changes  .....

sub ShowQrView(isReplace = false as boolean)
    m.QrCodeView = GetQrViewObject(isReplace)
    
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.QrCodeView)
    else
        m.ViewStackManager.ShowScreen(m.QrCodeView)
    end if
     m.QrCodeView.setFocus(true)

end sub


' changes ....
function GetQrViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.QrCodeView)
        m.QrCodeView = invalid
    end if
    if m.QrCodeView = invalid
        m.QrCodeView = createObject("roSGNode", "QrCodeView")
        m.QrCodeView.visible = false
        m.QrCodeView.id = "QrCodeView"
    end if
    m.gPageContainer.appendChild(m.QrCodeView)
    return m.QrCodeView
end function


function GetHomeViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.HomeView)
        m.HomeView = invalid
    end if
    if m.HomeView = invalid
        m.HomeView = createObject("roSGNode", "HomeView")
        m.HomeView.visible = false
        m.HomeView.id = "HomeView"
    end if
    m.gPageContainer.appendChild(m.HomeView)
    return m.HomeView
end function

sub ShowFeaturesPage(isReplace = false as boolean)
    m.FeaturesPage = GetFeaturesPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.FeaturesPage)
    else
        m.ViewStackManager.ShowScreen(m.FeaturesPage)
    end if
end sub

function GetFeaturesPageObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.FeaturesPage)
        m.FeaturesPage = invalid
    end if
    if m.FeaturesPage = invalid
        m.FeaturesPage = createObject("roSGNode", "FeaturesPage")
        m.FeaturesPage.visible = false
        m.FeaturesPage.id = "FeaturesPage"
    end if
    m.gPageContainer.appendChild(m.FeaturesPage)
    return m.FeaturesPage
end function


sub ShowSeriesView(isReplace = false as boolean)
    m.SeriesView = GetSeriesViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SeriesView)
    else
        m.ViewStackManager.ShowScreen(m.SeriesView)
    end if
end sub

function GetSeriesViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.SeriesView)
        m.SeriesView = invalid
    end if
    if m.SeriesView = invalid
        m.SeriesView = createObject("roSGNode", "SeriesView")
        m.SeriesView.visible = false
        m.SeriesView.id = "SeriesView"
    end if
    m.gPageContainer.appendChild(m.SeriesView)
    return m.SeriesView
end function


sub ShowMoviesView(isReplace = false as boolean)
    m.MoviesView = GetMoviesViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.MoviesView)
    else
        m.ViewStackManager.ShowScreen(m.MoviesView)
    end if
end sub

function GetMoviesViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.MoviesView)
        m.MoviesView = invalid
    end if
    if m.MoviesView = invalid
        m.MoviesView = createObject("roSGNode", "MoviesView")
        m.MoviesView.visible = false
        m.MoviesView.id = "MoviesView"
    end if
    m.gPageContainer.appendChild(m.MoviesView)
    return m.MoviesView
end function

sub ShowSettingsView(isReplace = false as boolean)
    m.SettingsView = GetSettingsViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SettingsView)
    else
        m.ViewStackManager.ShowScreen(m.SettingsView)
    end if
    m.SettingsView.setFocus(true)
end sub

function GetSettingsViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.SettingsView)
        m.SettingsView = invalid
    end if
    if m.SettingsView = invalid
        m.SettingsView = createObject("roSGNode", "SettingsView")
        m.SettingsView.visible = false
        m.SettingsView.id = "SettingsView"
    end if
    m.gPageContainer.appendChild(m.SettingsView)
    return m.SettingsView
end function

sub ShowLoginView(isReplace = false as boolean)
    m.LoginView = GetLoginViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.LoginView)
    else
        m.ViewStackManager.ShowScreen(m.LoginView)
    end if
    m.LoginView.setFocus(true)
end sub

function GetLoginViewObject(isReplace as boolean) as object
    m.LoginView = invalid
    if isReplace
        m.gPageContainer.removeChild(m.LoginView)
        m.LoginView = invalid
    end if
    if m.LoginView = invalid
        m.LoginView = createObject("roSGNode", "LoginView")
        m.LoginView.visible = false
        m.LoginView.id = "LoginView"
    end if
    m.gPageContainer.appendChild(m.LoginView)
    return m.LoginView
end function

sub ShowRegistrationView(isReplace = false as boolean)
    m.RegistrationView = GetRegistrationViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.RegistrationView)
    else
        m.ViewStackManager.ShowScreen(m.RegistrationView)
    end if
    m.RegistrationView.setFocus(true)
end sub

function GetRegistrationViewObject(isReplace as boolean) as object
    m.RegistrationView = invalid
    if isReplace
        m.gPageContainer.removeChild(m.RegistrationView)
        m.RegistrationView = invalid
    end if
    if m.RegistrationView = invalid
        m.RegistrationView = createObject("roSGNode", "RegistrationView")
        m.RegistrationView.visible = false
        m.RegistrationView.id = "RegistrationView"
    end if
    m.gPageContainer.appendChild(m.RegistrationView)
    return m.RegistrationView
end function

sub ShowSubscriptionView(isReplace = false as boolean)
    m.SubscriptionView = GetSubscriptionViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SubscriptionView)
    else
        m.ViewStackManager.ShowScreen(m.SubscriptionView)
    end if
    m.SubscriptionView.setFocus(true)
end sub

function GetSubscriptionViewObject(isReplace as boolean) as object
    m.SubscriptionView = invalid
    if isReplace
        m.gPageContainer.removeChild(m.SubscriptionView)
        m.SubscriptionView = invalid
    end if
    if m.SubscriptionView = invalid
        m.SubscriptionView = createObject("roSGNode", "SubscriptionView")
        m.SubscriptionView.visible = false
        m.SubscriptionView.id = "SubscriptionView"
    end if
    m.gPageContainer.appendChild(m.SubscriptionView)
    return m.SubscriptionView
end function


sub ShowSelectionView(isReplace = false as boolean, isForStartIAP = false as boolean)
    if(m.top.DeeplinkingMediaType <> invalid and m.top.DeeplinkingContentID <> invalid)
        CloseDeeplinkDialog()
    end if

    m.top.isForStartIAP = isForStartIAP

    m.SelectionView = GetSelectionViewObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SelectionView)
    else
        m.ViewStackManager.ShowScreen(m.SelectionView)
    end if
    m.SelectionView.setFocus(true)
end sub

function GetSelectionViewObject(isReplace as boolean) as object
    if isReplace
        m.gPageContainer.removeChild(m.SelectionView)
        m.SelectionView = invalid
    end if
    if m.SelectionView = invalid
        m.SelectionView = createObject("roSGNode", "SelectionView")
        m.SelectionView.visible = false
        m.SelectionView.id = "SelectionView"
    end if
    m.gPageContainer.appendChild(m.SelectionView)
    return m.SelectionView
end function

sub openLabelList(data as dynamic)
    m.customLabelListObj = createObject("roSGNode", "CustomLabelList")
    m.top.appendChild(m.customLabelListObj)
    m.customLabelListObj.lastSelectedIndex = m.lastLabelListItemIndex
    m.customLabelListObj.contentList = data
    m.customLabelListObj.isBackgroundVisible = true
    m.customLabelListObj.text_align = "center"
    m.customLabelListObj.label_align = "center"
    m.customLabelListObj.labelSize = "[441,50]"
    m.customLabelListObj.observeField("selectedCategory", "OnCategorySelected")
    m.customLabelListObj.observeField("lastSelectedIndex", "OnCategorySelectedIndex")
    m.customLabelListObj.setFocus(true)
end sub

sub OnCategorySelectedIndex(event as dynamic)
    data = event.getData()
    m.lastLabelListItemIndex = data
end sub

sub OnCategorySelected(event as dynamic)
    data = event.getData()
    m.HomeView.selectedCategoryMenu = data
end sub

sub hideLabelList()
    if(m.customLabelListObj <> invalid)
        m.customLabelListObj.unobserveField("lastSelectedIndex")
        m.top.removeChild(m.customLabelListObj)
        m.ViewStackManager.FocusTop()
    end if
end sub

sub DeleteControls()
    if(m.TopBar <> invalid)
        m.TopBar.unobserveField("selectedMenuID")
        m.top.removeChild(m.TopBar)
    end if
    m.TopBar = invalid
    m.HomeView = invalid
    m.SeriesView = invalid
    m.MoviesView = invalid
    m.SettingsView = invalid
end sub

sub CreateTopBar()
    if (m.TopBar = invalid) then
        m.TopBar = m.top.CreateChild("TopBar")
        m.TopBar.translation = [0, 0]
        m.TopBar.observeField("selectedMenuID", "TopBar_OnPageSelected")
        m.TopBar.menuData = m.InitConfigs.MenuItems
        m.TopBar.setFocus(true)
    end if
end sub

sub TopBar_OnPageSelected(event as dynamic)
    pageNumber = event.GetData()
    isReplace = true

    OpenMenuPage(pageNumber, isReplace)
end sub

sub OpenMenuPage(pageNumber as string, isReplace = true as boolean)
    if (pageNumber = "home") then
        ShowHomeView(isReplace)
    else if (pageNumber = "series") then
        ShowSeriesView(isReplace)
    else if (pageNumber = "movies") then
        ShowMoviesView(isReplace)
    else if (pageNumber = "settings") then
        ShowSettingsView(isReplace)
    end if
end sub

sub ShowDetailView(filmDetail as dynamic, isReplace = false as boolean)

    m.DetailView = GetDetailViewObject(true)
    m.DetailView.detailData = filmDetail
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.DetailView)
    else
        m.ViewStackManager.ShowScreen(m.DetailView)
    end if
    m.DetailView.setFocus(true)
end sub

function GetDetailViewObject(isReplace as boolean) as object
    if isReplace
        m.top.removeChild(m.DetailView)
        m.DetailView = invalid
    end if
    if m.DetailView = invalid
        m.DetailView = createObject("roSGNode", "DetailView")
        m.DetailView.visible = false
        m.DetailView.id = "DetailView"
    end if

    m.top.appendChild(m.DetailView)
    return m.DetailView
end function

sub CreateFonts()
    if (m.fonts = invalid) then
        m.fonts = CreateFontManager()
        GlobalSet("Fonts", m.fonts)
    end if
end sub
sub hideTopBar()
    m.TopBar.visible = false
end sub
sub showTopBar()
    m.TopBar.visible = true
end sub

function OnkeyEvent(key, press) as boolean

    result = false
    if press
        if key = "up"
            top = m.ViewStackManager.GetTop()
            if((top.IsInFocusChain() or top.hasFocus()))
                if(m.TopBar <> invalid)
                    showTopBar()
                    m.TopBar.setFocus(true)
                    result = true
                end if
            end if
        else if key = "right"

        else if key = "left"

        else if key = "down"
            if(m.TopBar <> invalid)
                if(m.TopBar.IsInFocusChain() or m.TopBar.hasFocus())
                    m.ViewStackManager.FocusTop()
                    result = true
                end if
            end if
        else if key = "back"
            if (m.ViewStackManager.GetViewCount() > 1) then

                m.ViewStackManager.HideTop()
                result = true
            end if
        end if
    end if

    return result
end function
