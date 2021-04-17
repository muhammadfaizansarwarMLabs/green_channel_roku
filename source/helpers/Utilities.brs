function GetInitConfigs() as object
    paramsContent = ReadAsciiFile("pkg:/resources/app_config.json")
    params = ParseJson(paramsContent)
    return params
end function

'
' Globals
'
sub GlobalSet(key as string, entity as dynamic)
    if (type(entity) = invalid) then
        print "*** Utilities ERROR *** GlobalSet"
    else
        if (m.global.hasField(key)) then
            m.global.setField(key, entity)
        else
            obj = {}
            obj[key] = entity
            m.global.addFields(obj)
        end if
    end if
end sub

function GlobalGet(key as string, default=invalid as dynamic) as dynamic
    if (m.global.hasField(key)) then
        return m.global.getField(key)
    else
        return default
    end if
end function

sub InitGlobals(screen as object)
    m.global = screen.getGlobalNode()
    m.global.id = "GlobalNode"

    initConfigs = GetInitConfigs()
    GlobalSet("InitConfigs", initConfigs)

    appTheme = GetAppThemeConfig()
    GlobalSet("Theme", appTheme)

    uriConfig = GetUriConfig()
    GlobalSet("UriConfig", uriConfig)

    osVersion = GetOsVersion()
    GlobalSet("OsVersion", osVersion)

    appVersion = GetAppVersion()
    GlobalSet("AppVersion", appVersion)

    deviceModel = GetDeviceModel()
    GlobalSet("DeviceModel", deviceModel)

    deviceUniqueId = GetUniqueId()
    GlobalSet("DeviceUniqueId", deviceUniqueId)

    userAgent = GetUserAgent()
    GlobalSet("UserAgent", userAgent)

    timeZone = GetDeviceTimeZone()
    GlobalSet("TimeZone", timeZone)
end sub

function GetAppThemeConfig() as object
    appThemeContent = ReadAsciiFile("pkg:/resources/theme_config.json")
    params = ParseJson(appThemeContent)
    print "Utilities : App Theme Config Params : " ' params
    return params
end function

function GetUriConfig() as object
    uriContent = ReadAsciiFile("pkg:/resources/uri_config.json")
    params = ParseJson(uriContent)
    print "Utilities : Uri Config Params : "  params
    return params
end function

Function GetOsVersion() as string
  version = createObject("roDeviceInfo").GetOSVersion()
  print "version :: " version
  return version.major + "." + version.minor + "." + version.revision + "." + version.build
end Function

Function GetAppVersion() as string
  manifest = GetManifestAsAA()

  major = manifest.major_version
  minor = manifest.minor_version
  build = manifest.build_version

  return major + "." + minor + "."+ build
end Function

Function GetDeviceModel() as string
  model = createObject("roDeviceInfo").GetModel()

  return model
end Function

Function GetDeviceTimeZone() as string
  timeZone = createObject("roDeviceInfo").GetTimeZone()
  return timeZone
end Function

Function GetUniqueId() as string
  deviceUniqueId = createObject("roDeviceInfo").GetChannelClientId()
  return deviceUniqueId
end Function

Function GetUserAgent() as string
    osVersion = GetOsVersion()
    appVersion = GetAppVersion()
    deviceModel = GetDeviceModel()

    userAgent = "Roku/"+osVersion+" TGC/"+appVersion+" "+deviceModel

    return userAgent
end Function

' MANIFEST FUNCTIONS
Function GetManifestAsAA() As Object
    manifest = {}

    text = ReadAsciiFile("pkg:/manifest")

    lines = text.Tokenize( Chr( 10 ) )

    for each line in lines
        line = line.Trim()
        if (line.Len() = 0)
            '** empty line
        else if (line.Left( 1 ) = "#")
            '** comment line
        else
            sepPos = line.Instr( "=" )
            if (sepPos <= 0)
                '** invalid
            else
                name = line.Mid( 0, sepPos )
                value = line.Mid( sepPos + 1 )
                manifest.AddReplace( name, value )
            end if
        end if
    end for

    return manifest
End Function

