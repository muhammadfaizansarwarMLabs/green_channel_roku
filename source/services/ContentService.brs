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
    this.GetUserSpecificFilm = UserService__GetUserSpecificFilm
    this.GetUserFilmsGenres = UserService__GetUserFilmsGenres
    this.GetUserSeries = UserService__GetUserSeries
    this.GetUserFilmsStatus = UserService__GetUserFilmsStatus
    this.SetUserFilmsSavePosition = UserService__SetUserFilmsSavePosition
    this.GetUserFilmsSavePosition = UserService__GetUserFilmsSavePosition
    this.GetUserTGCSelect = UserService__GetUserTGCSelect
    this.GetUserTemsOfService = UserService__GetUserTemsOfService
    this.GetUserPrivacyPolicy = UserService__GetUserPrivacyPolicy
    this.GetUserSeriesSession = UserService__GetUserSeriesSessions
    this.GetUserSeriesSessionEpisode = UserService__GetUserSeriesSessionEpisode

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
        return error(getErrorReason(response,path))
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
        return error(getErrorReason(response,path))
    end if

    return response
end function

function UserService__GetUserTGCSelect()
  ' path = GlobalGet("baseUrl") + "wp-json/tgc/v1/site/tgc-select"
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/carousel_films"

 
    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)
 
    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function

function UserService__GetUserSeries()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function

' sesson api ....

function UserService__GetUserSeriesSessions(requestParams as dynamic)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series/"+requestParams.ToStr()+"/season/1"

    ' headers = GetTGCHeaders()
    headers = GetTGCCookiesWithHeader()

    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function

' episode api ..and. 

function UserService__GetUserSeriesSessionEpisode(requestParams as dynamic)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series/"+requestParams.ToStr()+"/season/1/episode/1"

    ' headers = GetTGCHeaders()
    headers = GetTGCCookiesWithHeader()

    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function


function UserService__GetUserFilms()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/films"
    ' path = GlobalGet("baseUrl") + "wp-json/tgc/v1/carousel_films"


    headers = GetTGCHeaders()

    data = invalid
    response = getRequest(path, data, headers, false)


    if (response.isSuccess)

        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if
    return response
end function



function UserService__GetUserSpecificFilm(requestParams as dynamic)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/films/"+requestParams.ToStr()
 
    headers = GetTGCCookiesWithHeader()
    ' this belowe line is required for production url   
    data = invalid

    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
    end if

    return response
end function


function UserService__GetUserFilmsGenres()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/genres"

    headers = GetTGCHeaders()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response,path))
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
        return error(getErrorReason(response,path))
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
        return error(getErrorReason(response,path))
    end if

    return response
end function

function UserService__GetUserFilmsSavePosition(requestParams as dynamic)

      path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/film/"+requestParams.ToStr()+"/position"
      headers = GetTGCCookiesWithHeader()
      data = invalid
      response = getRequest(path, data, headers, false)

      if (response.isSuccess)
          return ok(ParseJSON(response.response), response.headers)
      else
          return error(getErrorReason(response,path))
      end if

      return response
end function
