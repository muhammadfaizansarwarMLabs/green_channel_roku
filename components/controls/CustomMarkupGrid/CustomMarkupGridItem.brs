sub init()
    m.theme = GlobalGet("theme")
    m.fonts = GlobalGet("Fonts")
    'm.backgroundImage = m.top.findNode("backgroundImage")
    m.backgroundRect = m.top.findNode("backgroundRect")
    m.pMovieImage = m.top.findNode("pMovieImage")
    m.pMovieImage.observeField("loadStatus", "OnImageLoad")
    m.slPostertitle = m.top.findNode("slPosterTitle")


    m.slPostertitle.color = m.theme.white
    m.slPostertitle.font = m.fonts.Nunitobold24

end sub

sub OnImageLoad(event as object)
    status = event.GetData()
    if event.GetData() = "ready" then
        m.pMovieImage.visible = true
        m.slPosterTitle.visible = false

    else
        m.pMovieImage.visible = false
        m.slPosterTitle.visible = true

    end if
end sub

sub ItemContent_Changed()
    itemcontent = m.top.itemContent
    '  m.slPosterTitle.text = itemContent.title
    m.pMovieImage.uri = itemContent.poster_url
end sub
