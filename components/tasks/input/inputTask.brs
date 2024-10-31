Sub Init()
    m.top.functionName = "runInputTask"
End Sub

function runInputTask()
    port=createobject("roMessagePort")
    inObj=createobject("roInput")
    inObj.setMessagePort(port)

    while (true)
      msg=port.waitmessage(500)
      if type(msg)="roInputEvent" then
        if msg.isInput()
          inputData = msg.getInfo()

          ' pass the deeplink to UI
          if inputData.DoesExist("mediaType") and inputData.DoesExist("contentID")
              deeplink = {
                  contentId: inputData.contentID
                  mediaType: inputData.mediaType
              }
              m.top.inputData = deeplink
          end if
        end if
      end if
    end while
end function
