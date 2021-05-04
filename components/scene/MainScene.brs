' ********** Copyright 2016 Roku Corp.  All Rights Reserved. **********
sub init()
    print "MainScene : Init"

    m.scene = m.top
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
    m.InputTask.control="RUN"
end sub

sub handleInputEvent(msg)
    print "[MainScene][handleInputEvent] " msg

    if type(msg) = "roSGNodeEvent" and msg.getField() = "inputData"
        deeplink = msg.getData()
        if deeplink <> invalid
            handleDeeplinkWithInputEvent(deeplink)
        end if
    end if
end sub

sub handleDeeplinkWithInputEvent(deeplinkEvent)
    print "[MainScene][handleDeeplinkWithInputEvent] : " deeplinkEvent
    contentID = deeplinkEvent.contentId
    mediaType = deeplinkEvent.mediaType

    m.top.DeeplinkingContentID =""
    m.top.DeeplinkingMediaType =""

    if (contentID <> invalid AND mediaType <> invalid AND (Lcase(mediaType) = "episode" or Lcase(mediaType) = "movie" or LCase(mediaType) = "series"))' as String)) then
        DeleteControls()
        m.top.DeeplinkingContentID = contentID
        m.top.DeeplinkingMediaType = mediaType
        Initialize()
    end if
end sub


sub onDeepLinkingLand()
		print "[MainScene][onDeepLinkingLand] : "

		m.top.deepLinkingLand = false
		print "[MainScene][DeeplinkingContentID] : " m.top.DeeplinkingContentID
		print "[MainScene][DeeplinkingMediaType] : " m.top.DeeplinkingMediaType

  	contentID = lcase(m.top.DeeplinkingContentID)
		mediaType = m.top.DeeplinkingMediaType

		isValidDeepLink = false

		if (contentID <> invalid AND mediaType <> invalid) then
				if((Lcase(mediaType) = "episode" or Lcase(mediaType) = "movie" or LCase(mediaType) = "series")) then
						m.top.DeeplinkMsg = "Fetching details for provided id..."
						isValidDeepLink = true
				else
						m.top.DeeplinkMsg = "Provided mediaType is not supported."
				end if
		else
				if (contentID <> invalid OR mediaType <> invalid) then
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
		print "[MainScene][toastMessageTimerExpired] : "
    if (m.top.DeeplinkingContentID = "" OR m.closeDialogDuetoLoginPageDisplayed = true) then
				m.closeDialogDuetoLoginPageDisplayed = false
        m.top.DeeplinkMsg = ""
        m.toastMessageTimer.control = "stop"

				CloseDeeplinkDialog()
    end if
End sub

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
	if (m.appLaunchCompleteBeaconSent = false AND (m.appDialogInitiateBeaconSent = false OR m.appDialogCompleteBeaconSent = true))
			print "Sending AppLaunchComplete.................................................................."
			m.top.signalBeacon("AppLaunchComplete")
			m.appLaunchCompleteBeaconSent = true
	end if
end sub

sub sendAppDialogInitiateBeacon()
	if (m.appDialogInitiateBeaconSent = false)
      if (m.appLaunchCompleteBeaconSent = false)
    			sendAppLaunchCompleteBeacon()
    			print "Sending AppDialogInitiate.................................................................."
    			m.top.signalBeacon("AppDialogInitiate")
      end if
			m.appDialogInitiateBeaconSent = true
	end if
end sub

sub sendAppDialogCompleteBeacon()
	if (m.appDialogCompleteBeaconSent = false AND m.appDialogInitiateBeaconSent = true)
			print "Sending AppDialogComplete.................................................................."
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
        m.mainScenePreloader.translation="[880, 400]"
        m.mainScenePreloaderLbl.translation="[0, 600]"
    end if
end sub

sub SetApiUrls()
    baseUrl = m.InitConfigs.baseUrl
    apiKey = m.InitConfigs.apiKey
    GlobalSet("baseUrl", baseUrl)
    GlobalSet("apiKey", apiKey)
    if(m.RegistryManager.GetCookies() <> invalid)
        GlobalSet("userCookie",m.RegistryManager.GetCookies())
    end if
