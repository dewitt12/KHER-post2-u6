# Laboratorio Post-Contenido 2 — Unidad 6: Instrucciones y Direccionamiento

**Asignatura:** Arquitectura de Computadores  
**Programa:** Ingeniería de Sistemas  
**Universidad:** Francisco de Paula Santander  
**Estudiante:** Juan David Kher  
**Año:** 2026  

---

## Objetivo

Implementar un programa en NASM x86 que demuestre explícitamente cuatro modos de direccionamiento: inmediato, directo, indirecto por registro e indexado con base, índice y desplazamiento. Cada modo se verifica con DEBUG dentro de DOSBox.

---

## Archivos del repositorio

```
kher-post2-u6/
├── lab6_modos.asm           # Programa principal con los 4 modos
├── lab6_modos.com           # Ejecutable compilado
├── lab6_modos_inverso.asm   # Variante Checkpoint 3: recorrido inverso
├── lab6_modos_inv.com       # Ejecutable compilado de la variante
├── capturas/
│   ├── cp1_dump_array.png   # Checkpoint 1: dump del array en DEBUG
│   ├── cp2_indirecto.png    # Checkpoint 2: trazado modo indirecto
│   └── cp3_indexado.png     # Checkpoint 3: AX=150 en bucle indexado
└── README.md
```

---

## Tabla resumen de los 4 modos de direccionamiento

| Modo | Fórmula Dirección Efectiva | Instrucción NASM | Valor observado en DEBUG |
|---|---|---|---|
| **Inmediato** | EA = valor en opcode | `MOV ax, 100` | AX = 0064h (64h en opcode) |
| **Directo** | EA = dirección_fija | `MOV ax, [var_x]` | AX = FFFFh |
| **Indirecto por registro** | EA = contenido(SI) | `MOV ax, [si]` | AX = 0055h (85) |
| **Indexado** | EA = BX + SI | `ADD ax, [bx+si]` | AX = 0096h (150) |

---

## Descripción de cada modo

### Modo 1 — Inmediato
El operando es una constante embebida directamente en el opcode de la instrucción. No requiere acceso adicional a memoria de datos. Al desensamblar con `U` en DEBUG se ve el valor `0064h` (100) directamente en el opcode.

### Modo 2 — Directo
La dirección absoluta del operando está fija en tiempo de compilación dentro del opcode. DEBUG muestra `MOV AX,[01XXh]` donde `01XXh` es la dirección calculada como `100h + offset_del_símbolo`.

### Modo 3 — Indirecto por Registro
El registro SI actúa como puntero: contiene la dirección del operando, no su valor. La dirección puede cambiar en tiempo de ejecución, lo que permite recorrer estructuras dinámicamente.

### Modo 4 — Indexado (Base + Índice)
Combina un registro base (BX) con un índice (SI) para calcular la dirección efectiva: `EA = BX + SI`. Ideal para acceder a arrays y structs. El desplazamiento fijo `[bx + 2]` permite acceder a campos de una estructura.

---

## Checkpoint 1 — Dump del array en DEBUG

![Dump array](capturas/cp1_dump_array.png)

Valores esperados en little-endian:
- `0A 00` = 10 (array[0])
- `14 00` = 20 (array[1])
- `1E 00` = 30 (array[2])
- `28 00` = 40 (array[3])
- `32 00` = 50 (array[4])
- `55 00` = 85 (nota1)
- `49 00` = 73 (nota2)

---

## Checkpoint 2 — Trazado del modo indirecto

![Modo indirecto](capturas/cp2_indirecto.png)

| Instrucción | Registro modificado | Valor resultante |
|---|---|---|
| `MOV si, nota1` | SI | dirección de nota1 |
| `MOV ax, [si]` | AX | 0055h (85 decimal) |
| `MOV si, nota2` | SI | dirección de nota2 |
| `MOV bx, [si]` | BX | 0049h (73 decimal) |
| `ADD ax, bx` | AX | 009Eh (158 decimal) |
| `SHR ax, 1` | AX | 004Fh (79 decimal) |
| `MOV [si], ax` | mem[SI] | 004Fh escrito en promedio |

---

## Checkpoint 3 — Modo indexado y recorrido inverso

![Indexado AX=150](capturas/cp3_indexado.png)

Bucle directo: `AX = 10+20+30+40+50 = 150 = 0096h` ✅  
Bucle inverso: `AX = 50+40+30+20+10 = 150 = 0096h` ✅

El archivo `lab6_modos_inverso.asm` implementa el recorrido inverso iniciando `SI = 8` (offset del último elemento) y decrementando 2 en cada iteración.

---

## Conclusiones

- El modo **inmediato** es el más rápido porque el dato está en el propio opcode, sin acceso a RAM.
- El modo **directo** es simple pero la dirección es fija en compilación, sin flexibilidad.
- El modo **indirecto por registro** introduce el concepto de puntero, permitiendo acceso dinámico a memoria.
- El modo **indexado** es el más poderoso para estructuras de datos como arrays y structs.

---

## Commits

```
chore: estructura inicial del repositorio lab modos de direccionamiento
feat: modos inmediato y directo
feat: modo indirecto y modo indexado con bucle array
feat: recorrido inverso del array
```
