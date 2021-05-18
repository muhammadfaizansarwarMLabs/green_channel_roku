function init()
    m.grpMain = m.top.FindNode("grpMain")

    m.background = m.top.FindNode("background")

    m.selectedBar = m.top.findNode("selectedBar")

    m.title      = m.top.FindNode("title")
    m.titleZoom      = m.top.FindNode("titleZoom")
    m.titleHidden      = m.top.FindNode("titleHidden")
    m.title_placeholder      = m.top.FindNode("title_placeholder")
    m.title_placeholder_Zoom      = m.top.FindNode("title_placeholder_Zoom")

    m.subtitle = m.top.findNode("subtitle")

    m.titleZoom.opacity = 0
    m.title_placeholder_Zoom.opacity = 0

    app_info = CreateObject("roAppInfo")

    m.theme = GlobalGet("Theme")

    m.button_theme = {
      focused: {
        blend_color: m.theme.PrimaryAccentColor
        font_color: "#000000"
      }
      unfocused: {
        blend_color: m.theme.ButtonBackgroundColorUnfocus
        font_color: m.theme.White
      }
    }

    m.background.visible = true
    m.background.blendColor = m.button_theme.unfocused.blend_color
    m.title.color = m.button_theme.unfocused.font_color
    m.titleZoom.color = m.button_theme.unfocused.font_color
    m.title_placeholder.color = m.button_theme.unfocused.font_color
    m.title_placeholder_Zoom.color = m.button_theme.unfocused.font_color

    InitializeControlTexts()
end function

sub InitializeControlTexts()
    SetupFonts()
    CheckSubTitlePosition()
    m.top.title = m.top.title
    m.top.title_placeholder = m.top.title_placeholder
end sub

function itemContentChanged()
    itemData = m.top.itemContent

    if (m.top.hideBackground <> itemData.hideBackground)
        m.top.hideBackground = itemData.hideBackground
    end if

    if (m.top.hideOnUnFocus <> itemData.hideOnUnFocus)
        m.top.hideOnUnFocus = itemData.hideOnUnFocus
    end if

    if (m.top.focusedImage <> itemData.focusedImage)
        m.top.focusedImage = itemData.focusedImage
    end if

    if (m.top.title <> itemData.title)
        m.top.title = itemData.title
        m.top.titleZoom = itemData.title
    end if

    if (m.top.title_placeholder <> itemData.title_placeholder)
        m.top.title_placeholder = itemData.title_placeholder
        m.top.title_placeholder_Zoom = itemData.title_placeholder
    end if

    if (m.top.maximumWidth <> itemData.maximumWidth)
        m.top.maximumWidth = itemData.maximumWidth
    end if

    if (m.top.width <> itemData.width)
        m.top.width = itemData.width
    end if

    if (m.top.height <> itemData.height)
        m.top.height = itemData.height
    end if

    if (m.top.fill_rect_width <> itemData.fill_rect_width)
        m.top.fill_rect_width = itemData.fill_rect_width
    end if

    if (m.top.fill_rect_height <> itemData.fill_rect_height)
        m.top.fill_rect_height = itemData.fill_rect_height
    end if

    if (m.top.fill_rect_color <> itemData.fill_rect_color)
        m.top.fill_rect_color = itemData.fill_rect_color
    end if

    if (m.top.focusBlendColor <> itemData.focusBlendColor)
        m.top.focusBlendColor = itemData.focusBlendColor
    end if

    if (m.top.unFocusBlendColor <> itemData.unFocusBlendColor)
        m.top.unFocusBlendColor = itemData.unFocusBlendColor
    end if

    if (m.top.focusFontColor <> itemData.focusFontColor)
        m.top.focusFontColor = itemData.focusFontColor
    end if

    if (m.top.unFocusFontColor <> itemData.unFocusFontColor)
        m.top.unFocusFontColor = itemData.unFocusFontColor
    end if

    if (m.top.subTitle <> itemData.subTitle)
        m.top.subTitle = itemData.subTitle
    end if

    if (m.top.imageUri <> itemData.imageUri)
        m.top.imageUri = itemData.imageUri
    end if

    if (m.top.font_size_text <> itemData.font_size_text)
        m.top.font_size_text = itemData.font_size_text
    end if

    m.top.focused = itemData.focused
    m.top.selected = itemData.selected
end function

function SetupFonts(fontSize = "NunitoSemibold24" as string)
    m.fonts = GlobalGet("Fonts")
    font = m.fonts.NunitoSemibold24
    if (font <> invalid) then
        m.title.font = font
        m.titleZoom.font = font
        m.title_placeholder.font = font
        m.title_placeholder_Zoom.font = font
        m.titleHidden.font = font
    else
        print "*** Error RectangularButton *** : Required fonts not found"
    end if