Function GetButtonBorderData(borderWidth as integer, borderHeight as integer, borderSize as integer, borderColor as string)

  borderData = {
      "height" : borderHeight,
      "width" : borderWidth,
      "size" : borderSize,
      "color" : borderColor
  }
  return borderData
end function

Function GetCarouselSize(width as integer, height as integer)

  carouselSize = {
      "height" : height,
      "width" : width
  }
  return carouselSize
end function

Function GetIndicatorPosition(leftPos as integer, topPos as integer, rightPos as integer, bottomPos as integer)

  indicatorPosition = {
      "leftPos"  : leftPos,
      "topPos" : topPos,
      "rightPos"  : rightPos,
      "bottomPos" : bottomPos
  }
  return indicatorPosition
end function

Function GetButtonGroup(buttonType as string, buttonSpacing as integer, borderData as Object, buttons as Object, filled = false as boolean)

    buttonsData = {
        "buttonType": buttonType,
        "buttonSpacing": buttonSpacing,
        "borderData": borderData,
        "buttons": buttons,
        "filled": filled
      }
  return buttonsData
end function

Function FormatTimeStringInMMSS(timeInSecond as integer) as String
    if (timeInSecond <> invalid)
        timeInSecond = timeInSecond MOD (24 * 3600)
        timeInSecond = timeInSecond MOD 3600
        minutes = timeInSecond \ 60
        timeInSecond = timeInSecond MOD 60
        seconds = timeInSecond

        minutesStr = minutes.toStr()
        secondsStr = seconds.toStr()
        if (minutes < 10)
          minutesStr = "0" + minutesStr
        end if
        if (seconds < 10)
          secondsStr = "0" + secondsStr
        end if
        return minutesStr + ":" + secondsStr
    else
        return ""
    end if
End Function

Function FormatTimeStringInHourMinSec(timeInSecond = 0 as Integer) as String
    if (timeInSecond <> invalid)
        timeInSecond = timeInSecond MOD (24 * 3600)
        hours = timeInSecond \ 3600
        timeInSecond = timeInSecond MOD 3600
        minutes = timeInSecond \ 60
        timeInSecond = timeInSecond MOD 60
        seconds = timeInSecond

        hrStr = hours.toStr()
        minutesStr = minutes.toStr()
        secondsStr = seconds.toStr()

        if (hours < 10)
          hrStr = "0" + hrStr
        end if
        if (minutes < 10)
          minutesStr = "0" + minutesStr
        end if
        if (seconds < 10)
          secondsStr = "0" + secondsStr
        end if
        if (hours > 0)
          return hrStr + "hr " + minutesStr + "min"
        else
          return minutesStr + "min " + secondsStr + "sec"
        end if
    else
        return ""
    end if
End Function

Function FormatTimeStringInHHMMSS(timeInSecond as Integer) as String
    if (timeInSecond <> invalid)
        timeInSecond = timeInSecond MOD (24 * 3600)
        hours = timeInSecond \ 3600
        timeInSecond = timeInSecond MOD 3600
        minutes = timeInSecond \ 60
        timeInSecond = timeInSecond MOD 60
        seconds = timeInSecond

        hrStr = hours.toStr()
        minutesStr = minutes.toStr()
        secondsStr = seconds.toStr()

        if (hours < 10)
          hrStr = "0" + hrStr
        end if
        if (minutes < 10)
          minutesStr = "0" + minutesStr
        end if
        if (seconds < 10)
          secondsStr = "0" + secondsStr
        end if
        return hrStr + ":" + minutesStr + ":" + secondsStr
    else
        return ""
    end if
End Function

Function GetSHA256ForString(inputString as String) as String
    ba1 = CreateObject("roByteArray")
    ba1.FromAsciiString(inputString)
    digest = CreateObject("roEVPDigest")
    digest.Setup("sha256")
    digest.Update(ba1)
    hash = digest.Final()
    return hash
End Function

Function GetMD5ForString(inputString as String) as String
    ba1 = CreateObject("roByteArray")
    ba1.FromAsciiString(inputString)
    digest = CreateObject("roEVPDigest")
    digest.Setup("md5")
    digest.Update(ba1)
    hash = digest.Final()
    return hash
