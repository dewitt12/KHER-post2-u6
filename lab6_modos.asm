; lab6_modos.asm — Demostración de modos de direccionamiento x86
; Unidad 6: Instrucciones y Direccionamiento
; Estudiante: Kher — Arquitectura de Computadores 2026
; Compilar: nasm -f bin lab6_modos.asm -o lab6_modos.com

org 100h

; ── Datos de prueba ──────────────────────────────────────────────────────
jmp inicio

; Array de 5 enteros de 16 bits
array   dw 10, 20, 30, 40, 50

; Registro de estudiante: nota1(16b) + nota2(16b) + promedio(16b)
nota1   dw 85
nota2   dw 73
promedio dw 0

; Variable simple para direccionamiento directo
var_x   dw 0FFFFh

; Tabla de bytes para XLAT (conversion nibble a hex ASCII)
tabla_hex db 30h,31h,32h,33h,34h,35h,36h,37h
          db 38h,39h,41h,42h,43h,44h,45h,46h

inicio:

; ════════════════════════════════════════════════════════════════════════
; MODO 1: INMEDIATO
; El operando es un valor constante dentro de la instruccion
; DEBUG->U revela el valor directamente en el opcode (no accede a RAM)
; Formula: EA = valor_constante (embebido en instruccion)
; ════════════════════════════════════════════════════════════════════════

    mov ax, 100         ; AX = 100 — inmediato decimal (64h en opcode)
    mov bx, 0A5h        ; BX = 0A5h — inmediato hexadecimal
    add cx, 55          ; CX += 55 — inmediato en operacion aritmetica
    and dx, 00FFh       ; DX AND mascara inmediata 00FFh

; ════════════════════════════════════════════════════════════════════════
; MODO 2: DIRECTO
; La direccion absoluta del operando esta fija en la instruccion
; DEBUG->U muestra "MOV AX,[01XXh]" — la direccion en el opcode
; Formula: EA = direccion_fija (calculada en tiempo de compilacion)
; ════════════════════════════════════════════════════════════════════════

    mov ax, [var_x]         ; AX = mem[dir_var_x] = 0FFFFh
    mov bx, [array]         ; BX = mem[dir_array]  = 10 (primer elemento)
    mov cx, [nota1]         ; CX = mem[dir_nota1]  = 85

    ; Modificar variable directamente en memoria
    mov [var_x], word 0     ; mem[dir_var_x] = 0 (escribe en memoria)

; ════════════════════════════════════════════════════════════════════════
; MODO 3: INDIRECTO POR REGISTRO
; El registro SI contiene la direccion del operando (puntero)
; La direccion puede cambiar en runtime — base del concepto de puntero
; Formula: EA = contenido(SI)
; ════════════════════════════════════════════════════════════════════════

    ; Puntero a nota1
    mov si, nota1       ; SI = direccion de nota1 (no su valor)
    mov ax, [si]        ; AX = mem[SI] = 85

    ; Puntero a nota2
    mov si, nota2       ; SI = direccion de nota2
    mov bx, [si]        ; BX = mem[SI] = 73

    ; Calcular promedio usando punteros
    add ax, bx          ; AX = 85 + 73 = 158
    shr ax, 1           ; AX = 158 >> 1 = 79 (division por 2)

    ; Guardar promedio via puntero
    mov si, promedio    ; SI = direccion de promedio
    mov [si], ax        ; mem[SI] = 79

; ════════════════════════════════════════════════════════════════════════
; MODO 4: INDEXADO (BASE + INDICE + DESPLAZAMIENTO)
; Dirección efectiva = Base + Indice + Desplazamiento
; Ideal para acceder a arrays y structs
; Formula: EA = BX + SI  o  EA = BX + desplazamiento
; ════════════════════════════════════════════════════════════════════════

    ; Acceso a elemento especifico del array: array[2] = 30
    mov bx, array       ; BX = direccion base del array
    mov si, 4           ; SI = indice * sizeof(word) = 2 * 2 = 4
    mov ax, [bx + si]   ; AX = mem[BX+SI] = array[2] = 30

    ; Suma acumulada de todos los elementos del array
    xor ax, ax          ; AX = 0 (acumulador)
    mov bx, array       ; BX = direccion base
    mov cx, 5           ; CX = numero de elementos
    xor si, si          ; SI = 0 (indice de bytes)

.bucle_array:
    add ax, [bx + si]   ; AX += array[SI/2]
    add si, 2           ; avanzar indice 2 bytes (word)
    loop .bucle_array
    ; Al terminar: AX = 10+20+30+40+50 = 150 = 0096h

    ; Acceso a campos del struct con desplazamiento fijo
    mov bx, nota1       ; BX = base del struct
    mov ax, [bx]        ; AX = nota1 = 85  (offset 0)
    mov cx, [bx + 2]    ; CX = nota2 = 73  (offset 2)
    mov dx, [bx + 4]    ; DX = promedio = 79 (offset 4)

    int 20h             ; retornar a DOS
