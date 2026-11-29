# Procesador monociclo RISC-V RV32I en VHDL

**Universidad Tecnológica de Pereira — Ingeniería de Sistemas**  
Asignatura: Arquitectura de Computadores  
Integrantes: Camila Mora Pineda y Daniel Muñoz Jiménez

## 1. Descripción

Implementación académica de un procesador monociclo de 32 bits para un subconjunto de RV32I. Cada instrucción se procesa en un ciclo de reloj. El diseño integra nueve componentes y permite estudiar las familias R, I, Load, Store, Branch, LUI y JAL. Se emplean VHDL-2008, GHDL, GTKWave y EDA Playground.

## 2. Estructura del código

```text
ProyectoFinal_Mora_Munoz/
├── README.md
└── monociclo_vhdl/
    ├── PC/       # Contador de programa
    ├── MuxPC/    # Selección de siguiente PC
    ├── IM/       # Memoria de instrucciones y archivo de prueba individual
    ├── RU/       # Banco de registros
    ├── IU/       # Generador de inmediatos
    ├── ALU/      # Unidad aritmética y lógica
    ├── BU/       # Unidad de saltos
    ├── DM/       # Memoria de datos
    ├── CU/       # Unidad de control
    ├── monociclo.vhd
    ├── monociclo_tb.vhd
    ├── instructions.txt
    └── monociclo_definitivo.vcd  # VCD definitivo incluido
```

Cada carpeta de componente contiene su fuente VHDL y su banco de pruebas. Los archivos `.cf` son productos de compilación regenerables; los `.vcd` contienen formas de onda.

## 3. Instalación en Ubuntu o Linux Mint

```bash
sudo apt update
sudo apt install ghdl gtkwave
```

Comprobar la instalación con `ghdl --version` y `gtkwave --version`.

## 4. Compilación y simulación integrada

Desde la carpeta raíz del proyecto:

```bash
cd monociclo_vhdl
rm -f work-obj08.cf
ghdl -a --std=08 -frelaxed PC/PC.vhd MuxPC/MuxPC.vhd IM/IM.vhd RU/RU.vhd IU/IU.vhd ALU/ALU.vhd BU/BU.vhd DM/DM.vhd CU/CU.vhd
ghdl -a --std=08 -frelaxed monociclo.vhd monociclo_tb.vhd
ghdl -e --std=08 -frelaxed monociclo_tb
ghdl -r --std=08 -frelaxed monociclo_tb --stop-time=800ns --vcd=monociclo_definitivo.vcd
gtkwave monociclo_definitivo.vcd
```

Ejecutar desde `monociclo_vhdl` es indispensable porque la instancia IM del procesador abre `instructions.txt` mediante una ruta relativa. El banco de pruebas usa un periodo de 50 ns, aplica reset durante un periodo y registra 14 ciclos con PC, instrucción y opcode.

## 5. Simulaciones individuales

Desde `monociclo_vhdl`, ejemplo para ALU:

```bash
ghdl -a --std=08 -frelaxed ALU/ALU.vhd ALU/ALU_tb.vhd
ghdl -e --std=08 -frelaxed ALU_tb
ghdl -r --std=08 -frelaxed ALU_tb --stop-time=1us --vcd=ALU/ALU_tb.vcd
gtkwave ALU/ALU_tb.vcd
```

Repetir sustituyendo `ALU` por `PC`, `MuxPC`, `IM`, `RU`, `IU`, `BU`, `DM` o `CU`. Para IM, mantener el directorio de trabajo en `monociclo_vhdl`, pues su prueba individual utiliza `IM/instructions.txt`. No sustituir ese archivo por el programa integrado.

## 6. Programa propio de validación

El archivo `instructions.txt` integrado debe contener un byte binario de ocho bits por línea, cuatro líneas por instrucción, empezando por el byte más significativo. El programa documentado en el informe definitivo es:

| PC (hex) | Código hex | Instrucción | Resultado esperado |
|---|---|---|---|
| 00 | 00F00093 | ADDI x1,x0,15 | x1=15 |
| 04 | 00500113 | ADDI x2,x0,5 | x2=5 |
| 08 | 002081B3 | ADD x3,x1,x2 | x3=20 |
| 0C | 40208233 | SUB x4,x1,x2 | x4=10 |
| 10 | 0020F2B3 | AND x5,x1,x2 | x5=5 |
| 14 | 0020E333 | OR x6,x1,x2 | x6=15 |
| 18 | 0020C3B3 | XOR x7,x1,x2 | x7=10 |
| 1C | 00302223 | SW x3,4(x0) | Mem[4]=20 |
| 20 | 00402403 | LW x8,4(x0) | x8=20 |
| 24 | 00818463 | BEQ x3,x8,8 | PC siguiente=0x2C |
| 28 | 06300493 | ADDI x9,x0,99 | No ejecutada |
| 2C | 00211513 | SLLI x10,x2,2 | x10=20 |
| 30 | 008005EF | JAL x11,8 | x11=0x34; PC siguiente=0x38 |
| 34 | 06300613 | ADDI x12,x0,99 | No ejecutada |
| 38 | ABCDE6B7 | LUI x13,0xABCDE | x13=0xABCDE000 |
| 3C en adelante | 00000013 | NOP | Sin cambio arquitectónico |

**Importante:** el programa propio ya está instalado. El archivo monociclo_definitivo.vcd está incluido en la carpeta monociclo_vhdl y corresponde a la simulación validada de 800 ns.

## 7. Inspección de resultados

En GTKWave, agregar las señales de reloj, reset, PC, instrucción, operandos y resultado ALU, control de salto, memoria y escritura de registros disponibles en la jerarquía del procesador. Usar hexadecimal para buses de 32 bits y binario para señales de control. Verificar especialmente ADD, SW, LW, BEQ, LUI y JAL. El registro de consola no constituye por sí solo una comprobación exhaustiva del banco de registros.

En EDA Playground, seleccionar VHDL y GHDL, cargar los nueve módulos, el integrador, el testbench y el archivo de instrucciones integrado. Seleccionar `monociclo_tb` como entidad superior y abrir EPWave después de ejecutar.

## 8. Documentación y entrega

El paquete final debe incluir el código fuente, VCD integrado regenerado, capturas anotadas de GTKWave, informe PDF (máximo 15 páginas), este README y el video de sustentación (máximo cinco minutos). El HTML interactivo es material complementario. La distribución real de roles, historial de commits y declaración de uso de IA deben ser confirmados por los integrantes antes de entregar.
