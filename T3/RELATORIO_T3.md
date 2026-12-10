# Relatório do T3 — Paginação, carga por demanda e substituição de páginas

**Disciplina:** Sistemas Operacionais — UFSM  
**Autores:** João Guerra, Arthur Lorenço e Gustavo Conrad Marinho Ribeiro

---

## 1. Objetivo do trabalho

O T3 implementa paginação para isolar os espaços de memória dos processos de usuário e, em seguida, compara estratégias de carregamento e substituição de páginas.

O trabalho foi desenvolvido em três partes:

| Parte | O que acontece |
|---|---|
| **I — Carga completa** | Todas as páginas de código do programa são carregadas na memória quando o processo é criado. |
| **II — Carga por demanda** | As páginas de código são carregadas somente quando o processo tenta executar uma instrução que está nelas. |
| **III — Substituição** | Quando não há quadro livre, uma página de código pode ser removida da memória. Foram avaliadas FIFO e LRU por envelhecimento. |

**Distinção importante:** carga completa e carga por demanda são dois modos de inicialização da memória. Já FIFO e LRU são políticas usadas para escolher qual página de código retirar quando a memória está cheia. Portanto, são configurações diferentes e complementares.

Neste relatório, a comparação de desempenho da Parte III foi feita com **carga por demanda ativada**. A Parte I aparece como referência de desempenho.

## 2. Como funciona a memória

Cada processo possui seu próprio espaço de endereços virtuais, começando em zero. A tabela de páginas do processo relaciona páginas virtuais a quadros da memória física.

- **Página:** bloco do espaço virtual do processo.
- **Quadro:** bloco correspondente na memória física.
- **Falta de página:** acontece quando o processo tenta acessar uma página que não está mapeada na memória.
- **Substituição:** acontece quando não há quadro livre e o sistema precisa retirar uma página substituível para abrir espaço.

No Mancha, cada página tem **512 bytes**. O sistema usa uma tabela de páginas por processo e mantém o registrador `s4` apontando para essa tabela. A CPU realiza a tradução dos endereços; o sistema operacional prepara e atualiza as tabelas.

### 2.1. O que é carregado na criação do processo?

Independentemente de usar carga completa ou por demanda, a criação do processo precisa preparar sua tabela de páginas, seus dados graváveis e sua pilha.

A diferença entre os dois modos está nas **páginas de código**:

| Configuração | Código | Dados e pilha |
|---|---|---|
| **Carga completa** (`CARGA_DEMANDA = 0`) | Todas as páginas de código são lidas do disco e colocadas na memória durante a criação. | Preparados durante a criação. |
| **Carga por demanda** (`CARGA_DEMANDA = 1`) | As páginas de código começam ausentes. A primeira tentativa de executar uma página provoca uma falta, e o SO carrega essa página. | Preparados durante a criação. |

Assim, **carga por demanda não significa que absolutamente tudo é carregado sob demanda**: neste projeto, somente o código usa esse mecanismo. Dados graváveis e pilha continuam sendo alocados na criação.

### 2.2. Como a falta de código é atendida?

1. O processo tenta buscar uma instrução em uma página de código ausente.
2. A CPU gera a exceção de página não mapeada (exceção 5).
3. O SO identifica a página de código que faltou.
4. O SO aloca um quadro, lê a página correspondente do disco e atualiza a tabela de páginas.
5. A execução é retomada, repetindo a busca da instrução.

Se a falta não corresponder a uma página válida de código, ela é tratada como erro e o processo culpado é encerrado.

### 2.3. Políticas de substituição

Quando o pool não possui quadros livres, o SO escolhe uma página de **código** para retirar:

- **FIFO:** remove a página que está há mais tempo na memória.
- **LRU(1):** usa envelhecimento aproximado a cada tique do relógio.
- **LRU(4):** usa o mesmo mecanismo, mas envelhece os contadores a cada quatro tiques.

No LRU, cada quadro de código possui um contador de 8 bits. A cada envelhecimento, o contador é deslocado para a direita; se a CPU marcou a página como acessada desde o último envelhecimento, o bit mais significativo é ligado. A página com menor contador é considerada a menos recentemente usada. Em caso de empate, vence a mais antiga.

