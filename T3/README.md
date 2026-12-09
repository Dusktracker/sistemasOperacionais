# T3 — Paginação e processos de usuário (Partes I, II e III)

Autores: João Guerra, Gustavo Ribeiro e Arthur Lorenço

## Como rodar
Coloque `t3/` ao lado de `compilador_c/`, `simulador_completo/` e `bios_mancha/`:

    cd t3 && make run        # no simulador: D0, depois C

Para mudar a configuração (política FIFO/LRU, limite de quadros, carga por demanda ou completa),
edite `config.h` e rode `make clean && make run`.

## Arquivos
| Arquivo | O que é |
|---|---|
| `so.c`, `so.h`, `config.h` | kernel (processos, paginação, faltas, FIFO/LRU, métricas) |
| `ponte.asm`, `fim.asm` | o que C não faz: portas, disco, tratadores de exceção, primeiro `rete` |
| `crt0.asm`, `ulib.asm`, `libso.c/.h` | início e biblioteca dos programas de usuário |
| `init.c`, `worker.c`, `pai.c`, `varre.c`, `teste_escrita.c`, `teste_pagina.c` | programas de usuário |
| `mkdisco.c` | monta `disco.img` (diretório + programas) |
| `RELATORIO_T3.md` | relatório com as métricas e a análise |

## Saída esperada
Letras dos processos misturadas, `[SO] excecao 1 ...` e `[SO] excecao 5 ...` (testes de proteção),
um `V` por processo `varre` e o relatório com faltas de página e substituições.
