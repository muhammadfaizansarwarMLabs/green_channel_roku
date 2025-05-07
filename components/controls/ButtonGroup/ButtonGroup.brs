function init()
    m.current_button_index = 0
    m.top.observeField("focusedChild", "on_focused_child")
end function

function default_focus_index_changed(evt as object)
    m.current_button_index = evt.getData()
end function

function move_focus_changed(evt as object)
    change_index(evt.getData())
end function

function manual_focus_index_changed(evt as object) as boolean

    previous_button_index = m.current_button_index
    m.current_button_index = evt.getData()

    if m.top.getChild(m.current_button_index).visible
        m.top.getChild(previous_button_index).focused = false
        m.top.getChild(m.current_button_index).focused = true
    else
        m.current_button_index = previous_button_index
    end if

    m.top.focused_index = m.current_button_index

    return true

end function

function change_index(direction as string) as boolean

    previous_button_index = m.current_button_index

    ' Moving up the array...
    if ((direction = "down" or direction = "right") and not (m.current_button_index = m.top.getChildCount() - 1)) then
        m.current_button_index = m.current_button_index + 1
    else if ((direction = "up" or direction = "left") and not (m.current_button_index = 0)) then
        m.current_button_index = m.current_button_index - 1
    else
        return false
    end if

    if m.top.getChild(m.current_button_index).visible
        m.top.getChild(previous_button_index).focused = false
        m.top.getChild(m.current_button_index).focused = true
    else
        m.current_button_index = previous_button_index
    end if

    m.top.focused_index = m.current_button_index

    return true

end function

function on_focused_child(evt as object)

    if (m.top.hasFocus() and m.top.IsInFocusChain() and m.top.visible = true) then
        m.top.getChild(m.current_button_index).focused = true
        m.top.getChild(m.current_button_index).IsSelected = false
    else
        m.top.getChild(m.current_button_index).focused = false
        m.top.getChild(m.current_button_index).IsSelected = true
    end if

end function

function onKeyEvent(key as string, press as boolean) as boolean
    ' print "[, ButtonGroup][key] " key "  " press
    ' Assumes layoutDirection horiz
    directional_keys = {
        right: true
        left: true
        up: false
        down: false
    }

    if m.top.layoutDirection = "vert" then
        directional_keys.right = false
        directional_keys.left = false
        directional_keys.up = true
        directional_keys.down = true
    end if

    handled = false
    if press then
        if (key = "back")
            handled = false
        else if (directional_keys[key] = true)
            if m.top.isTraversingAllowed = true then
                handled = change_index(key)
            else
                handled = true
            end if
        else if (key = "OK")
            handled = true

            m.top.selectedButtonID = m.top.getChild(m.current_button_index).id

            m.top.selectedOK = m.current_button_index
            m.top.getChild(m.current_button_index).selected = true


        end if

    end if

    return handled
end function
