sub init()
    m.theme = Globalget("Theme")
    m.pVideoImage = m.top.findNode("pVideoImage")
    m.posterAltLabel = m.top.findNode("posterAltLabel")


end sub

sub ItemContent_Changed()
    itemcontent = m.top.itemContent
    'print "ItemContet changed : " m.top.itemContent
    if(itemcontent.isCarousel = true)
        m.pVideoImage.width = 981
        m.pVideoImage.height = 551
        m.pVideoImage.loadDisplayMode = "scaleToZoom"
        m.pVideoImage.uri = itemcontent.poster_url
        m.posterAltLabel.text = itemcontent.title
    else
        m.pVideoImage.width = 220
        m.pVideoImage.height = 318
        m.pVideoImage.loadDisplayMode = "scaleToZoom"
        m.pVideoImage.uri = itemcontent.poster_url
        m.posterAltLabel.text = itemcontent.title

    end if
    InitializeControlTexts()
end sub

sub InitializeControlTexts()
    SetupFonts()
    SetupColor()
end sub

sub SetupFonts()

end sub

sub SetupColor()
    m.posterAltLabel.color = m.theme.White
end sub

sub setSize(percent as float)
    if (m.slVideoTitle <> invalid)
        if (percent = 0)
            m.slVideoTitle.repeatCount = 0
        else if  (percent = 1)
            m.slVideoTitle.repeatCount = -1
        end if
    end if

end sub

sub FocusPercent_Changed(event as dynamic)
  value = event.GetData()
    if ((m.top.rowListHasFocus and m.top.RowHasFocus) or m.top.gridHasFocus) then
        setSize(value)
    else
        setSize(0)
    end if
end sub

sub ItemHasFocus_Changed(event as dynamic)
  value = event.GetData()
  if (value) then

      SetSize(1)
  end if
end sub

sub RowHasFocus_Changed(event as dynamic)
  if (m.top.RowHasFocus and m.top.ItemHasFocus) then
      SetSize(1)
  else
      SetSize(0)
  end if
end sub

sub ParentHasFocus_Changed(event as dynamic)
  if (((m.top.RowListHasFocus and m.top.RowHasFocus) or m.top.GridHasFocus) and (m.top.ItemHasFocus or m.top.FocusPercent = 1)) then
        SetSize(1)
    else
        SetSize(0)
    end if
end sub
