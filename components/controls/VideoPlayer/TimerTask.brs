sub Init()
    m.top.functionName = "TimerTask"
end sub

sub TimerTask()
    timer = CreateObject("roTimespan")
    while true
        timer.Mark()
        sleep(1000) ' Sleep for 1 second
        if m.top.timerElapsedTime <> invalid and m.top.timerInterval <> invalid
            m.top.timerElapsedTime += timer.TotalSeconds()
            if m.top.timerElapsedTime >= m.top.timerInterval
                m.top.fire = true ' Notify the main thread that the interval is complete
                m.top.timerElapsedTime = 0 ' Reset elapsed time for the next interval
                while m.top.fire = true
                    sleep(100) ' Wait until the fire field is reset by the main thread
                end while
            end if
        end if
    end while
end sub