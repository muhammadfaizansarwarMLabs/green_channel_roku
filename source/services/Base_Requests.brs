function getRequest(path as String, data as Dynamic, headers as Dynamic, requireResponseHeaders = false as boolean) as Object
    req = createRoTransferInstance()

    port = CreateObject("roMessagePort")
    req.SetMessagePort(port)
    for each key in headers
        req.AddHeader(key, headers[key])
    end for

    compiledData = path
    delimeter = "?"
    for each key in data
        if type(data[key]) <> "roString" then value = data[key].ToStr() else value = data[key]
        compiledData = compiledData + delimeter + key + "=" + req.Escape(value)
        delimeter = "&"
    end for

    finalURL = compiledData.EncodeUri()
     ' print "[Base_Requests][getRequest][url] : " finalURL
    req.SetUrl(finalURL)

    shouldRequest = true
    retryCount = 0
    ApiRetryCount = 5

    while(shouldRequest)

        started = req.AsyncGetToString()

        if (started)
            event = wait(20000, port)
            if type(event) = "roUrlEvent"
                code = event.GetResponseCode()

                if (isSuccess(code))
                    shouldRequest = false
                    if requireResponseHeaders = true then
                      headersArray = event.GetResponseHeaders()
                      header = event.GetResponseHeadersArray()
                      successResponse = success(event.GetString(), header)
                    else
                      successResponse = success(event.GetString())
                    end if
                     'print "[Base_Requests][response] " successResponse
                    return successResponse
                else
                    print "[Base_Requests][code] " code
                    failureResponse = fail(code, event.GetFailureReason())
                    print "[Base_Requests][failureResponse] " failureResponse

                    if code = -35 and retryCount < ApiRetryCount then
                        retryCount ++
                        sleep(1000)
                    else
                        if code = -35 then
                            print "[Base_Requests][retryCount] " retryCount
                        end if
                        shouldRequest = false
                        return failureResponse
                    end if
                endif
            endif
        endif

    end while

    return fail(-1, "Timeout happen")
end function

function postRequest(path as String, data as Dynamic, headers as Dynamic, requireResponseHeaders = false as boolean) as Object
    scene = m.top.GetScene()
    req = createRoTransferInstance()
    port = CreateObject("roMessagePort")
    req.SetMessagePort(port)
    req.RetainBodyOnError(true)
    req.SetUrl(path)
    for each key in headers
        req.AddHeader(key, headers[key])
    end for

    compiledData = FormatJson(data)

    started = req.AsyncPostFromString(compiledData)

    if (started)
        event = wait(20000, port) ' 2 seconds is to small!!
        if type(event) = "roUrlEvent"
            code = event.GetResponseCode()
            if (isSuccess(code))

                if requireResponseHeaders = true then
                  headersArray = event.GetResponseHeaders()
                  header = event.GetResponseHeadersArray()
                  successResponse = success(event.GetString(), header)
                else
                  successResponse = success(event.GetString())
                end if
                 'print "BaseRequester : Success response : "  successResponse
                return successResponse
            else
                failureResponse = fail(code, event.GetString())
                print "*** BaseRequester : Post API Failed. *** response : " failureResponse
                if (code = 401 AND scene.isCheckSession = true) then
                    GlobalSet("AppToken", "")
                end if
                return failureResponse
            end if
        end if
    end if

    ' TODO MUST FIX THIS
    return fail(-1, "Timeout happen")
end function

function deleteRequest(path as String, data as Dynamic, headers as Dynamic, body = {} as Dynamic) as Object
    scene = m.top.GetScene()
    req = createRoTransferInstance()
    port = CreateObject("roMessagePort")
    req.SetMessagePort(port)
    req.setRequest("DELETE")
    req.RetainBodyOnError(true)
    req.SetUrl(path)
    for each key in headers
        req.AddHeader(key, headers[key])
    end for

    compiledData = path
    delimeter = "?"

    for each key in data
        if type(data[key]) <> "roString" then value = data[key].ToStr() else value = data[key]
        compiledData = compiledData + delimeter + key + "=" + req.Escape(value)
        delimeter = "&"
    end for

    finalURL = compiledData.EncodeUri()
    compiledBody = FormatJson(body)

    started = req.AsyncPostFromString(compiledBody)

    if (started)
        event = wait(20000, port) ' 2 seconds is to small!!
        if type(event) = "roUrlEvent"
            code = event.GetResponseCode()
            if (isSuccess(code))

                successResponse = success(event.GetString())
                ' print "BaseRequester : Success response : " ' successResponse
                return successResponse
            else
                failureResponse = fail(code, event.GetString())
                print "*** BaseRequester : Delete API Failed. *** response : " failureResponse
                if (code = 401 AND scene.isCheckSession = true) then
                    GlobalSet("AppToken", "")
                end if
                return failureResponse
            end if
        end if
    end if

    ' TODO MUST FIX THIS
    return fail(-1, "Timeout happen")
end function

function createRoTransferInstance() as Dynamic
    req = CreateObject("roUrlTransfer")
    req.EnablePeerVerification(false)
    req.EnableHostVerification(false)

    return req
end function


function isSuccess(code as Integer) as Boolean
    return code >= 200 and code < 300
end function


function success(body as String, headers = invalid as object) as Object
    result = {}
    result.isSuccess = true
    result.response = body
    result.headers = headers
    return result
end function



function fail(code as Integer, reason as String) as Object
    result = {}
    result.isSuccess = false
    result.code = code
    result.reason = reason
    result.headers = invalid
    return result
end function



function GetTGCHeaders() as Object
    storeToken = GlobalGet("apiKey")
    headers = {
      "accept": "application/json",
      "TGC-API-Authorization": storeToken,
      "Content-Type": "application/json"
    }
    return headers
end function


function GetTGCCookiesWithHeader() as object
    storeToken = GlobalGet("apiKey")
    cookies = GlobalGet("userCookie")
    headers = {
      "accept": "application/json",
      "TGC-API-Authorization": storeToken,
      "Content-Type": "application/json",
      "Cookie": cookies
    }
    return headers
end function

function GetServerHeaders() as Object
    storeToken = GlobalGet("apiKey")

    date = CreateObject("roDateTime")
    timeStamp = date.AsSeconds()

    platFormId = "2"
    deviceId = GlobalGet("DeviceUniqueId")
    requestTime = timeStamp.ToStr()
    authToken = GlobalGet("ServerAuthToken")
    if authToken = invalid then authToken = ""
    finalString = platFormId + deviceId + requestTime + authToken
    hash = GetMD5ForString(finalString)
    headers = {
      "accept": "application/json",
      "Content-Type": "application/json",
      "X-Req-Platform": platFormId,
      "X-Req-Device": deviceId,
      "X-Req-Time": requestTime,
      "X-Hash": hash,
    }
    if authToken <> "" then
        headers["X-Auth-Token"] = authToken
    end if
    return headers
end function