Somente páginas de código são substituíveis. Tabelas de páginas, dados graváveis e pilhas são quadros fixos.

## 3. Implementação no sistema operacional

### Parte I — Processos isolados e carga completa

Cada programa de usuário é montado para começar no endereço virtual zero, sem depender de um endereço físico fixo. O arquivo `mkdisco` monta o disco simulado: o setor 0 contém o diretório dos programas e, depois dele, ficam os programas, com uma página por setor.

Na chamada `SO_CRIA_PROC(programa, argumento)`, o SO prepara o espaço de endereços, carrega as páginas conforme a configuração, monta o contexto inicial e coloca o processo na fila de prontos. O argumento é colocado em `r0`; o `ip` começa em zero; `s4` aponta para a tabela de páginas.

O mesmo binário `worker` é executado em diferentes instâncias (A, B, C e também como filho), cada uma com seu próprio espaço de endereços. Quando um processo termina, `SO_MATA_PROC` devolve os quadros que pertenciam a ele.

As páginas de código são somente leitura. Uma tentativa de escrita nelas gera a exceção 1. O acesso a uma página não mapeada gera a exceção 5. Nos dois casos, somente o processo culpado é encerrado.

### Parte II — Carga por demanda

Com `CARGA_DEMANDA = 1`, as entradas das páginas de código começam ausentes. Quando ocorre uma falta de página, o tratador verifica se ela corresponde a uma busca de instrução válida. Se for, carrega a página do disco e retoma a execução.

O Mancha não guarda o endereço exato de uma falta de dados. Em uma falta durante a busca de instrução, o `ip` salvo aponta para a instrução que faltou; em uma falta de dados, ele já aponta para a instrução seguinte, que foi buscada. O projeto usa essa diferença para reconhecer faltas de código e tratar faltas de dados como erro.

### Parte III — Gerência de quadros e substituição

O SO mantém metadados dos quadros físicos, incluindo estado, processo dono, página virtual, ordem de chegada e contador de envelhecimento. Se não houver quadro livre, escolhe uma vítima entre as páginas de código, conforme FIFO ou LRU. A entrada da página removida na tabela do processo dono volta ao estado ausente.

O relatório de execução contabiliza faltas de página de código atendidas e substituições, tanto no total quanto por processo.

## 4. Detalhes específicos do Mancha

Algumas características da máquina influenciaram diretamente a implementação:

1. **Bit de proteção:** o Mancha não desliga o bit P ao entrar em uma interrupção. Por isso, o kernel usa uma tabela de páginas identidade (`tab_kernel`), apontada pelo campo `cs` dos quadros do vetor de interrupções.
2. **Instrução atravessando a fronteira de página:** uma instrução de duas palavras pode começar em uma página e ter o imediato na seguinte. Se a segunda página estiver ausente, o `ip` salvo aponta para o imediato. Retomar diretamente dali faria a CPU interpretá-lo como instrução. Para resolver isso, o `mkdisco` grava no diretório uma máscara das páginas que começam com o imediato de uma instrução iniciada na página anterior; o tratador volta o `ip` em 2 bytes. Isso ocorreu em 5 dos 6 programas; o `worker` foi a exceção.
3. **Limite físico do DMA:** o DMA do disco usa endereço de 16 bits. Por isso, os quadros dos processos ficam abaixo de `0xD800`, formando um pool máximo de 63 quadros.
4. **Páginas substituíveis:** somente páginas de código podem ser retiradas. O código é somente leitura e continua disponível no disco, então não precisa ser gravado de volta. Dados graváveis e pilhas são fixos; o mecanismo de gravação de páginas modificadas de volta ao disco não foi implementado.
5. **Região de dados que espelha o código:** páginas que apenas espelham a região de código apontam para um quadro compartilhado de zeros, somente leitura. Assim, uma tentativa de escrita continua gerando a exceção de proteção.

## 5. Metodologia dos experimentos

### 5.1. Carga de processos

A carga de teste contém 10 processos:

- `init`;
- três instâncias de `worker` (A, B e C);
- `pai` e seu filho, que também executa `worker`;
- `teste_escrita` e `teste_pagina`, que devem ser encerrados pelas exceções esperadas;
- duas instâncias de `varre`.

