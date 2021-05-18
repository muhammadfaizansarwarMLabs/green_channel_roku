sub init()
    m.theme = GlobalGet("Theme")

    m.buttonGroup = m.top.findNode("buttonGroup")
    m.buttonGroup.observeField("selectedOK", "on_selectedOK_changed")

    m.header = m.top.findNode("header")
    m.message = m.top.findNode("message")

    m.top.observeField("visible", "onVisibleChange")

    m.showAnimation = m.top.findNode("showAnimation")
    m.showAnimation.control = "start"

    m.rectBackground = m.top.findNode("rectBackground")

    SetupColor()
    SetupFonts()
end sub

sub SetupColor()
    if m.theme.IsLightTheme = true then
        m.rectBackground.color = m.theme.White
    else
        m.rectBackground.color = "#000000"
    end if
end sub

sub SetupFonts()
    m.fonts = GlobalGet("Fonts")
    m.header.font = m.fonts.NunitoRegular50
    m.message.font = m.fonts.NunitoRegular40
end sub

''' @Events
sub onVisibleChange()
	if m.top.visible = true then
  else
     m.showAnimation.control = "stop"
	end if
end sub

sub buttons_Changed()
    'print "In Dialog : buttons : " m.top.buttons
    buttons = m.top.buttons

    buttonWidth = 500
    itemSpacing = 25

    for i = 0 to buttons.count()-1
        content = CreateObject("roSGNode", "RectangularButton")
        content.id = buttons[i].id
        content.title = buttons[i].title

        if (buttons[i].focusBlendColor <> invalid AND buttons[i].focusBlendColor <> "")
            content.focusBlendColor = buttons[i].focusBlendColor
        else
            content.unFocusBlendColor = m.theme.GrayOne
        end if
        content.width = buttonWidth
        content.height = "80"
        m.buttonGroup.appendChild(content)
    end for

    yHeaderPos = 400
    yMessagePos = 500
    yButtonPos = 650

    if (m.top.yPos <> 0)
''      print "m.top.yPos --- " m.top.yPos

      yHeaderPos = m.top.yPos
      yMessagePos = yHeaderPos + 100
      yButtonPos = yMessagePos + 100
    end if

    m.header.translation = [0,yHeaderPos]
    m.message.translation = [110,yMessagePos]

    if (buttons.count() = 1)
        xPos =  (1920 - buttonWidth) / 2
        m.buttonGroup.translation = [xPos,yButtonPos]
    else if (buttons.count() = 2)
        xPos =  (1920 - buttonWidth - buttonWidth - 25) / 2
        m.buttonGroup.translation = [xPos,yButtonPos]
    end if
end sub

sub on_selectedOK_changed()
    m.top.selectedButton = m.buttonGroup.selectedOK.tostr()
end sub

'default keys handler
function onKeyEvent(key as string, press as boolean) as boolean
    print "[MessageDialog][key] " key "  " press
  'print "                    Message Page : Key = " key " Press = " press
    if (press) then
      ' Button handling'
        if key = "back" then
            m.top.selectedButton = "back"
        end if
    end if

    return true
end function
