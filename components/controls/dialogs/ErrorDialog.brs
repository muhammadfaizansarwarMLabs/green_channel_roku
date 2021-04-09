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

    m.tryAgainBtn = m.top.findNode("tryAgainBtn")
    m.tryAgainBtn.title = "TRY AGAIN"
    m.tryAgainBtn.observeField("selected", "on_btryAgainBtn_button_pressed")

    SetupFonts()
    setupColor()
end sub

sub on_btryAgainBtn_button_pressed()
    print "try again pressed."
    parentObj = m.top.getParent()
    parentObj.callFunc("ShowHideErrorDialog")

end sub

sub SetupFonts()
    m.informationMainLabel.font = m.fonts.NunitoExtrabold50
    m.descriptionLabel.font = m.fonts.NunitoRegular26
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

        else if key = "right"
            result = true
        else if key = "back"
            parentObj = m.top.getParent()
            parentObj.callFunc("ShowHideErrorDialog")
            result = true

        end if
    end if
    return result
end function