O programa `varre` possui 15 páginas de código: uma função frequentemente utilizada em todas as voltas do laço e cinco funções menos frequentes, chamadas em rodízio.

### 5.2. Configurações comparadas

Os experimentos da tabela usam **carga por demanda** (`CARGA_DEMANDA = 1`) e comparam:

| Execução | `POLITICA` | `ENVELHECE_A_CADA` | Comportamento |
|---|---:|---:|---|
| FIFO | 1 | — | Retira a página mais antiga. |
| LRU(1) | 2 | 1 | Envelhece os contadores a cada tique. |
| LRU(4) | 2 | 4 | Envelhece os contadores a cada quatro tiques. |

Foram testados limites de quadros entre 63 (pool sem limite artificial) e 16, conforme os pontos registrados nas tabelas. Cada linha apresenta uma execução registrada. Como foram observadas diferenças entre execuções aparentemente iguais, os valores devem ser interpretados como resultados observados, e não como garantia de repetibilidade. Para uma comparação controlada, é importante manter iguais os arquivos compilados, a configuração, o disco e as condições de execução.

O escalonador utilizado foi o de prioridade, com quantum de 2 tiques. **Um tique corresponde a 10.000 instruções.**

### 5.3. Como interpretar os resultados

- **Faltas:** número de faltas de página de código atendidas.
- **Substituições:** número de quadros ocupados por páginas de código que precisaram ser reutilizados.
- **Instruções:** total de instruções executadas na simulação.
- **Concluiu?:** indica se os 10 processos foram criados, sem falha de criação, se ocorreram somente as duas exceções esperadas e se os processos previstos terminaram. Um retorno negativo no relatório indica que o processo ainda não tinha um instante de término registrado; nesse caso, a execução não deve ser classificada como concluída.
- **✗:** a execução não concluiu a carga de teste.

Cada processo precisa de **pelo menos três quadros fixos**: um para a tabela de páginas e dois para a pilha. Além disso, páginas de dados graváveis também ocupam quadros fixos. Nenhum desses quadros pode ser escolhido para substituição.

## 6. Resultados

### 6.1. Referência: carga completa versus carga por demanda

A Parte I, com **carga completa** (`CARGA_DEMANDA = 0`), executou a carga de referência em **766.234 instruções**.

Na Parte II, com **carga por demanda** (`CARGA_DEMANDA = 1`), usando FIFO e o pool sem limite artificial (63 quadros), foram registradas **44 faltas**, nenhuma substituição e **770.025 instruções**.

Isso representa aproximadamente **0,49% a mais de instruções** na execução por demanda em relação à referência de carga completa.

> A tabela abaixo compara as políticas de substituição na configuração de carga por demanda. O valor da carga completa é uma referência separada, não uma linha de FIFO/LRU.

### 6.2. Resultados — FIFO

| Limite de quadros | Faltas | Substituições | Instruções | Concluiu? |
|---:|---:|---:|---:|:---:|
| 63 (sem limite) | 44 | 0 | 770.025 | Sim |
| 50 | 45 | 1 | 796.023 | Sim |
| 46 | 52 | 8 | 835.816 | Sim |
| 44 | 60 | 16 | 877.175 | Sim |
| 42 | 67 | 23 | 909.741 | Sim |
| 40 | 77 | 34 | 957.073 | Sim |
| 38 | 102 | 59 | 1.070.977 | Sim |
| 36 | 147 | 105 | 1.276.077 | Sim |
| 34 | 147 | 104 | 1.241.989 | Sim |
| 32 | 191 | 151 | 1.416.619 | Sim |
| 30 | 190 | 149 | 1.360.910 | Sim |
| 28 | 216 | 182 | 1.438.680 | Sim |
| 26 | 239 | 201 | 1.456.851 | Sim |
| 24 | 260 | 231 | 1.489.075 | Sim |
| 22 | 284 | 254 | 1.503.988 | Sim |
| 20 | 380 | 350 | 1.701.590 | Sim |
| 18 | 516 | 491 | 1.954.047 | Sim |
| 16 | 547 | 519 | 1.855.927 | Não ✗ |

