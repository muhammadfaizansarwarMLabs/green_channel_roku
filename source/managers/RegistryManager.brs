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

        SaveUserName: sub(userInfo as string)
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Write("userName",userInfo)
            reg.Flush()
        end sub,
        GetUserName: function() as string
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("userName")
            return readValues
        end function,
        ClearUserName: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("userName")
            reg.Flush()
        end sub,

        SaveUserPassword: sub(userInfo as string)
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Write("userPassword",userInfo)
            reg.Flush()
        end sub,
        GetUserPassword: function() as string
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("userPassword")
            return readValues
        end function,
        ClearUserPassword: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("userPassword")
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

        SaveGuestCookies: sub(cookie as string)
            reg = CreateObject("roRegistrySection","TGCSettings")
            userCookie = cookie
            reg.Write("guestCookie",cookie)
            reg.Flush()
        end sub
        GetGuestCookies: function() as String
            reg = CreateObject("roRegistrySection", "TGCSettings")
            readValues = reg.Read("guestCookie")
            userCookie = readValues
            return userCookie
        end function
        ClearGuestCookies: sub()
            reg = CreateObject("roRegistrySection", "TGCSettings")
            reg.Delete("guestCookie")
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