End Function

Function IsUserLoggedIn() as boolean
    authToken = GlobalGet("AuthToken")
    if authToken <> invalid and authToken <> "" then return true
    return false
end function

Function ConvertOldTokenToNewToken()
  authToken = m.RegistryManager.GetToken()
  if authToken = invalid or authToken = "" then
      jwtToken = m.RegistryManager.GetUserToken()
      userEmail = m.RegistryManager.GetEmail()
      if jwtToken <> invalid and jwtToken <> "" and userEmail <> invalid and userEmail <> "" then
          UserId = GetUserIdFromToken(jwtToken)
          userInfoData = {}
          userInfoData["id"] = userId
          userInfoData["email"] = userEmail
          userInfoData["name"] = userEmail
          userInfoData["avatarUrl"] = ""
          m.RegistryManager.SaveToken(jwttoken)
          m.RegistryManager.SaveUserInfo(userInfoData)
          m.RegistryManager.ClearUserToken()
          m.RegistryManager.ClearEmail()
      end if
  end if
end function

Function GetUserIdFromToken(jwtToken as string)

  tokenArray = jwtToken.split(".")
  userId = 0
  if tokenArray.count() = 3 then
      tokenDataEncoded = tokenArray[1]
      ba=CreateObject("roByteArray")
      ba.FromBase64String(tokenDataEncoded)
      decodedData = ba.ToAsciiString()
      jsonData = ParseJson(decodedData)

      if jsonData = invalid  then
          tokenDataEncoded = tokenDataEncoded + "="
          ba.FromBase64String(tokenDataEncoded)
          decodedData = ba.ToAsciiString()
          jsonData = ParseJson(decodedData)
      end if

      if jsonData = invalid  then
          tokenDataArray =  decodedData.split(":")
          if tokenDataArray.count() = 3 then
              userId = tokenDataArray[2].ToInt()
          end if
      else
          userId = jsonData.sub
      end if
  end if
  return userId
end Function


Function GetVideoUrl(versions as object) as string
    videoUrl = invalid
    if versions <> invalid then
        if versions.hls <> invalid and versions.hls <> ""
          videoUrl = versions.hls
        else if versions.hd <> invalid and versions.hd <> ""
          videoUrl = versions.hd
        else if versions.md <> invalid and versions.md <> ""
          videoUrl = versions.md
        else if versions.sd <> invalid and versions.sd <> ""
          videoUrl = versions.sd
        end if
    end if
    return videoUrl
End function

sub ParseHTML(descriptionHTML as string) as string
  descriptionHTML = descriptionHTML.replace("<i>", "").replace("</i>", "").replace("<em>", "").replace("</em>", "").replace("<li>", "").replace("</li>", chr(10)).replace("<br/>", chr(10)).replace("<br>", chr(10)).replace("</br>", "").replace("<strong>", "").replace("</strong>", "").replace("<span>", "").replace("</span>", "").replace("&nbsp;", " ").replace("&hellip;", "…").replace("&mdash;", "—").replace("&ndash;", "–")
  descriptionHTML = descriptionHTML.replace("&quot;", """").replace("&apos;", "'").replace("&lt;", "<").replace("&gt;", ">")
  xmlstring = "<XMLDetails>" + descriptionHTML + "</XMLDetails>"
  metadataxml = createObject("roXMLElement")
  metadataxml.parse(xmlstring)

  finalText = ""
  for each para in metadataxml.GetChildElements()
    if (para.getName() = "p")
        partText =  para.GetText()
        if (partText <> "") then
            finalText = finalText + partText + chr(10)
        end if
    end if
  end for

  if (finalText <> "" AND finalText <> " " AND finalText <> invalid) then
      descriptionHTML = finalText
  else
      descriptionHTML = descriptionHTML.replace("<p>", "").replace("</p>", chr(10))
  end if

  descriptionHTML = StringRemoveHTMLTags(descriptionHTML)

  return descriptionHTML
end sub

function StringRemoveHTMLTags(baseStr as String) as String
    r = createObject("roRegex", "<[^<]+?>", "i")
    return r.replaceAll(baseStr, "")
end function
