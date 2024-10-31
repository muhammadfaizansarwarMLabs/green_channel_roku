' Remove below if we want only Pure Screen Saver and Not as application as well'
function Main(args as Dynamic)
    showSGScreen(args)
end function

function showSGScreen(args = invalid as Dynamic) as Void
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.setMessagePort(port)
    scene = screen.CreateScene("MainScene")

    InitGlobals(screen)


    if args.contentId <> invalid AND args.mediaType <> invalid
        scene.DeeplinkingContentID = LCase(args.contentId)
        scene.DeeplinkingMediaType = LCase(args.mediaType)
        scene.deepLinkingLand = true
    else
        print "[Main][No deeplinking.......]"
    end if

    screen.show()
    scene.ObserveField("exitChannel", port)

    while(true)
        msg = wait(0, port)
        msgType = type(msg)
       
        if msgType = "roSGScreenEvent"
            if msg.isScreenClosed() then
                return
            end if
        else if msgType = "roSGNodeEvent" then
            field = msg.getField()
            data = msg.getData()
           
            if field = "exitChannel" and data = true then
                END
            end if
        end if
    end while
end function