end function


function on_maxWidth_change(evt as Object)
    m.maxWidth = evt.getData()
end function

sub on_isTextBox_change()
    m.button_theme_textBox = {
      focused: {
        blend_color: m.theme.PrimaryAccentColor
        font_color: "#000000"
      }
      unfocused: {
        blend_color: m.theme.White
        font_color: m.theme.ButtonBackgroundColorUnfocus
      }
    }

    m.background.visible = true
    m.background.blendColor = m.button_theme_textBox.unfocused.blend_color
    m.title.color = m.button_theme_textBox.unfocused.font_color
    m.titleZoom.color = m.button_theme_textBox.unfocused.font_color
    m.title_placeholder.color = m.button_theme_textBox.unfocused.font_color
    m.title_placeholder_Zoom.color = m.button_theme_textBox.unfocused.font_color
end sub

sub CheckSubTitlePosition()
    if IsNullOrEmpty(m.top.subTitle) then
        m.subtitle.visible = false
        return
    end if

    m.subtitle.text = m.top.subTitle
    m.subTitle.font = m.fonts.medium28
    m.subtitle.color = m.theme.SubLabelColor
    totalWidth = m.top.width.toint()
    m.subTitle.maxWidth = totalWidth * 0.6
    m.subTitle.height = m.top.height.toint()

    if m.top.buttonType = "textBox" then
      m.subTitle.translation = [totalWidth - m.subTitle.maxWidth - 20, 0]
      m.subtitle.visible = true
    end if
end sub

function on_focused_changed(evt as Object)

    scale = 1.0
    if (evt.getData() = false)
        if(m.top.isTextBox = true)
            m.background.blendColor = m.button_theme_textBox.unfocused.blend_color
            m.title.color    = m.button_theme_textBox.unfocused.font_color
            m.titleZoom.color    = m.button_theme_textBox.unfocused.font_color
            m.title_placeholder.color = m.button_theme_textBox.unfocused.font_color
            m.title_placeholder_Zoom.color = m.button_theme_textBox.unfocused.font_color

            m.background.visible = not m.top.hideOnUnFocus

            if (m.top.isZoom)
              scale = 1.0
              m.title.opacity = 1
              m.titleZoom.opacity = 0
              m.title_placeholder.opacity = 1
              m.title_placeholder_Zoom.opacity = 0
            end if
        else
            m.background.blendColor = m.button_theme.unfocused.blend_color
            m.title.color    = m.button_theme.unfocused.font_color
            m.titleZoom.color    = m.button_theme.unfocused.font_color
            m.title_placeholder.color = m.button_theme.unfocused.font_color
            m.title_placeholder_Zoom.color = m.button_theme.unfocused.font_color

            m.background.visible = not m.top.hideOnUnFocus
            if (m.top.isZoom)
              scale = 1.0
              m.title.opacity = 1
              m.titleZoom.opacity = 0
              m.title_placeholder.opacity = 1
              m.title_placeholder_Zoom.opacity = 0
            end if
        end if
    else
        m.background.blendColor = m.button_theme.focused.blend_color
        m.title.color    = m.button_theme.focused.font_color
        m.titleZoom.color    = m.button_theme.focused.font_color
        m.title_placeholder.color = m.button_theme.focused.font_color
        m.title_placeholder_Zoom.color = m.button_theme.focused.font_color

        m.background.visible = true
        if (m.top.isZoom)
          scale = 1.1
          m.title.opacity = 0
          m.titleZoom.opacity = 1
          m.title_placeholder.opacity = 0
          m.title_placeholder_Zoom.opacity = 1
        end if
    end if

    if (m.top.hideBackground = true)
        m.background.visible = false
    end if

    if (m.top.isZoom)
        scaleW = (m.grpMain.BoundingRect().width) / 2
        scaleH = (m.grpMain.BoundingRect().height) / 2
        m.grpMain.scaleRotateCenter = [ scaleW, scaleH ]
        m.grpMain.scale = [scale, scale]
    else
        m.titleZoom.visible = false
        m.title_placeholder_Zoom.visible = false
    end if
end function

function on_focusedImage_changed(evt as object)
    if (IsNullOrEmpty(m.top.focusedImage) =  false)
        m.background.uri = m.top.focusedImage
    end if
end function

function on_title_placeholder_change(evt as object)
    m.title_placeholder.text = evt.getData()
    m.title_placeholder_Zoom.text = evt.getData()
end function

function on_rect_border_fontsize_change(evt as object)

    fontSizeText = evt.getData()
    SetupFonts(fontSizeText)
end function


