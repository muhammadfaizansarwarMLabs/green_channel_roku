sub init()
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    m.InitConfigs = GlobalGet("InitConfigs")
    m.labelList = m.top.findNode("customLabelListId")
    m.backgroundRect = m.top.findNode("backgroundRect")

    m.labelList.observeField("itemSelected", "onItemSelected")
    m.top.observeField("contentList", "onContentChange")
    m.top.observeField("focusedChild", "OnFocusedChild")
    m.lastSelectedIndex = 0
    setFonts()

    ' m.labelList.vertFocusAnimationStyle = "floatingFocus"

end sub

sub onItemSelected(event as dynamic)
    data = event.getData()
    m.lastSelectedIndex = data
    m.top.lastSelectedIndex = data
    m.top.selectedCategory = m.top.contentList.result[data]
end sub

sub OnLabelSizeChanged()
    m.labelList.itemSize = m.top.labelSize
end sub

sub OnLabelAlignChanged()
    if(m.top.label_align = "left")
        m.labelList.translation = [20, 0]
    else
        labelListRect = m.labelList.boundingRect()
        centerx = (1920 - labelListRect.width) / 2
        centery = (1080 - labelListRect.height) / 2
        m.labelList.translation = [centerx, centery]
    end if
end sub

sub OnTextAlignChanged()
    if(m.top.text_align <> invalid)
        m.labelList.textHorizAlign = m.top.text_align
    end if
end sub

sub OnBackgroundVisibleChanged()
    m.backgroundRect.visible = m.top.isBackgroundVisible
end sub

sub onContentChange()
    m.mainContent = createObject("RoSGNode", "ContentNode")
    addSection("")
    for each item in m.top.contentList.result
        addItem(item.ToStr())
    end for
    m.labelList.content = m.mainContent
    m.labelList.setFocus(true)
    m.labelList.jumpToItem = m.top.lastSelectedIndex
end sub

sub setFonts()
    m.labelList.font = m.fonts.NunitoRegular30
    m.labelList.focusedFont = m.fonts.NunitoRegular34
end sub

sub addSection(sectiontext as string)
    m.sectionContent = m.mainContent.createChild("ContentNode")
    m.sectionContent.CONTENTTYPE = "SECTION"
    m.sectionContent.TITLE = ""
end sub

sub addItem(itemtext as string)
    item = m.sectionContent.createChild("ContentNode")
    item.title = itemtext
end sub

sub SetupFonts()

end sub

sub setupColor()

end sub

sub OnFocusedChild()
    ? "CustomLabelList : Focus child change"
    if(m.top.hasFocus())
        m.labelList.setFocus(true)
        m.labelList.jumpToItem = m.top.lastSelectedIndex
    end if
end sub


function onKeyEvent(key as string, press as boolean) as boolean
    ' print "keyevent CustomLabelList => " key " "press
    result = false
    if press
        if key = "back"
            if(m.top.contentList.page <> "settings" and m.top.contentList.page <> "series")
                m.Scene.callFunc("hideLabelList")
                result = true
            end if
        end if
    end if
    return result
end function