end sub

sub Initialize()
    if(m.RegistryManager.GetUserInfo() <> invalid)
        if(m.RegistryManager.GetUserName() <> invalid and m.RegistryManager.GetUserPassword <> invalid)
            CallSignInWithPassword(m.RegistryManager.GetUserName(), m.RegistryManager.GetUserPassword())
        end if

    else if(m.RegistryManager.GetOpenMode() <> invalid and m.RegistryManager.GetOpenMode() <> "")
        print "Mode ::::" m.RegistryManager.GetOpenMode()
        if(m.RegistryManager.GetOpenMode() = "BROWSE")
            CallGuestAPI()
        end if
    else
        ShowSelectionPage()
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
    print "OnLoginAPIResponse : "
    response = event.getData()

    if response.ok = true AND response.data <> invalid
        print "success response API: "
        m.RegistryManager.SaveUserInfo(response.data.data)
        m.headers = response.headers
        SetCookieToRegistry()
        m.RegistryManager.SaveOpenMode("LOGGEDIN")
        'm.Scene.callFunc("DeleteControls")
        m.Scene.callFunc("CreateTopBar")
        m.Scene.callFunc("ShowHomePage",true)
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
    print "OnGuestAPIResponse : "
    response = event.getData()
    if response.ok = true AND response.data <> invalid
        print "success response API: "
        m.headers = response.headers
        SetGuestCookieToRegistry()
        m.RegistryManager.SaveOpenMode("BROWSE")
        'm.Scene.callFunc("DeleteControls")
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
        m.RegistryManager.SaveCookies(cookieValueString)
        GlobalSet("userCookie",cookieValueString)
    end if

end function

function SetGuestCookieToRegistry()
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

sub OnStartIAPFlow()
    if (m.top.startIAPFlow = true)
        print "[MainScene][OnStartIAPFlow] :>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
        if (checkPurchaseIDAvailableToPurchase(m.top.IAPID) = true)
            print "Start IAP process................."
            m.SubscribeDialog = true
            ShowErrorMessageDialog("Confirm Purchase", "Do you want to subscribe to this channel's " + m.IAPitemDescription + "?", true)
        else
            ShowErrorMessageDialog("Information", "There is no subscription plan available." + chr(10) + "If you have already subscribed then please contact support team.", false)
        end if
    end if
    m.top.startIAPFlow = false
end sub

sub SetupBilling()
    if(m.InitConfigs.IsProductionRelease = true)
        m.top.IAPID = m.InitConfigs.ProductionIAPID
    else
        m.top.IAPID = m.InitConfigs.TestIAPID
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
        'print "item : " item
        subscriptions.Push(item.code + " > " + item.name + " " + item.cost)
    end for

    print "Valid purchases :: " subscriptions

    availSubscriptions = []
    for each item in m.billing.products.availForPurchase.list
        print "item : " item
        availSubscriptions.Push(item.code + " > " + item.name + " " + item.cost)
    end for
    print "Avail purchases :: " availSubscriptions

    m.top.hasRokuAccess = ItemAlreadyPurchased(m.top.IAPID)

    print  "m.top.hasRokuAccess ::::: " m.top.hasRokuAccess
    ShowHideLoader(false)
    Initialize()
end function