function on_title_change(evt as Object)
    m.title.text = evt.getData()
    m.titleZoom.text = evt.getData()
    if(m.title.text = "BROWSE CONTENT")
        m.button_theme = {
          focused: {
            blend_color: m.theme.PrimaryAccentColor
            font_color: "#000000"
          }
          unfocused: {
            blend_color: "#00000000"
            font_color: m.theme.PrimaryAccentColor
          }
        }
        m.background.visible = true
        m.background.blendColor = m.button_theme.unfocused.blend_color
        m.title.color = m.button_theme.unfocused.font_color
        m.titleZoom.color = m.button_theme.unfocused.font_color
        m.title_placeholder.color = m.button_theme.unfocused.font_color
        m.title_placeholder_Zoom.color = m.button_theme.unfocused.font_color
    else
        m.button_theme = {
          focused: {
            blend_color: m.theme.PrimaryAccentColor
            font_color: "#000000"
          }
          unfocused: {
            blend_color: m.theme.ButtonBackgroundColorUnfocus
            font_color: m.theme.White
          }
        }
    end if
    if m.title.text <> ""
      m.title_placeholder.visible = false
      m.title_placeholder_Zoom.visible = false
      m.title.visible = true
      m.titleZoom.visible = true

      m.titleHidden.text = m.title.text
      textWidth = m.titleHidden.BoundingRect().width
      if textWidth > m.top.width.toint() then
          textWidth = textWidth + 10
          if (textWidth > m.top.maximumWidth.toint())
              textWidth = m.top.maximumWidth.toint()
          end if
          m.top.width = textWidth.tostr()
      end if

    else
      m.title_placeholder_Zoom.visible = true
      m.titleZoom.visible = false
      m.title_placeholder.visible = true
      m.title.visible = false
    end if

end function

function on_subtitle_change(evt as Object)
    m.subtitle.text = evt.getData()
end function

function on_focusBlendColor_change(evt as Object)
    m.button_theme.focused.blend_color = evt.getData()
end function

function on_unFocusBlendColor_change(evt as Object)
    m.button_theme.unfocused.blend_color = evt.getData()
    m.background.blendColor = m.button_theme.unfocused.blend_color
end function

function on_focusFontColor_change(evt as Object)
    m.button_theme.focused.font_color = evt.getData()
end function

function on_unFocusFontColor_change(evt as Object)
    m.button_theme.unfocused.font_color = evt.getData()

    if (m.top.focused = false)
        m.title.color = m.button_theme.unfocused.font_color
        m.titleZoom.color = m.button_theme.unfocused.font_color
        m.title_placeholder.color = m.button_theme.unfocused.font_color
        m.title_placeholder_Zoom.color = m.button_theme.unfocused.font_color
    end if
end function

function on_hideBackground_changed(evt as Object)
    m.background.visible = not evt.getData()
end function


function on_width_change(evt as Object)
    new_value = evt.getData()

    if (m.top.maximumWidth = "")
        m.top.maximumWidth = new_value
    end if

    m.titleHidden.text = m.title.text
    textWidth = m.titleHidden.BoundingRect().width
    if textWidth > new_value.toint() then
        textWidth = textWidth + 10

        if (textWidth > m.top.maximumWidth.toint())
            textWidth = m.top.maximumWidth.toint()
        end if
        new_value = textWidth.tostr()
        m.selectedBar.width = new_value.toint() - 20
        m.selectedBar.translation = [(new_value.toint() - m.selectedBar.width) / 2, m.top.height.toint()]
        m.top.width = new_value
    end if

    m.background.width = new_value

    m.title.width      = (new_value.toint() - 10).tostr()
    m.titleZoom.width      = (new_value.toint()).tostr()
    m.title_placeholder.width      = (new_value.toint() - 10).tostr()
    m.title_placeholder_Zoom.width      = (new_value.toint()).tostr()
end function

function on_height_change(evt as Object)
    new_value = evt.getData()

    m.background.height = new_value
    m.title.height      = new_value
    m.title_placeholder.height      = new_value
    m.titleZoom.height      = new_value
    m.title_placeholder_Zoom.height      = new_value
end function

function on_buttonSelection_value_change(evt as Object)
    if m.top.showSelectionBar = true then
        isSelected = evt.getData()
        if isSelected = true then
            m.selectedBar.width = m.top.width.toint() / 2
            m.selectedBar.translation = [(m.top.width.toint() - m.selectedBar.width) / 2, m.top.height.toint()]
            m.selectedBar.color = m.theme.MainLabelColor
            m.title.color = m.theme.MainLabelColor
            m.titleZoom.color = m.theme.MainLabelColor
            m.title_placeholder.color = m.theme.MainLabelColor
            m.title_placeholder_Zoom.color = m.theme.MainLabelColor
          else
            m.selectedBar.visible = false
        end if
    end if
end function
