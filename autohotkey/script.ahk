#SingleInstance Force
#Persistent

~LAlt Up::
~RAlt Up::
    Sleep, 100
    WinGet, active_id, ID, A
    WinGetPos, winX, winY, winWidth, winHeight, ahk_id %active_id%
    centerX := winX + (winWidth / 2)
    centerY := winY + (winHeight / 2)
    DllCall("SetCursorPos", "int", centerX, "int", centerY)
return