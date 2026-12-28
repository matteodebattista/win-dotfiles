#Requires AutoHotkey v2.0
#SingleInstance Force

; 20/11/2026 Matteo: emulazione mouse da tastiera
;   Ctrl+Alt+frecce -> muove il puntatore (accelera tenendo premuto, diagonali ok)
;   Ctrl+Alt+A      -> click sinistro (tenendo premuto A si trascina)
;   Ctrl+Alt+S      -> click destro

VEL_INIZIALE := 2    ; pixel per passo alla partenza
VEL_MASSIMA  := 30   ; pixel per passo a regime
ACCELERAZIONE := 1   ; incremento per passo
INTERVALLO   := 10   ; ms tra un passo e l'altro

^!Left::
^!Right::
^!Up::
^!Down:: {
    static attivo := false
    if attivo          ; il ciclo è già in corso (es. seconda freccia per la diagonale)
        return
    attivo := true
    vel := VEL_INIZIALE
    while GetKeyState("Ctrl", "P") && GetKeyState("Alt", "P") {
        dx := GetKeyState("Right", "P") - GetKeyState("Left", "P")
        dy := GetKeyState("Down", "P") - GetKeyState("Up", "P")
        if (dx = 0 && dy = 0)
            break
        MouseMove dx * vel, dy * vel, 0, "R"
        vel := Min(vel + ACCELERAZIONE, VEL_MASSIMA)
        Sleep INTERVALLO
    }
    attivo := false
}

^!a:: {
    Click "Down"
    KeyWait "a"
    Click "Up"
}

^!s:: {
    Click "Down Right"
    KeyWait "s"
    Click "Up Right"
}
