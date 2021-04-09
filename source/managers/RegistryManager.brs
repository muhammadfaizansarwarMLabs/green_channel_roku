function CreateRegistryManager() as object
    instance = {

        SaveUserInfo: sub(userInfo as object)
            reg = CreateObject("roRegistrySection", "TGCSettings")
            userInfoJson = FormatJson(userInfo)
            reg.Write("userInfo",userInfoJson)
            reg.Flush()
        end sub,
        GetUserInfo: function() as object
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("userInfo")
            userInfo = ParseJson(readValues)
            return userInfo
        end function,
        ClearUserInfo: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("userInfo")
            reg.Flush()
        end sub,

        SaveCookies: sub(cookie as string)
            reg = CreateObject("roRegistrySection","TGCSettings")
            userCookie = cookie
            reg.Write("userCookie",cookie)
            reg.Flush()
        end sub
        GetCookies: function() as String
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("userCookie")
            userCookie = readValues
            return userCookie
        end function
        ClearCookies: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("userCookie")
            reg.Flush()
        end sub,

        SaveOpenMode: sub(value as string)
            reg = CreateObject("roRegistrySection","TGCSettings")
            openMode = value
            reg.Write("openMode",value)
            reg.Flush()
        end sub
        GetOpenMode: function() as String
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("openMode")
            openMode = readValues
            return openMode
        end function
        ClearCookies: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("openMode")
            reg.Flush()
        end sub,

        ClearAllSettings: sub()
            print "=====================ClearAllSettings======================="
            Registry = CreateObject("roRegistry")
            RegistrySection = CreateObject("roRegistrySection", "TGCSettings")
            print "reg  " RegistrySection.GetKeyList()
            for each key in RegistrySection.GetKeyList()
                print "Deleting :" key
                RegistrySection.Delete(key)
            end for
            RegistrySection.flush()
        end sub
    }

    return instance
end function
