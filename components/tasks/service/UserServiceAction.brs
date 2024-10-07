sub Init()
end sub


function LoginUser() as void

    loginParams = {
      ' email added temp ye email m.top sy set krni he
      "email":     m.top.username,    
      "username" : m.top.username,
      "password" : m.top.password
    }
    
    response = UserService().LoginUser(loginParams)
    m.top.result = response
end function

function LogoutUser() as void
    response = UserService().LogoutUser()
    m.top.result = response
end function

function RegisterUser() as void
    registerParams = {
      "username": m.top.username
      "email" : m.top.email,
      "password" : m.top.password,
      ' "psk":m.InitConfigs.apiKeyDev
      "psk":"49fea825d63188d87b8f3ee0d961482a"

    }
    response = UserService().RegisterUser(registerParams)
    m.top.result = response
end function

function ValidateTransaction() as void
    registerParams = {
      "username": m.top.username
      "transaction_id" : m.top.applicationTransactionId,
      "password" : m.top.password
    }
    response = UserService().ValidateTransaction(registerParams)
    m.top.result = response
end function


function ValidateUser() as void
    response = UserService().ValidateUserService()
    m.top.result = response
end function


function GuestUser() as void

    response = UserService().GuestUser()
    m.top.result = response

end function