### 6.3. Resultados — LRU(1)

| Limite de quadros | Faltas | Substituições | Instruções | Concluiu? |
|---:|---:|---:|---:|:---:|
| 63 (sem limite) | 44 | 0 | 1.059.196 | Sim |
| 50 | 44 | 0 | 985.809 | Sim |
| 46 | 44 | 0 | 1.018.339 | Sim |
| 44 | 55 | 11 | 1.157.814 | Sim |
| 42 | 57 | 13 | 1.179.012 | Sim |
| 40 | 72 | 28 | 1.276.484 | Sim |
| 38 | 90 | 46 | 1.416.265 | Sim |
| 36 | 79 | 35 | 1.274.670 | Sim |
| 34 | 95 | 54 | 1.387.582 | Sim |
| 32 | 102 | 62 | 1.378.561 | Sim |
| 30 | 160 | 125 | 1.709.827 | Sim |
| 28 | 187 | 153 | 1.784.555 | Sim |
| 26 | 228 | 190 | 1.847.386 | Sim |
| 24 | 262 | 228 | 1.890.722 | Sim |
| 22 | 336 | 309 | 2.111.125 | Sim |
| 20 | 508 | 483 | 2.551.950 | Não ✗ |
| 18 | 26 | 24 | 529.853 | Não ✗ |
| 16 | 745 | 724 | 2.759.048 | Não ✗ |

### 6.4. Resultados — LRU(4)

| Limite de quadros | Faltas | Substituições | Instruções | Concluiu? |
|---:|---:|---:|---:|:---:|
| 63 (sem limite) | 44 | 0 | 849.528 | Sim |
| 50 | 44 | 0 | 859.663 | Sim |
| 46 | 44 | 0 | 799.751 | Sim |
| 44 | 44 | 0 | 816.640 | Sim |
| 42 | 56 | 13 | 918.512 | Sim |
| 40 | 44 | 0 | 815.187 | Sim |
| 38 | 44 | 0 | 783.100 | Sim |
| 36 | 44 | 0 | 812.488 | Sim |
| 34 | 126 | 83 | 1.292.831 | Sim |
| 32 | 53 | 18 | 906.654 | Sim |
| 30 | 144 | 102 | 1.312.739 | Sim |
| 28 | 146 | 113 | 1.356.870 | Sim |
| 26 | 48 | 4 | 794.243 | Sim |
| 24 | 128 | 98 | 1.150.800 | Sim |
| 22 | 245 | 203 | 1.500.024 | Sim |
| 20 | 261 | 224 | 1.474.576 | Sim |
| 18 | 503 | 480 | 2.128.612 | Sim |
| 16 | 582 | 554 | 2.170.423 | Sim |



### 6.5. Menor limite que concluiu a carga

| Política | Menor limite com conclusão | Resultado logo abaixo |
|---|---:|---|
| FIFO | **17 quadros** | 16 quadros: não concluiu |
| LRU(1) | **21 quadros** | 20 quadros: não concluiu |
| LRU(4) | **16 quadros** | 14 quadros: não concluiu |

## 7. Análise dos resultados

### 7.1. Custo da carga por demanda

Com memória suficiente, a carga por demanda teve custo pequeno em relação à carga completa: 770.025 contra 766.234 instruções, uma diferença de aproximadamente 0,5%. Nesse cenário, as 44 faltas não provocaram substituições.

### 7.2. Efeito da redução de quadros

Em geral, reduzir o número de quadros aumenta as faltas e o trabalho necessário para concluir a carga. No FIFO, por exemplo, as faltas passam de 44 com 63 quadros para 147 com 36 quadros e 380 com 20 quadros. O total de instruções também cresce de 770.025 para 1.701.590 nesse último caso.

### 7.3. Comparação entre FIFO e LRU

O LRU teve menos faltas que FIFO em vários pontos. Com 36 quadros, por exemplo, LRU(1) registrou 79 faltas, contra 147 do FIFO. Com 32 quadros, foram 102 contra 191.

Entretanto, isso não ocorreu em todos os casos: com 24 quadros, LRU(1) teve 262 faltas contra 260 do FIFO; com 22 quadros, teve 336 contra 284. O padrão da carga — que mistura uma função muito frequente com outras chamadas em rodízio — ou a precisão limitada do contador de 8 bits podem influenciar esse resultado. Os experimentos não permitem determinar qual desses fatores explica as diferenças.

