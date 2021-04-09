function CreateViewStackManager() as object
    instance = {
        ViewStackManager: [],

        Initialize: sub(channelOffset=0 as integer, dateOffset=0 as integer)
        end sub,

        ReplaceScreen: Sub(node)
            m.HideAll()
            m.ViewStackManager = []
            m.ShowScreen(node)
        end sub,

        GetTop: function()
            top = m.ViewStackManager.peek()
            return top
        end function,

        GetTopId: function()
            id = ""
            prev = m.ViewStackManager.peek()
            if prev <> invalid
                id = prev.id
            end if

            return id
        end function,

        ShowScreen: Sub(node)
            prev = m.ViewStackManager.peek()
            if prev <> invalid
                prev.visible = false
            end if
            node.visible = true
            m.ViewStackManager.push(node)
        end sub,

        ShowScreenWithOutHidePrev: Sub(node)
            node.visible = true
            m.ViewStackManager.push(node)
        end sub,

        HideTop: Sub()
            m.HideScreen(invalid, false)
        end sub,

        FocusTop: Sub()
            node = m.ViewStackManager.peek()
            if node <> invalid
                ' ? "FocusTop Node : " node
                node.setFocus(true)
            end if
        end sub,

        HideAll: Sub()
            m.HideScreen(invalid, true)
        end sub,

        HideScreen: Sub(node as Object, hideAllViews as Boolean)
            if node = invalid OR (m.ViewStackManager.peek() <> invalid AND m.ViewStackManager.peek().isSameNode(node))
                last = m.ViewStackManager.pop()
                if last <> invalid
                    last.visible = false
                end if

                if (hideAllViews)
                     while (m.ViewStackManager.Count() > 0)
                        last = m.ViewStackManager.pop()
                        if last <> invalid
                            last.visible = false
                        end if
                    end while
                end if

                prev = m.ViewStackManager.peek()
                if prev <> invalid
                    prev.visible = true
                    prev.setFocus(true)
                end if
            end if
        end sub,

        GetViewCount: function() as integer
            return m.ViewStackManager.Count()
        end function
    }

    return instance
end function
