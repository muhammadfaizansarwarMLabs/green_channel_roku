'strings

function IsNullOrEmpty(s as dynamic) as boolean
  return s = invalid or s = ""
end function

function ok(data as Dynamic, headers = invalid as Dynamic) as Object
    result = {}
    result.ok = true
    result.data = data
    result.headers = headers
    return result
end function

function error(data as String) as Object
    result = {}
    result.ok = false
    result.error = data
    return result
end function

function getErrorReason(response as Dynamic) as String
    unknown = "Unknown error. Please check your input, internet connection and try again"
    print "HelpFunc : getErrorReason " response
    if (response.reason.Len() = 0 )
        return unknown
    else
        if (response.code = 422)
            data = ParseJSON(response.reason)
            return data.message
        else
            return response.reason
        end if
    end if
end function

function FindMatchingItemFromArray(array as object, itemName as string, itemValue as dynamic) as object
    For each item in array
        if item[itemName] <> invalid and item[itemName] = itemValue then
            return item
        end if
    End For
    return invalid
end function

function FindFromArray(array as object, itemName as string) as object
    For each item in array
        if item[itemName] <> invalid then
            return item
        end if
    End For
    return invalid
end function


function CreateButtonData(buttonTitle as string, buttonID as string, focusBlendColor = "" as string) as object
    if focusBlendColor = "" then
        data = {
            id:buttonID,
            title:buttonTitle,
        }
    else
        data = {
            id:buttonID,
            title:buttonTitle,
            focusBlendColor: focusBlendColor,
        }
    end if

    return data
end function