function On_Purchased()
    if (m.billing.purchaseResult <> invalid and m.billing.purchaseResult.issuccess)
        print "SUCCESS >>> PurchaseID : " m.billing.purchaseResult.purchaseId
        m.top.hasRokuAccess = true
        m.Scene.callFunc("DeleteControls")
        'Need to add validate receipt API. here before login API
        CallValidateTransactionAPI(m.RegistryManager.GetUserName(),m.RegistryManager.GetUserPassword(), m.billing.purchaseResult.purchaseId)

    else
        print "FAILED >> Failed to purchase"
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

    if response.ok = true AND response.data <> invalid
        print "success response API validate transaction: "
        if(response.data.data.validated = true)
            ShowErrorMessageDialog("Congratulations","You have subscribed successfully. Enjoy!",false,true)
        else
            ShowErrorMessageDialog("Error", "Your subscription is successful but not able to validate receipt. please contact support.", false,true)
        end if
    else
        print "Error Resopnse validate transaction" response
        ShowErrorMessageDialog("Error", "Your subscription is successful but not able to validate receipt. please contact support.", false,true)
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
                print "Sorry, Product seems already purchased!"
            end if
        else
              print "Great! Product available for purchase."
        end if
    else
        print "checkPurchaseIDAvailableToPurchase >>>>>>>>>>>>>>>>>> invalid purchase ID"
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
				buttons.push(CreateButtonData("Yes", "yesBtn"))
				buttons.push(CreateButtonData("No", "cancelBtn"))
		else
				buttons.push(CreateButtonData("OK", "okBtn"))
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

		if (m.isShowYesNoButtons = true)
			m.isShowYesNoButtons = false

			if (data = "0") then
          if (m.SubscribeDialog = true)
              m.billing.purchaseID = m.top.IAPID
          end if
			else

			end if
		else

		end if

    m.SubscribeDialog = false

		' Close dialog in all cases'
		CloseMessageDialog()
    m.top.IAPNoBtnSelected = true
end sub

sub messageDialogTransactionFailButtonGroup_ButtonSelected(event as dynamic)
    data = event.GetData()

    m.SubscribeDialog = false

		' Close dialog in all cases'
		CloseMessageDialog()
    CallSignInWithPassword(m.RegistryManager.GetUserName(),m.RegistryManager.GetUserPassword())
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
        m.MessageDialog.observeField("selectedButton","messageDialogTransactionFailButtonGroup_ButtonSelected")
    else
		    m.MessageDialog.observeField("selectedButton","messageDialogButtonGroup_ButtonSelected")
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

sub ShowHomePage(isReplace = false as boolean)
    m.HomePage = GetHomePageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.HomePage)
    else
        m.ViewStackManager.ShowScreen(m.HomePage)
    end if
    'setFocus(m.HomePage)
end sub

function GetHomePageObject(isReplace as boolean) as Object
    if isReplace
       m.gPageContainer.removeChild(m.HomePage)
       m.HomePage = invalid
    end if
    if m.HomePage = invalid
        m.HomePage = createObject("roSGNode", "HomePage")
        m.HomePage.visible = false
        m.HomePage.id = "HomePage"
    end if
    m.gPageContainer.appendChild(m.HomePage)
    return m.HomePage
end function

sub ShowFeaturesPage(isReplace = false as boolean)
    m.FeaturesPage = GetFeaturesPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.FeaturesPage)
    else
        m.ViewStackManager.ShowScreen(m.FeaturesPage)
    end if
    'setFocus(m.HomePage)
end sub

function GetFeaturesPageObject(isReplace as boolean) as Object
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


sub ShowSeriesPage(isReplace = false as boolean)
    m.SeriesPage = GetSeriesPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SeriesPage)
    else
        m.ViewStackManager.ShowScreen(m.SeriesPage)
    end if
    'setFocus(m.HomePage)
end sub

function GetSeriesPageObject(isReplace as boolean) as Object
    if isReplace
       m.gPageContainer.removeChild(m.SeriesPage)
       m.SeriesPage = invalid
    end if
    if m.SeriesPage = invalid
        m.SeriesPage = createObject("roSGNode", "SeriesPage")
        m.SeriesPage.visible = false
        m.SeriesPage.id = "SeriesPage"
    end if
    m.gPageContainer.appendChild(m.SeriesPage)
    return m.SeriesPage
end function


sub ShowMoviesPage(isReplace = false as boolean)
    m.MoviesPage = GetMoviesPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.MoviesPage)
    else
        m.ViewStackManager.ShowScreen(m.MoviesPage)
    end if
    'setFocus(m.HomePage)
end sub

