; lab6_modos_inverso.asm — Variante Checkpoint 3: recorrido inverso del array
; Unidad 6: Instrucciones y Direccionamiento
; Estudiante: Kher — Arquitectura de Computadores 2026
; Compilar: nasm -f bin lab6_modos_inverso.asm -o lab6_modos_inv.com
;
; Recorre el array desde array[4] hacia array[0] con SI decrementando
; Resultado esperado: AX = 50+40+30+20+10 = 150 (mismo resultado)

org 100h

jmp inicio

array   dw 10, 20, 30, 40, 50

inicio:

; ════════════════════════════════════════════════════════════════════════
; Recorrido DIRECTO (original): array[0] → array[4]
; SI empieza en 0 y suma 2 en cada iteracion
; ════════════════════════════════════════════════════════════════════════

    xor ax, ax          ; AX = 0 (acumulador)
    mov bx, array       ; BX = direccion base del array
    mov cx, 5           ; CX = 5 iteraciones
    xor si, si          ; SI = 0 (empieza desde array[0])

.bucle_directo:
    add ax, [bx + si]   ; AX += array[SI/2]
    add si, 2           ; SI++ (avanza hacia adelante)
    loop .bucle_directo
    ; AX = 10+20+30+40+50 = 150 = 0096h

; ════════════════════════════════════════════════════════════════════════
; Recorrido INVERSO: array[4] → array[0]
; SI empieza en 8 (offset del ultimo elemento) y resta 2
; ════════════════════════════════════════════════════════════════════════

    xor ax, ax          ; AX = 0 (reiniciar acumulador)
    mov bx, array       ; BX = direccion base del array
    mov cx, 5           ; CX = 5 iteraciones
    mov si, 8           ; SI = 8 (offset de array[4] = 4*2 = 8)

.bucle_inverso:
    add ax, [bx + si]   ; AX += array[SI/2]
    sub si, 2           ; SI-- (retrocede hacia array[0])
    loop .bucle_inverso
    ; AX = 50+40+30+20+10 = 150 = 0096h (mismo resultado)

    int 20h             ; retornar a DOS
