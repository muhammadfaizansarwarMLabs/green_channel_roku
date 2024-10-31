function UserService()
    gThis = GetGlobalAA()
    if gThis.userService = invalid then
        gThis.userService = UserService__New()
    end if

    return gThis.userService
end function

function UserService__New()
    this = {}
    this.LoginUser = UserService__LoginUser
    this.LogoutUser = UserService__LogoutUser
    this.RegisterUser = UserService__RegisterUser
    this.GuestUser = UserService__GuestUser
    this.ValidateTransaction = UserService__ValidateTransaction
    this.ValidateUserService = UserService__ValidateUser

    return this
end function


function UserService__ValidateTransaction(requestParams as object)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/validate_transaction"
    ' path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/validate"


    headers = GetTGCCookiesWithHeader()

    data = requestParams

    response = postRequest(path, data, headers,true)
    if (response.isSuccess)
        return ok(ParseJSON(response.response),response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function


function UserService__ValidateUser()
     path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/validate"


    headers = GetTGCCookiesWithHeader()
    ' headers = GetTGCHeaders()

    data = invalid

    response = getRequest(path, data, headers,true)
    

    if (response.isSuccess)

        return ok(ParseJSON(response.response),response.headers)
    else
 
        return error(getErrorReason(response,path))
    end if

    return response
end function



function UserService__GuestUser()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/guest"

    headers = GetTGCHeaders()

    data = invalid

    response = getRequest(path, data, headers, true)
    if (response.isSuccess)
        return ok(ParseJSON(response.response),response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function


function UserService__LoginUser(requestParams as object)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/login"
 
    headers = GetTGCHeaders()


    data = requestParams
 
    response = postRequest(path, data, headers,true)
    if (response.isSuccess)
        return ok(ParseJSON(response.response),response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function

function UserService__LogoutUser()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/logout"

    headers = GetTGCCookiesWithHeader()

    data = invalid

    response = getRequest(path, data, headers,false)
    if (response.isSuccess)
        return ok(ParseJSON(response.response),response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function

function UserService__RegisterUser(requestParams as object)
    ' path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/register" temp_change
    path =GlobalGet("baseUrl") + "wp-json/tgc/v1/user/register"
   

    headers = GetTGCHeaders()

    data = requestParams

    response = postRequest(path, data, headers)
    if (response.isSuccess)
        return ok(ParseJSON(response.response))
    else
        return error(getErrorReason(response,path))

    end if

    return response
end function

