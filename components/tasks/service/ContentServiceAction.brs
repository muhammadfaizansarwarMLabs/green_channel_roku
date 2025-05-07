sub Init()
end sub

function GetUserFilms() as void
    response = ContentService().GetUserFilms()
    m.top.result = response
end function


function GetUserSpecificFilm() as void
    requestParams = m.top.film_id

    response = ContentService().GetUserSpecificFilm(requestParams)

    m.top.result = response
end function

function GetUserSpecificSeries() as void
    requestParams = m.top.series_id

    response = ContentService().GetUserSpecificSeries(requestParams)

    m.top.result = response
end function

' user series session episode api action....

function GetUserSeriesSessionEpisode() as void
    requestParams = m.top.series_id
    requestParams1 = m.top.seasonNo

    response = ContentService().GetUserSeriesSessionEpisode(requestParams, requestParams1)

    m.top.result = response
end function

' player api

function GetUserViewerShipStart() as void
    if m.top.content_type <> invalid then

        if m.top.content_type = "episode"
            ViewStartParams = {
                "sku": m.top.sku,
                "season_number": m.top.seasonNo,
                "episode_number": m.top.episodeNo,
                "position": 0,
                "duration": m.top.duration,
                "content_type": m.top.content_type
            }
        else if m.top.content_type = "film"
            ViewStartParams = {
                "sku": m.top.sku,
                "position": 0,
                "duration": m.top.duration,
                "content_type": m.top.content_type
            }
        end if
    end if

    response = ContentService().GetUserViewerShipStart(ViewStartParams)
    m.top.result = response
end function

function GetUserViewerShipUpdate() as void
    ViewUpdateParams = {
        "session_id": m.top.sessionId,
        "position": m.top.position,
        "watched_seconds": m.top.watchedSecond,
    }

    response = ContentService().GetUserViewerShipUpdate(ViewUpdateParams)
    m.top.result = response
end function


function GetUserViewerShipEnd() as void
    ViewUpdateParams = {
        "session_id": m.top.sessionId,
        "position": m.top.position,
        "watched_seconds": m.top.watchedSecond,
    }

    response = ContentService().GetUserViewerShipEnd(ViewUpdateParams)
    m.top.result = response
end function











function GetUserSeriesSessionSpecificEpisode() as void
    requestParams = m.top.series_id
    requestParams1 = m.top.seasonNo
    requestParams2 = m.top.episodeNo
    response = ContentService().GetUserSeriesSessionSpecificEpisode(requestParams, requestParams1, requestParams2)

    m.top.result = response
end function

function GetUserFilmsGenres() as void
    response = ContentService().GetUserFilmsGenres()
    m.top.result = response
end function

function GetUserSeries() as void
    response = ContentService().GetUserSeries()
    m.top.result = response
end function

function GetUserFilmsStatus() as void
    response = ContentService().GetUserFilmsStatus()
    m.top.result = response
end function

function SetUserFilmsSavePosition() as void
    requestParams = {
        "film_id": m.top.film_id,
        "position_seconds": m.top.position_seconds
    }
    response = ContentService().SetUserFilmsSavePosition(requestParams)
    m.top.result = response
end function


function GetUserFilmsSavePosition() as void
    requestParams = m.top.film_id
    response = ContentService().GetUserFilmsSavePosition(requestParams)
    m.top.result = response
end function

function GetUserTGCSelect() as void
    response = ContentService().GetUserTGCSelect()
    m.top.result = response
end function

function GetUserTemsOfService() as void
    response = ContentService().GetUserTemsOfService()
    m.top.result = response
end function

function GetUserPrivacyPolicy() as void
    response = ContentService().GetUserPrivacyPolicy()
    m.top.result = response
end function