function GetMoviesPageObject(isReplace as boolean) as Object
    if isReplace
       m.gPageContainer.removeChild(m.MoviesPage)
       m.MoviesPage = invalid
    end if
    if m.MoviesPage = invalid
        m.MoviesPage = createObject("roSGNode", "MoviesPage")
        m.MoviesPage.visible = false
        m.MoviesPage.id = "MoviesPage"
    end if
    m.gPageContainer.appendChild(m.MoviesPage)
    return m.MoviesPage
end function

sub ShowSettingsPage(isReplace = false as boolean)
    m.SettingsPage = GetSettingsPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SettingsPage)
    else
        m.ViewStackManager.ShowScreen(m.SettingsPage)
    end if
    m.SettingsPage.setFocus(true)
end sub

function GetSettingsPageObject(isReplace as boolean) as Object
    if isReplace
       m.gPageContainer.removeChild(m.SettingsPage)
       m.SettingsPage = invalid
    end if
    if m.SettingsPage = invalid
        m.SettingsPage = createObject("roSGNode", "SettingsPage")
        m.SettingsPage.visible = false
        m.SettingsPage.id = "SettingsPage"
    end if
    m.gPageContainer.appendChild(m.SettingsPage)
    return m.SettingsPage
end function

sub ShowLoginPage(isReplace = false as boolean)
    m.LoginPage = GetLoginPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.LoginPage)
    else
        m.ViewStackManager.ShowScreen(m.LoginPage)
    end if
    m.LoginPage.setFocus(true)
end sub

function GetLoginPageObject(isReplace as boolean) as Object
    m.LoginPage = invalid
    if isReplace
       m.gPageContainer.removeChild(m.LoginPage)
       m.LoginPage = invalid
    end if
    if m.LoginPage = invalid
        m.LoginPage = createObject("roSGNode", "LoginPage")
        m.LoginPage.visible = false
        m.LoginPage.id = "LoginPage"
    end if
    m.gPageContainer.appendChild(m.LoginPage)
    return m.LoginPage
end function

sub ShowRegistrationPage(isReplace = false as boolean)
    m.RegistrationPage = GetRegistrationPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.RegistrationPage)
    else
        m.ViewStackManager.ShowScreen(m.RegistrationPage)
    end if
    m.RegistrationPage.setFocus(true)
end sub

function GetRegistrationPageObject(isReplace as boolean) as Object
    m.RegistrationPage = invalid
    if isReplace
       m.gPageContainer.removeChild(m.RegistrationPage)
       m.RegistrationPage = invalid
    end if
    if m.RegistrationPage = invalid
        m.RegistrationPage = createObject("roSGNode", "RegistrationPage")
        m.RegistrationPage.visible = false
        m.RegistrationPage.id = "RegistrationPage"
    end if
    m.gPageContainer.appendChild(m.RegistrationPage)
    return m.RegistrationPage
end function

sub ShowSubscriptionPage(isReplace = false as boolean)
    m.SubscriptionPage = GetSubscriptionPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SubscriptionPage)
    else
        m.ViewStackManager.ShowScreen(m.SubscriptionPage)
    end if
    m.SubscriptionPage.setFocus(true)
end sub

function GetSubscriptionPageObject(isReplace as boolean) as Object
    m.SubscriptionPage = invalid
    if isReplace
       m.gPageContainer.removeChild(m.SubscriptionPage)
       m.SubscriptionPage = invalid
    end if
    if m.SubscriptionPage = invalid
        m.SubscriptionPage = createObject("roSGNode", "SubscriptionPage")
        m.SubscriptionPage.visible = false
        m.SubscriptionPage.id = "SubscriptionPage"
    end if
    m.gPageContainer.appendChild(m.SubscriptionPage)
    return m.SubscriptionPage
end function


sub ShowSelectionPage(isReplace = false as boolean, isForStartIAP = false as boolean)
    if(m.top.DeeplinkingMediaType <> invalid AND m.top.DeeplinkingContentID <> invalid)
        CloseDeeplinkDialog()
    end if

    m.top.isForStartIAP = isForStartIAP

    m.SelectionPage = GetSelectionPageObject(isReplace)
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.SelectionPage)
    else
        m.ViewStackManager.ShowScreen(m.SelectionPage)
    end if
    m.SelectionPage.setFocus(true)
