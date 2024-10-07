sub init()
    ' print "TopBar : Init"
    m.Scene = m.top.GetScene()
    m.theme = GlobalGet("theme")

    m.RegistryManager = CreateRegistryManager()
    m.optionsGrid = m.top.findNode("optionsGrid")
    m.optionsGrid.ObserveField("itemFocused", "OnOptionFocused")
    m.optionsGrid.ObserveField("itemSelected", "OnOptionSelected")
    m.optionsGrid.focusBitmapBlendColor = m.theme.PrimaryAccentColor
    m.top.observeField("focusedChild", "OnFocusedChild")

end sub

sub OnFocusedChild()
    if (m.top.IsInFocusChain() and m.top.hasFocus()) then
        m.optionsGrid.setFocus(true)
        SetMenuFocusItem()
    end if
end sub

sub SetMenuFocusItem()
  if (m.top.selectedMenuID <> invalid )
      JumpToLastSelected()
  end if
end sub

function CreateMenuItems()
    ' print "TopBar : CreateMenuItems : " ' m.top.menudata
    buttons = CreateObject("roSGNode", "ContentNode")

    menuData = m.top.menuData
    firstItem = true

    For each item in menuData
        isItemAllowed = true
        menu = buttons.CreateChild("ContentNode")
        isSelected = false
        if (firstItem = true)
            firstItem = false
            isSelected = true
        end if
        menu.setFields({
                title: item.title
            })
        menu.addFields({
                menuId: item.menuId
                selectedIcon: item.selectedIcon
                normalIcon: item.normalIcon
                component: item.component
                isSelected: isSelected
                hideText: false
            })
    End For
    m.optionsGrid.itemSize = [150,60]
    m.optionsGrid.columnSpacings = [15,15,15,15]
    m.optionsGrid.columnWidths = [150,165,175,210]
    m.optionsGrid.content = buttons
end function

sub OnOptionFocused(event as Object)
    if (m.optionsGrid.itemFocused = -1)
        m.optionsGrid.setFocus(true)
    end if
end sub

sub OnOptionSelected(event as Object)
    if (m.optionsGrid.itemFocused = -1)
        m.optionsGrid.setFocus(true)
    end if
    selectedOptionMenuId = m.optionsGrid.content.getChild(m.optionsGrid.itemFocused).menuId
    SelectOption(selectedOptionMenuId)
    m.top.selectedMenuID = selectedOptionMenuId
end sub

sub SelectOption(selectedOptionMenuId as String)
    UpdateselectedOptionData(selectedOptionMenuId)
end sub

sub UpdateselectedOptionData(selectedOptionMenuId as String)
    for index = 0 to m.optionsGrid.content.getChildCount() - 1
        child = m.optionsGrid.content.getChild(index)
        if child.menuId = selectedOptionMenuId
            child.isselected = true
        else
            child.isselected = false
        end if
    end for
end sub

sub JumpToLastSelected()
    for index = 0 to m.optionsGrid.content.getChildCount() - 1
        child = m.optionsGrid.content.getChild(index)
        if child.isselected = true
          m.optionsGrid.jumpToItem = index
          m.optionsGrid.setFocus(true)
          exit for
        end if
    end for
end sub

sub JumpToSpecificMenuId(menuId as string, isShouldFocus = true)
    for index = 0 to m.optionsGrid.content.getChildCount() - 1
        child = m.optionsGrid.content.getChild(index)
        if child.menuId = menuId
          m.optionsGrid.jumpToItem = index
          if (isShouldFocus)
            m.optionsGrid.setFocus(true)
          end if
          exit for
        end if
    end for
end sub
