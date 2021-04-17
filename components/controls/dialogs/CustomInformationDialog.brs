sub init()
    print "CustomInformationDialog : Init"
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.informationMainLabel = m.top.findNode("informationMainLabel")
    m.descriptionLabel = m.top.findNode("descriptionLabel")
    m.top.observeField("focusedChild","OnFocusedChild")
    SetupFonts()
    setupColor()
end sub


sub SetupFonts()
    m.informationMainLabel.font = m.fonts.NunitoExtrabold50
    m.descriptionLabel.font = m.fonts.NunitoRegular26
end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "CustomInformationDialog : Focus child change"
    if(m.top.hasFocus())
        m.descriptionLabel.setFocus(true)
    end if
end sub


function onKeyEvent(key as String, press as Boolean) as Boolean
    print "keyevent CustomInformationDialog => " key " "press
    result = true
    if press then
        if key = "ok"

        else if key = "right"
            result = true
        else if key = "back"
            if(m.top.id = "TermsOfUseDialog")
                print"back cutom info"
                m.top.isBackPressed= true
                result = true
            else if(m.top.id = "PrivacyPolicyDialog")
                m.top.isBackPressed = true
                result = true
            else
                m.top.isBackPressed = true
                result = true
            end if

        end if
    end if
    return result
end function
