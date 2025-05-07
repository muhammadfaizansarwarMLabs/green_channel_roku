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
    this.GetUserSpecificSeries = UserService__GetUserSpecificSeriers
    this.GetUserFilmsStatus = UserService__GetUserFilmsStatus
    this.SetUserFilmsSavePosition = UserService__SetUserFilmsSavePosition
    this.GetUserFilmsSavePosition = UserService__GetUserFilmsSavePosition
    this.GetUserTGCSelect = UserService__GetUserTGCSelect
    this.GetUserTemsOfService = UserService__GetUserTemsOfService
    this.GetUserPrivacyPolicy = UserService__GetUserPrivacyPolicy
    this.GetUserSeriesSessionEpisode = UserService__GetUserSeriesSessionEpisode
    this.GetUserSeriesSessionSpecificEpisode = UserService__GetUserSeriesSessionSpecificEpisode
    this.GetUserViewerShipStart = UserService__GetViewership_Start
    this.GetUserViewerShipUpdate = UserService__GetViewership_Update
    this.GetUserViewerShipEnd = UserService__GetViewership_End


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
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
    end if

    return response
end function

function UserService__GetUserSeries()
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series"

    ' headers = GetTGCHeaders()
    headers = GetTGCCookiesWithHeader()

    data = invalid

    response = getRequest(path, data, headers, true)
    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function


function UserService__GetUserSpecificSeriers(requestParams as dynamic)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series/" + requestParams.ToStr()

    headers = GetTGCCookiesWithHeader()
    data = invalid

    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function


' episode api ..and.

function UserService__GetUserSeriesSessionEpisode(requestParams as dynamic, requestParams1 as dynamic)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series/" + requestParams.ToStr() + "/seasons/" + requestParams1.ToStr() + "/episodes"
    ' headers = GetTGCHeaders()
    headers = GetTGCCookiesWithHeader()

    data = invalid
    response = getRequest(path, data, headers, false)
    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function




function UserService__GetUserSeriesSessionSpecificEpisode(requestParams as dynamic, requestParams1 as dynamic, requestParams2 as dynamic)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/series/" + requestParams.ToStr() + "/seasons/" + requestParams1.ToStr() + "/episodes/" + requestParams2.ToStr()
    ' headers = GetTGCHeaders()
    headers = GetTGCCookiesWithHeader()
    data = invalid
    response = getRequest(path, data, headers, false)
    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function

function UserService__GetViewership_Start(ViewStartParams as object)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/viewership/start"

    headers = GetTGCCookiesWithHeader()

    data = ViewStartParams
    response = postRequest(path, data, headers, true)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function


function UserService__GetViewership_Update(ViewUpdateParams as object)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/viewership/update"

    headers = GetTGCCookiesWithHeader()

    data = ViewUpdateParams
    response = postRequest(path, data, headers, true)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function


function UserService__GetViewership_End(ViewUpdateParams as object)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/viewership/end"

    headers = GetTGCCookiesWithHeader()
    data = ViewUpdateParams
    response = postRequest(path, data, headers, true)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
    end if
    return response
end function



function UserService__GetUserSpecificFilm(requestParams as dynamic)
    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/films/" + requestParams.ToStr()

    headers = GetTGCCookiesWithHeader()
    ' this belowe line is required for production url
    data = invalid

    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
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
        return error(getErrorReason(response, path))
    end if

    return response
end function

function UserService__GetUserFilmsSavePosition(requestParams as dynamic)

    path = GlobalGet("baseUrl") + "wp-json/tgc/v1/user/film/" + requestParams.ToStr() + "/position"
    headers = GetTGCCookiesWithHeader()
    data = invalid
    response = getRequest(path, data, headers, false)

    if (response.isSuccess)
        return ok(ParseJSON(response.response), response.headers)
    else
        return error(getErrorReason(response, path))
    end if

    return response
end function
