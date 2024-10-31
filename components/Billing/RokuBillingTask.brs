' ********** Copyright 2015 Roku Corp.  All Rights Reserved. **********

' Component initialization
sub init()
    ' print "RokuBillingTask"
    m.Scene = m.top.GetScene()
    m.port = CreateObject("roMessagePort")
    m.channelStore = CreateObject("roChannelStore")
    m.channelStore.SetMessagePort(m.port)
    ? m.channelStore
end sub

' onChange handler for "indexPurchase" field. Calls PurchaseProduct function automatically.
sub OnPurchaseIDChanged()
    if m.top.products <> invalid AND checkPurchaseIDAvailableToPurchase() then
        m.top.functionName = "PurchaseProduct"
        m.top.control = "RUN"
    end if
end sub

sub checkPurchaseIDAvailableToPurchase() as boolean
    availForPurchase = false
    if (not IsNullOrEmpty(m.top.purchaseID))
        for each item in m.top.products.availForPurchase.list
            if (m.top.purchaseID = item.code)
                availForPurchase = true
                exit for
            end if
        end for
    end if
    return availForPurchase
end sub

' Task function for getting Roku Billing subscription products. Sets "products" field.
sub GetProducts()
    result = {
        availForPurchase : {
            list : []
            map  : {}
        }
        validPurchased : {
            list : []
            map  : {}
        }
    }
    allProducts = Helper_GetAllProducts()
    for each product in allProducts
        if(product.code = m.Scene.IAPID)
            allProducts=[]
            allProducts.push(product)
            m.Scene.productPrice = product.cost
            m.Scene.productFreeTrialQuantity = product.freeTrialQuantity
            m.Scene.productFreeTrialType = product.freeTrialType
        end if
    end for
    ? "allProducts == "; allProducts
    purchasedProducts = Helper_GetPurchasedProducts()
    ? "purchasedProducts == "; purchasedProducts
    datetime = CreateObject("roDateTime")
    utimeNow = datetime.AsSeconds()

    for each product in allProducts
        bAddToAvail = true
        for each purchase in purchasedProducts
            if purchase.code = product.code then
                bAddToAvail = false
                if purchase.expirationDate <> invalid then
                    datetime.FromISO8601String(purchase.expirationDate)
                    utimeExpire = datetime.AsSeconds()
                    if utimeExpire > utimeNow then
                        result.validPurchased.list.Push(purchase)
                        result.validPurchased.map[purchase.code] = purchase
                    end if
                end if
                exit for
            end if
        end for

        if bAddToAvail then
            result.availForPurchase.list.Push(product)
            result.availForPurchase.map[product.code] = product
        end if
    end for

    m.top.products = result
end sub

' Task function for purchasing Roku Billing product specified by "indexPurchase" field (see On_indexPurchase).
' Sets "purchaseResult" field.
sub PurchaseProduct()
    if m.channelStore = invalid
        m.port = CreateObject("roMessagePort")
        m.channelStore = CreateObject("roChannelStore")
        m.channelStore.SetMessagePort(m.port)
    end if

    m.channelStore.GetCatalog()
    msg = invalid
    while type(msg) <> "roChannelStoreEvent"
        msg = Wait(0, m.port)
    end while

    m.channelStore.ClearOrder()
    m.channelStore.SetOrder([{
        code : m.top.purchaseID
        qty  : 1
    }])
    m.channelStore.DoOrder()
    msg = invalid
    while type(msg) <> "roChannelStoreEvent"
        msg = Wait(0, m.port)
    end while

    result = {
        isSuccess : msg.isRequestSucceeded()
    }
    if msg.isRequestSucceeded() then
        response = msg.GetResponse()
        if response <> invalid AND response[0] <> invalid then
            result.Append(response[0])
        end if
    else if msg.isRequestFailed() then
        result.failureCode = msg.GetStatus()
        result.failureMessage = msg.GetStatusMessage()
    end if

    m.top.purchaseResult = result
end sub


' Helper function to get Roku Billing subscription products.
function Helper_GetAllProducts() as Object
    result = []

    if m.channelStore = Invalid
        m.port = CreateObject("roMessagePort")
        m.channelStore = CreateObject("roChannelStore")
        m.channelStore.SetMessagePort(m.port)
    end if

    m.channelStore.GetCatalog()
    msg = invalid
    while type(msg) <> "roChannelStoreEvent"
        msg = Wait(0, m.port)
    end while

    if msg.isRequestSucceeded() then
        response = msg.GetResponse()
        if response <> invalid then
            result = response
        end if
    end if

    return result
end function


' Helper function to get purchased Roku Billing products.
function Helper_GetPurchasedProducts()
    result = []

    if m.channelStore = Invalid
        m.port = CreateObject("roMessagePort")
        m.channelStore = CreateObject("roChannelStore")
        m.channelStore.SetMessagePort(m.port)
    end if

    m.channelStore.GetPurchases()
    msg = invalid
    while type(msg) <> "roChannelStoreEvent"
        msg = Wait(0, m.port)
    end while

    if msg.isRequestSucceeded() then
        response = msg.GetResponse()
        if response <> invalid then
            result = response
        end if
    end if

    return result
end function
