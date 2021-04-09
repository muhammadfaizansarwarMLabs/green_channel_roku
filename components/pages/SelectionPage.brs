sub init()
    print "SelectionPage : Init"

    SetLocals()
    SetControls()
    SetObservers()
    SetupFonts()
    setupColor()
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

sub on_bBrowseBtn_button_pressed()
    print"browse"
    m.Scene.callFunc("DeleteControls")
    m.Scene.callFunc("CreateTopBar")
    m.Scene.callFunc("ShowHomePage",true)
    m.RegistryManager.SaveOpenMode("BROWSE")
end sub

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
