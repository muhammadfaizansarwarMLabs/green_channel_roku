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
    SetApiUrls()
    CreateFonts()
    Initialize()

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
    m.mainScenePreloaderLbl.font = m.fonts.Nunitobold30
end sub

sub ShowHideLoader(isShow as boolean, message = "Please wait..." as string, isCenter = false as boolean, isRight = false as boolean, isBottom = false as boolean)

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
        CreateTopBar()
        ShowHomePage(true)
    else if(m.RegistryManager.GetOpenMode() <> invalid and m.RegistryManager.GetOpenMode() <> "")
        print "Mode ::::" m.RegistryManager.GetOpenMode()
        CreateTopBar()
        ShowHomePage(true)
    else
        ShowSelectionPage()
    end if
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


sub ShowSelectionPage(isReplace = false as boolean)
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
