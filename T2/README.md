# T2 — Sistemas Operacionais — Processador Mancha

**Autores:** João Guerra (202512648) e Gustavo Ribeiro (202512653)

## Descrição

Núcleo de sistema operacional multitarefa preemptivo para o processador
didático Mancha, escrito em C (compilado pelo `mcc`) com uma pequena ponte em
assembly. O kernel gerencia processos concorrentes, atende chamadas de sistema
via `trap 7`, bloqueia processos em entrada/saída e coleta métricas de
execução. Há dois escalonadores à escolha: **round-robin** e **prioridade
dinâmica**.

O relatório com metodologia, resultados e análise está em
[`Relatório do T2 — Mini sistema operacional para o processador Mancha.md`](./Relat%C3%B3rio%20do%20T2%20%E2%80%94%20Mini%20sistema%20operacional%20para%20o%20processador%20Mancha.md).

## Estrutura esperada

O Mancha do professor (https://gitlab.inf.ufsm.br/jvlima/mancha) já vem
dentro deste repositório:

```
.
├── T2/
│   ├── Makefile
│   ├── ponte.asm
│   ├── so.c
│   ├── so.h
│   ├── ulib.asm
│   └── usuario.c
└── mancha-master-288f6bad.../
    ├── bios_mancha/
    ├── compilador_c/
    └── simulador_completo/
```

O `Makefile` localiza o Mancha sozinho. Ele também funciona se a pasta `T2/`
for copiada para dentro de um clone do Mancha, ao lado de `compilador_c/` e
`simulador_completo/`. Para apontar outro caminho: `make MANCHA=/caminho`.

## Como compilar e rodar

**Pré-requisito:** `sudo apt install build-essential libncurses-dev`, e o
Mancha compilado (`make` dentro da pasta `mancha-master-...`; os binários já
vêm versionados para Linux x86-64).

Dentro da pasta `T2/`:

```sh
make        # compila so.c e usuario.c e monta tudo em so.mob
make run    # abre o simulador com so.mob
```

O sistema inicia automaticamente o processo `proc_init`, que cria os
processos concorrentes de teste (`proc_a`, `proc_b`, `proc_c` e `proc_pai`,
que cria `proc_filho`). O simulador **começa parado**. Dentro dele:

1. digite `D0` e Enter (velocidade máxima);
2. digite `C` e Enter (continua a execução);
3. a saída dos caracteres aparece no painel **"console (saída)"** e, ao final,
   o relatório de métricas, com `CPU parada (halt)`;
4. saia com `F`.

> Para testar outra configuração, saia com `F` antes de rodar de novo. O
> comando `R` reinicia a CPU mas **não** recarrega a memória, e as métricas
> acumulariam.

## Configuração

Em `so.h`. Depois de editar, rode `make clean && make`.

| Macro | Padrão | Significado |
|---|---|---|
| `ESCALONADOR` | `2` | `1` = round-robin, `2` = prioridade dinâmica |
| `QUANTUM` | `4` | quantum, em tiques de relógio |
| `TICKS` | `5000` | instruções entre duas interrupções de relógio (1 tique) |

## Como funciona o Sistema Operacional

* **Processos:** tabela de 8 entradas (`MAX_PROC`), com estados `PRONTO`,
  `EXECUTANDO` e `BLOQUEADO`. O pid é um número de série que não é reaproveitado
  (até 16 processos por execução, `MAX_PID`). Todos rodam em modo usuário:
  qualquer `in`/`out`/`halt` direto causa a interrupção 2.
* **Chamadas de Sistema (`trap 7`):** número em `r0`, argumentos em `r1`...
  Os programas de usuário chamam `SO_LE`, `SO_ESCREVE`, `SO_CRIA_PROC`,
  `SO_MATA_PROC` (pid `0` = o próprio processo) e `SO_ESPERA_PROC` por meio da
  rotina `so_chama`, em `ulib.asm`.
* **Troca de Contexto:** cada processo guarda um quadro de 16 palavras,
  copiado de e para o endereço onde a CPU empilha o contexto a cada
  interrupção. A cópia é feita em `so.c`; o `ponte.asm` instala o tratador do
  relógio e a entrada das chamadas de sistema.
* **Bloqueio de E/S:** `SO_LE` e `SO_ESCREVE` bloqueiam o processo quando o
  dispositivo não está pronto, e `SO_ESPERA_PROC` bloqueia até a morte do
  processo indicado. A função `so_pendencias` roda a cada interrupção de relógio
  e a cada troca: faz a operação pendente e desbloqueia o processo. Se todos
  estiverem bloqueados, roda um **processo ocioso** em modo usuário, com
  interrupções ligadas. O `halt` só ocorre quando o `init` (pid 1) termina.
* **Escalonador round-robin:** quem fica pronto vai para o fim da fila; o
  escalonador escolhe o primeiro. O quantum é medido em tiques.
* **Escalonador com prioridade dinâmica:** mesmo mecanismo de quantum, mas
  escolhe o pronto de **menor** valor de prioridade. Cada processo começa com
  `0.5` e, ao perder a CPU (bloqueio ou fim de quantum), a prioridade é
  atualizada pela fórmula abaixo, em ponto fixo (×1000):

```
prioridade = (prioridade + tempo_usado / QUANTUM) / 2
tempo_usado = QUANTUM - quantum restante
```

* **Métricas:** impressas quando o `init` morre: processos criados, tempo
  total, tempo ocioso, interrupções por tipo, preempções e, por processo, tempo
  de retorno, preempções, entradas e tempo em cada estado e tempo médio de
  resposta.

## Carga de teste

O `proc_init` (pid 1) cria quatro processos e espera cada um terminar:

| pid | Processo | Comportamento |
|---|---|---|
| 2 | `proc_a` | 6 rodadas de cálculo seguidas de `SO_ESCREVE` |
| 3 | `proc_b` | idem, 6 rodadas |
| 4 | `proc_c` | idem, 2 rodadas (processo curto) |
| 5 | `proc_pai` | cria o filho, faz 1 rodada e bloqueia em `SO_ESPERA_PROC` |
| 6 | `proc_filho` | 3 rodadas de cálculo e escrita |

## Arquivos

| Arquivo | Descrição |
|---|---|
| `Makefile` | compila, monta (`so.mob`) e executa; `make clean` apaga os gerados |
| `so.h` | números das chamadas de sistema e configuração (`ESCALONADOR`, `QUANTUM`, `TICKS`) |
| `so.c` | kernel: tabela de processos, escalonadores, chamadas de sistema, métricas e relatório |
| `ponte.asm` | o que C não expressa: portas de E/S, `halt`, instalação das syscalls e do relógio, primeiro `rete` |
| `ulib.asm` | rotina `so_chama`, que executa o `trap 7` |
| `usuario.c` | processos de usuário e biblioteca de chamadas de sistema |
| `so.asm`, `usuario.asm`, `so.mob` | gerados pelo `make` |
