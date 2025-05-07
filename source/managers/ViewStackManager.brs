function CreateViewStackManager() as object
    instance = {
        ViewStackManager: [],

        Initialize: sub(channelOffset = 0 as integer, dateOffset = 0 as integer)
        end sub,

        ReplaceScreen: sub(node)
            m.HideAll()
            m.ViewStackManager = []
            m.ShowScreen(node)
        end sub,

        ReplaceDetailScreen: sub(node)
            m.HideScreen(invalid, false)
            seriesDetail = m.ViewStackManager.pop()

            if seriesDetail <> invalid
                seriesDetail.visible = false
            end if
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

        ShowScreen: sub(node)
            prev = m.ViewStackManager.peek()
            if prev <> invalid
                prev.visible = false
            end if
            node.visible = true
            m.ViewStackManager.push(node)
        end sub,

        ShowScreenWithOutHidePrev: sub(node)
            node.visible = true
            m.ViewStackManager.push(node)
        end sub,

        HideTop: sub()
            m.HideScreen(invalid, false)
        end sub,

        FocusTop: sub()
            node = m.ViewStackManager.peek()
            if node <> invalid
                ' ? "FocusTop Node : " node
                node.setFocus(true)
            end if
        end sub,

        HideAll: sub()
            m.HideScreen(invalid, true)
        end sub,

        HideScreen: sub(node as object, hideAllViews as boolean)

            if node = invalid or (m.ViewStackManager.peek() <> invalid and m.ViewStackManager.peek().isSameNode(node))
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
