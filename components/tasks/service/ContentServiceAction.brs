sub Init()
end sub

function GetUserFilms() as void
    response = ContentService().GetUserFilms()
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
      "position_seconds" : m.top.position_seconds
      }
    response = ContentService().SetUserFilmsSavePosition(requestParams)
    m.top.result = response
end function


function GetUserFilmsSavePosition() as void
    requestParams =  m.top.film_id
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
