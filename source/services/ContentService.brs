function ContentService()
    gThis = GetGlobalAA()
    if gThis.contentService = invalid then
        gThis.contentService = ContentService__New()
    end if

    return gThis.contentService
end function

function ContentService__New()
    this = {}

    this.GetUserFilms = UserService__GetUserFilms
    this.GetUserFilmsGenres = UserService__GetUserFilmsGenres
    this.GetUserSeries = UserService__GetUserSeries
    this.GetUserFilmsStatus = UserService__GetUserFilmsStatus
    this.SetUserFilmsSavePosition = UserService__SetUserFilmsSavePosition
    this.GetUserFilmsSavePosition = UserService__GetUserFilmsSavePosition
    this.GetUserTGCSelect = UserService__GetUserTGCSelect
    this.GetUserTemsOfService = UserService__GetUserTemsOfService
    this.GetUserPrivacyPolicy = UserService__GetUserPrivacyPolicy
    return this
end function

function UserService__GetUserPrivacyPolicy()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/site/subscription/description"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function

function UserService__GetUserTemsOfService()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/site/tos"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function

function UserService__GetUserTGCSelect()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/site/tgc-select"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function

function UserService__GetUserSeries()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/series"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function


function UserService__GetUserFilms()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/films"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function


function UserService__GetUserFilmsGenres()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/films/genres"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function


function UserService__GetUserFilmsStatus()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/films/status"

    headers = GetTGCCookiesWithHeader()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function


function UserService__SetUserFilmsSavePosition(requestParams as object)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/film/position"

    headers = GetTGCCookiesWithHeader()
    data = requestParams
    response = postRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response))
    end if

    return response
end function

function UserService__GetUserFilmsSavePosition(requestParams as dynamic)

      path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/film/"+requestParams.ToStr()+"/position"
      print path
      headers = GetTGCCookiesWithHeader()
      data = invalid
      response = getRequest(path, data, headers, false)

      if (response.isSuccess)
          return ok(ParseJSON(response.response), response.headers)
      else
          return error(getErrorReason(response))
      end if

      return response
end function