### 7.4. Custo do envelhecimento do LRU

O LRU também tem custo de processamento: o SO precisa percorrer as páginas de código e atualizar os contadores durante o envelhecimento.

Mesmo sem substituições, LRU(1) executou 1.059.196 instruções com 63 quadros, contra 770.025 do FIFO — aproximadamente **37,55% a mais**. Isso mostra que reduzir faltas não garante menor tempo total: o próprio mecanismo de envelhecimento consome instruções.

Envelhecer a cada quatro tiques reduz esse custo. Com 63 quadros, LRU(4) executou 849.528 instruções, cerca de **10,32% acima do FIFO**.

### 7.5. Limite mínimo de memória

A carga deixou de concluir quando o pool ficou pequeno demais para acomodar os quadros fixos e as páginas de código necessárias. Isso pode ocorrer porque uma criação de processo falha por falta de memória ou porque uma falta de código não encontra nenhuma página substituível.

O menor limite registrado com conclusão foi 17 quadros para FIFO, 21 para LRU(1) e 16 para LRU(4). O mínimo maior do LRU(1) pode estar relacionado ao maior custo de execução: processos mais lentos podem permanecer vivos simultaneamente por mais tempo, mantendo mais quadros fixos ocupados. Essa é uma hipótese, não uma conclusão comprovada pelos experimentos.

### 7.6. Por que os resultados não são sempre regulares?

Os resultados não crescem de maneira perfeitamente proporcional à redução do limite. Por exemplo, no FIFO, os casos de 36 e 34 quadros registraram ambos 147 faltas, mas tempos diferentes. No LRU(4), 38 e 26 quadros tiveram poucas substituições.

Uma explicação possível é que a quantidade de processos vivos ao mesmo tempo varia com o escalonamento. Isso altera quantos quadros fixos estão ocupados e quantos sobram para páginas de código. Além disso, os resultados apresentados correspondem às execuções registradas. Diferenças pequenas não devem ser tratadas como conclusivas sem novas repetições controladas.

## 8. Limitações conhecidas

- **Ambiguidade em uma falta de dados:** se uma falta de dados ocorrer exatamente quando o `ip` salvo estiver no início de uma página de código ausente, ela pode ser confundida com uma falta de código. Isso decorre da limitação do Mancha de não preservar o endereço virtual exato que causou a falta.
- **Somente código é substituível:** não foi implementada a gravação de páginas de dados modificadas de volta ao disco. As páginas de código são somente leitura e podem ser descartadas porque continuam no disco.
- **Disco síncrono:** a leitura de uma página bloqueia a máquina inteira, conforme o funcionamento do ambiente.
- **Quantidade de experimentos:** foi realizada uma execução por configuração e utilizada uma única carga de teste. Portanto, os resultados descrevem essa carga e não garantem o mesmo comportamento para qualquer programa.

## 9. Como reproduzir

O arquivo `config.h` permite selecionar o modo de carga, a política, o limite de quadros e a frequência do envelhecimento.

Exemplos das configurações utilizadas:

| Experimento | `CARGA_DEMANDA` | `POLITICA` | `LIMITE_QUADROS` | `ENVELHECE_A_CADA` |
|---|---:|---:|---:|---:|
| Parte I — carga completa | 0 | 1 | 0 | 1 |
| Parte II/III — FIFO sem limite | 1 | 1 | 0 | 1 |
| Parte III — LRU(1) sem limite | 1 | 2 | 0 | 1 |
| Parte III — LRU(4) sem limite | 1 | 2 | 0 | 4 |

Para reproduzir outro limite, altere `LIMITE_QUADROS` para o valor desejado. Para cada configuração:

1. Edite os valores em `config.h`.
2. No diretório `t3/`, execute:

   ```bash
   make clean && make run
   ```

3. No simulador, selecione `D0` e depois pressione `C`.
4. Consulte o relatório apresentado ao final da execução.

O `README.md` do projeto também descreve a organização dos arquivos e a forma de iniciar a simulação.