end sub

function GetSelectionPageObject(isReplace as boolean) as Object
    'm.SelectionPage = invalid
    if isReplace
       m.gPageContainer.removeChild(m.SelectionPage)
       m.SelectionPage = invalid
    end if
    if m.SelectionPage = invalid
        m.SelectionPage = createObject("roSGNode", "SelectionPage")
        m.SelectionPage.visible = false
        m.SelectionPage.id = "SelectionPage"
    end if
    m.gPageContainer.appendChild(m.SelectionPage)
    return m.SelectionPage
end function

sub openLabelList( data as dynamic)
    m.customLabelListObj = createObject("roSGNode","CustomLabelList")
    m.top.appendChild(m.customLabelListObj)
    m.customLabelListObj.lastSelectedIndex = m.lastLabelListItemIndex
    m.customLabelListObj.contentList = data
    m.customLabelListObj.isBackgroundVisible = true
    m.customLabelListObj.text_align = "center"
    m.customLabelListObj.label_align = "center"
    m.customLabelListObj.labelSize = "[441,50]"
    m.customLabelListObj.observeField("selectedCategory","OnCategorySelected")
    m.customLabelListObj.observeField("lastSelectedIndex","OnCategorySelectedIndex")
    m.customLabelListObj.setFocus(true)
end sub

sub OnCategorySelectedIndex(event as dynamic)
    data = event.getData()
    m.lastLabelListItemIndex = data
end sub

sub OnCategorySelected(event as dynamic)
    data = event.getData()
    m.HomePage.selectedCategoryMenu = data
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
    m.HomePage = invalid
    m.SeriesPage = invalid
    m.MoviesPage = invalid
    m.SettingsPage = invalid
end sub

sub CreateTopBar()
    if (m.TopBar = invalid) then
        print "MainScene : Creating TopBar"
        m.TopBar = m.top.CreateChild("TopBar")
        m.TopBar.translation=[0,0]
        m.TopBar.observeField("selectedMenuID", "TopBar_OnPageSelected")
        m.TopBar.menuData = m.InitConfigs.MenuItems
        m.TopBar.setFocus(true)
    end if
end sub

sub TopBar_OnPageSelected(event as dynamic)
    pageNumber = event.GetData()
    print "MainScene : Selected Page Number " pageNumber
    isReplace = true

    OpenMenuPage(pageNumber, isReplace)
end sub

sub OpenMenuPage(pageNumber as string, isReplace = true as boolean)
    if (pageNumber = "home") then
        ShowHomePage(isReplace)
    else if (pageNumber = "series") then
        ShowSeriesPage(isReplace)
    else if (pageNumber = "movies") then
        ShowMoviesPage(isReplace)
    else if (pageNumber = "settings") then
        ShowSettingsPage(isReplace)
    end if
end sub

sub ShowDetailPage(filmDetail as dynamic,isReplace = false as boolean)
    m.DetailPage = GetDetailPageObject(true)
    m.DetailPage.detailData = filmDetail
    if (isReplace = true) then
        m.ViewStackManager.ReplaceScreen(m.DetailPage)
    else
        m.ViewStackManager.ShowScreen(m.DetailPage)
    end if
    m.DetailPage.setFocus(true)
end sub

function GetDetailPageObject(isReplace as boolean) as Object
    if isReplace
       m.top.removeChild(m.DetailPage)
       m.DetailPage = invalid
    end if
    if m.DetailPage = invalid
        m.DetailPage = createObject("roSGNode", "DetailPage")
        m.DetailPage.visible = false
        m.DetailPage.id = "DetailPage"
    end if

    m.top.appendChild(m.DetailPage)
    return m.DetailPage
end function

sub CreateFonts()
    if (m.fonts = invalid) then
        print "MainScene : CreateFonts"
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

function OnkeyEvent(key, press) as Boolean
    print "keyevent MainScene => " key "  " press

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
