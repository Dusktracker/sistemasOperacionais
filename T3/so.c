/*
so.c: processos de usuario isolados por paginacao (carga completa)
base: o so.c do T2 (escalonadores, bloqueio, métricas)
o que foi acrescentado por causa do t3 foi:
- gerenciador de quadros fisicos livres
- cada processo tem tabela de paginas propria (1 quadro de 512 bytes)
- programas ficam no disco(diretorio no setor 0) e sao carregados em SO_CRIA_PROC
- tratador das excecoes 1..5 mata so o processo culpado.

o proprio kernel roda com P=1 usando uma tabela "identidade" (tab_kernel)
o Mancha nao desliga o bit P ao entrar numa interrupcao, entao o campo cs do
vetor de cada interrupcao aponta para essa tabela.
*/

#include "so.h"

//limites e estados dos processos

#define MAX_PROC 12 //MÁXIMO de processos simultaneamente na tabela
#define MAX_PID  24 //maximo de identificadores de processos criados

#define LIVRE  0 //posicao disponivel para criar um processo
#define PRONTO 1 //Processo aguardando sua vez de executar
#define EXECUTANDO 2 //Processi atualmente utilizando a CPU
#define BLOQUEADO 3 // Processo aguardando algum evento

//motivos pelos quais um processo pode ficar bloqueado

#define ESPERA_LE      1 //Aguardadndo receber um caractere
#define ESPERA_ESCREVE 2 //Aguardando a saida ficar disponivel
#define ESPERA_PROC    3 //Aguardando outro processo terminar

#define MAX_PROGS 16 //quantidade maxima de programas cadastrados no disco.
#define QUADRO_FIM 108 //Limite de quadros físicos reservados para o sistema

//Struct que armazena as inf de cada processo
struct Processo {
    int estado; //Estado atual do processo(livre, pronto, executando ou bloqueado)
    int pid; // Identificador unico do processo.
    int motivo; //motivo pelo qual o processo está bloqueado
    int arg; //argumento associado ao processo ou a uma operação pendente
    int pt; //Endereço fisico da tabela de páginas do processo.
    int prog; //Numero do programa executado pelo processo
};

//Estrutura que armazena as estatísticas de cada processo
struct Estat {
    int criacao;            //Tique em que o processo foic riado
    int fim;                //Tique em que o processo terminou
    int preempcoes;         //Quantidade de vezes que o processo perdeu a CPU
    int n_pronto;           //Quantidade de vezes que entrou no estado pronto
    int n_bloq;             //Quantidade de vezes que entrou no estado bloqueado
    int n_exec;             //Quantidade de vezes que entrou no estado executando
    int t_pronto;           //Tempo total que permaneceu aguardando na fila
    int t_bloq;             //tempo total que permanceceu bloqueado
    int t_exec;             //tempo total que utilizou a cpu
    int desde;              //Tique da ultima mudanca de estado
    int resp_soma;          //soma dos tempos de resposta registrados
    int resp_n;             //quantidade de tempos de resposta registrados
    int resp_pend;          //indica se existe um tempo de resposta aguardando  registro.
    int prio;               //prioridade atual utilizada pelo escalonador
    int faltas;             //quantidade de faltas de pagina de codigo atendidas
};

//tabelas e variaveis utilizadas pelo gerenciamento de processos
struct Processo tabela[MAX_PROC]; //Armazena os dados dos processos
struct Estat est[MAX_PID]; // armazena as estatisticas de cada PID

int quadros[192];       //armazena o cotnexto dos processos(16 palavras por processo).
int pilha_ocioso[32];   //Memoria utilizada como pilha pelo processo ocioso

int atual;              //indice do processo que esta sendo executado atualmente
int proximo_pid;        //identificador que sera atribuido ao proximo processo criado

int fila[MAX_PROC];             //Fila contendo os indices dos processos prontos.
int nf;                         //quantidade de processos atualmente na fila
int quantum_restante;           //Quantidade de tiques restantes para o processo atual
int ticks_por_fatia = TICKS;    //quantidade de instrucoes executadas em cada tique.

//variaveis utilizadas para contabilizar eventos do sistema

int inits[16];          //contadores de ocorrencias de cada interrupcao
int n_preempcoes;       //quantidade total de preempcoes realizadas
int n_mortos_excecao;   //quantidade de processos encerrados por excecoes.
int ocioso_total;       //tempo total em que a CPU ficou sem processos para executar
int ocioso_ativo;       //indica se o processo ocioso esta em execução
int ocioso_desde;       //tique em que o periodo atual de ociosidade começou.

//memoria fisica: metadados de cada quadro (indice = n do quadro)

int qf_estado[128];         //0 fora do pool, 1 livre, 2 em uso fixo(tabela/dados/pilha), 3 codigo(substituivel)
int qf_dono[128];           //indice do processo dono do quadro
int qf_pag[128];            //guarda o numero da pagina virtual de codigo(estado = 3) armazenada no quadro
int qf_cont[128];           //contador de envelhecimento (LRU), 8 bits
int qf_cheg[128];           //ordem de chegada (FIFO)

int seq_cheg;               //guarda o proximo numero que sera atribuido como ordem de chegada
int cont_env;               //tiques desde o ultimo envelhecimento
int pool_ini;               //guarda o numero do primeiro quadro pertecente ao pool de quadros do processo
int pool_fim;               //guarda o limite final do pool.Ex: pool_ini = 10, pool_fim = 15 -> o pool contem os quadros 10, 11, 12, 13, 14
int quadro_ini;             //primeiro quadro depois do kernel
int tab_kernel;             //endereco fisico da tabela identidade do kernel
int quadro_zero;            //quadro compartilhado so de leitura(zeros)
int n_faltas;               //faltas de pagina de codigo atendidas
int n_subst;                //substituição de quadro
int n_falha_cria;           //criacoes de processo que falharam por falta de memoria

//diretorio de programas(lido do disco)
int n_progs;                //quantidade de programas existentes no diretorio
int prog_ini[MAX_PROGS];    //setor inicial do programa no disco
int prog_np[MAX_PROGS];     //qantidade de paginas do programa
int prog_pd[MAX_PROGS];     //primeira pagina que contem dados graváveis
int prog_sd[MAX_PROGS];     //informação sobre instruções que começam em uma página e continuam na seguinte

//implementadas em ponte.asm / fim.asm

void escreve_caractere(int c);
int saida_pronta(void);
int le_console(void);
int le_tiques(void);
int le_cnt_console(void);
void so_halt(void);
void le_setor(int face, int trila, int setor, int destino);
int fim_kernel(void);

/*
imprime uma string no console, caractere por caractere
função auxiliar usada pelo proprio so para montar mensagens de
relatorios no console
*/
void so_imprime(char *s)
{
    while (*s != 0) {
        escreve_caractere(*s);
        s = s + 1;
    }
}

/*
imprime um inteiro no console
usa recursão
*/
void so_imprime_int(int v)
{
    if (v < 0) {
        escreve_caractere('-');
        v = 0 - v;
    }
    if (v >= 10) {
        so_imprime_int(v / 10);
    }
    escreve_caractere('0' + v % 10);
}

/*
imprime hexa no console
*/
void so_imprime_hex(int v)
{
    char *d;
    int i;
    d = "0123456789ABCDEF";
    for (i = 12; i >= 0; i = i - 4) {
        escreve_caractere(d[(v >> i) & 15]);
    }
}

/*
imprime um rótulo, um número e depois quebra uma linha
ex: linha("PID: ", 3)
*/
void linha(char *rotulo, int v)
{
    so_imprime(rotulo);
    so_imprime_int(v);
    escreve_caractere('\n');
}

// memoria fisica(quadros)

/*
essa funcao procura um quadro de memoria fisica que esteja livre para ser utilizado
por algum processo

o pool_ini e pool_fim delimitam a regiao de memoria que o SO reservou para os processos
o valor 1 significa que o quadro está livre, ai retorna o numero do quadro
*/
int aloca_livre(void){
    for(int q = pool_ini; q < pool_fim; q++){
        if(qf_estado[q] == 1){
            return q;
        }
    }
    return -1;
}
/*
Essa função procura uma pagina de codigo qf_estado[q] == 3 que possa ser retirada da memoria
obs: essa funcao apenas escolhe qual quadro vai ser substituido. Ela ainda nao retira a pagina da 
memória. A funcao que faz isso eh a aloca_quadro()

Para realizar a substituicao tem 2 possibilidades: FIFO e LRU

Se a politica = 1 -> FIFO, onde a ideia é retirar a página que chegou primeiro à memória com
qf_cheg que guarda a ordem de chegada de cada pagina

Se a politica nao for = 1 cai no caso de LRU. o LRU remove o item que ficou mais tempo sem ser acessado
e pra isso a gente usou um contador que é qf_cont
qf_cont guarda um contador que representa o histórico reecnte de acessos à pagina.
- contador menor: indica que a pagina teve menos acessos recentes
- contador maior: indica que a pagina teve mais acessos recentes

portanto, o que iremos retirar é o de menor contador, 
*/
int escolhe_vitima(void){
    int q;    // quadro
    int v;    // vitima
    v = -1;         // -1 significa que nenhum quadro foi selecionado
    for (q = pool_ini; q < pool_fim; q++) {   // percorre os quadros da memória que podem ser substituidos
        if (qf_estado[q] == 3) {             // estado que permite a substituicao
            if (v<0) { 
                v = q;                        // efetua a substituicao
            } else if (POLITICA == 1) {       // FIFO
                if (qf_cheg[q] < qf_cheg[v]) {    // se o quadro atual chegou antes da vitima...
                    v = q;                        // ...ele passa a ser a nova vitima
                }
            } else {                          // LRU 
                if (qf_cont[q] < qf_cont[v] || (qf_cont[q] == qf_cont[v] && qf_cheg[q] < qf_cheg[v])) {
                    v = q;
                }  // contador do quadro atual < vitima candidata || (se forem iguais), escolhe o que chegou primeiro 
            }
        }
    }
    return v;
}

/*
o intuito da funcao é conseguir um quadro fisico para determinado processo. Primeiro
tenta usar um quadro livre. Se não existir escolhe uma vitima e reaproveita o quadro
dela

os param sao:
-dono: indice do processo que receberá o quadro
-estado: tipo de operação: 2 para fxo, 3 para codigo substituivel
-pag: numero da pagina virtual de codigo que ocupara o quadro
*/
int aloca_quadro(int dono, int estado, int pag){
    int q; 
    int *t;          //ponteiro que sera utilizado para acessar a tabela de paginas
                     //do processo que atualmente ocupa o quadro escolhido como vitima

    q = aloca_livre();    // procura um quadro disponivel

    if (q<0){            // se o valor do quadro for -1
        q = escolhe_vitima();  // cai no escolhe_vitima (fifo/lru)
        if (q < 0) {       // nao foi encontrada vitima
            return -1;
        }

        /*antes de reutilizar o quadro tem que avisar o processo antigo que a pagina que estava nele
        nao esta mais presente na memoria
        
        qf_dono[q] informa o indice do processo que era dono do quadro
        tabela[...].pt fornece o endereço fisico da tabela de paginas desse processo
        o cast transforma esse endereco num pointer pra acessar a tabela
        */
        t = (int*) tabela[qf_dono[q]].pt;  // .pt indica o endereço da tabela de paginas do processo. q e a vitima, tabela e a estrutura

        /*
        qf_pag[q] informa qual página virtual estava armazenada nesse quadro.
        Coloca 0 nessa entrada da tabela antiga para indicar que a página nao esta mais mapeada 
        na memoria fisica

        obs: isso nao apag o conteudo do quadro, apenas invalida o mapeamento da pagina antiga
        */
        t[qf_pag[q]] = 0;             // coloca zero na entrada da pag antiga - torna-se inacessivel

        n_subst++;                    // incrementa o contador de substituicoes
    }
    qf_estado[q]=estado;   // registra estado do quadro
    qf_dono[q] = dono;     // registra qual proc é proprietario do quadro
    qf_pag[q] = pag;       // registra qual pag esta sendo armazenada
    qf_cheg[q] = seq_cheg;   // registra ordem de chegada do quadro (usado pela politica FIFO e como criterio de desempate do LRU)
    seq_cheg = seq_cheg + 1;  // incrementa 
    qf_cont[q] = 128;  // inicializa contador de envelhecimento (binario)
    return q; //retorna o quadro que foi reservado.
}

//zera todo o conteudo de um quadro fisico (escreve zero em todas as posicoes)
void zera_quadro(int q){
    int *f;
    int k;
    
    f = (int*) (q * 512); // calcula o endenreço inicial do quadro e converte para ponteiro
    for (k = 0; k < 256; k++){ // percorre todas as posicoes
        f[k] = 0;  // e zera todos os bytes
    }
}

/* libera quadros fisicos de um processo para reutilizacao por outros processos

*/
void libera_espaco(int i){ // int i e posicao dentro do vetor tabela
    int q;
    for (q = pool_ini; q < pool_fim; q++){ // percorre todos os quadros do pool
        if (qf_estado[q] >=2 && qf_dono[q] == i){  // estado 2 ou 3: ocupado && verifica se o quadro pertence ao processo que queremos liberar
            qf_estado[q] = 1;  // marca o quadro como livre
            qf_dono[q] = -1;   // remove a associacao do antigo dono
        }
    }
    tabela[i].pt = 0;  // zera o endereco da tabela de paginas
}

// carrega uma pagina p do programa prog (1 pagina = 1 setor) para o quadro q
void le_pagina(int prog, int p, int q){
    int l;
    l = prog_ini[prog] + p; // setor inicial do programa + nr da pagina que queremos carregar 
    le_setor(l/720, (l/18)%40, l%18, q*512); // numero de stor -> coordenadas fisicas do disco
    // 720 setores por face
    // 40 trilhas por face
    // 18 setores por trilha
    // no final, endereco fisico de destino
}

/*
Faz cada com que cada pagina do pool de quadros envelheça, ou seja, diminui o valor do contador de cada quadro que pode ser substituido.
faz isso pra que o algoritmo LRU funcione, pois ele escolhe a vitima com o menor contador.
*/
void envelhece(void){
    int q; //numero do quadro fisico que esta sendo analisado
    int dono; 
    int pag;
    int entrada;
    int acessada;
    int *pt;

    /*
    Atualiza apenas paginas de codigo que podem ser substituidas.
    O bit 0x2000 da entrada indica que a CPU acessou a pagina desde
    a ultima amostragem.
    */
    for (q = pool_ini; q < pool_fim; q++) {
        if (qf_estado[q] == 3) {
            dono = qf_dono[q];
            pag = qf_pag[q];

            //verifica se os dados registrados sobre o quadro saovalidos
            if (dono >= 0 && dono < MAX_PROC &&
                pag >= 0 && pag < 128 &&
                tabela[dono].estado != LIVRE &&
                tabela[dono].pt != 0)
                {
                pt = (int *) tabela[dono].pt; //obtem o endereço da tabela de paginas do processo
                entrada = pt[pag]; //consulta a entrada referente a pagina analisada
                acessada = entrada & 0x2000; //verifica se o bit e acesso(0x2000) está ligado
                                             //se estiver, acessada sera diferente de 0

                qf_cont[q] = qf_cont[q] >> 1; //DIVIDE O CONTADOR POR 2 fazendo referencias antigas perderem a importancia
                if (acessada != 0) { //se a pagina foi acessada desde a ultima amostragem
                    qf_cont[q] = qf_cont[q] | 128; //marca o bit mais significativo do contador
                    pt[pag] = entrada - 0x2000; //limpa o bit de acesso na entrada da tabela, assim da rpa verificar novos acessos 
                                                //no proximo intervalo
                }
            }
        }
    }
}

/*
prepara a memoria virtual de um processo, reserva espaço pra:
- tabela de paginas (1 quadro)
- os dados do programa
- a pilha do processo (NPILHA quadros)
validando se tudo é possivel.
recebe a posicao do processo na tabela e o numero da pagina virtual de codigo que esta faltando
*/
int cria_espaco(int i, int prog){
    int q;
    int p;
    int *pt;

    /*
    Cada programa usa no maximo 128 paginas virtuais de codigo/dados.
    As paginas da pilha ficam logo depois das paginas ocupadas pelo
    programa, conforme o SP montado em monta_processo().
    */
    if (i < 0 || i >= MAX_PROC || prog < 0 || prog >= n_progs) { //Valida se os indices do processo e do programa sao validos
        return -1;
    }
    // valida se o programa tem quantidade de paginas e dados validos e se a soma das paginas do programa com a pilha nao ultrapassa 128
    if (prog_np[prog] < 1 || prog_pd[prog] < 0 ||
        prog_pd[prog] > prog_np[prog] ||
        prog_np[prog] + NPILHA > 128) {
        return -1;
    }

    tabela[i].pt = 0;

    /*
    A tabela tem 256 palavras (512 bytes), portanto ocupa um quadro.
    Registra o endereco imediatamente para que libera_espaco() possa
    desfazer qualquer alocacao parcial se uma etapa posterior falhar.
    */
    q = aloca_quadro(i, 2, -1); //aloca um quadro para a tabela de paginas do processo
    if (q < 0) { // verifica se a alocação funcionou
        return -1;
    }
    tabela[i].pt = q * 512; // registra o endereço fisico da tabela de paginas do processo
    pt = (int *) tabela[i].pt; // converte o endereço para ponteiro de int para acessar a tabela de paginas
    zera_quadro(q); // zera o quadro da tabela de paginas do processo

    /*
    Na tabela, 0..127 sao paginas de codigo e 128..255 sao paginas
    de dados. As paginas de dados anteriores a prog_pd nao possuem
    dados inicializados: compartilham o quadro de zeros como somente leitura.
    */
    for (p = 0; p < prog_pd[prog]; p++) { // percorre as paginas de dados que nao possuem dados inicializados
        pt[128 + p] = // Vai registrar na tabela de paginas do processo o mapeamento da pagina virtual para o quadro fisico
        0x4000 | // 0x4000 indica que a pagina eh somente leitura
        (quadro_zero / 512); // quadro_zero é o quadro compartilhado de zeros, dividido por 512 para obter o numero do quadro fisico;
                             // isso por que estamos apenas registrando o mapeamento da pagina virtual para o quadro fisico na tabela
                             // e não foi alocado nenhum quadro fisico para essas paginas de dados que nao possuem dados inicializados
    }

    /*
    Com carga completa, aloca e carrega todas as paginas de codigo agora.
    Com carga por demanda, as entradas de codigo ficam zeradas (ausentes)
    e serao preenchidas pelo tratador de falta de pagina.
    */
    if (CARGA_DEMANDA == 0) {
        for (p = 0; p < prog_pd[prog]; p++) {
            q = aloca_quadro(i, 2, p);
            if (q < 0) {
                libera_espaco(i);
                return -1;
            }
            le_pagina(prog, p, q);
            pt[p] = 0x4000 | q;
        }
    }

    /*
    As paginas de dados inicializados sao carregadas do disco em quadros
    privados e gravaveis. 0x8000 significa escrita permitida, ainda nao
    marcada como modificada.
    */
    for (p = prog_pd[prog]; p < prog_np[prog]; p++) { // percorre as paginas de dados que possuem dados inicializados
        q = aloca_quadro(i, 2, 128 + p); // aloca um quadro fisico para a pagina virtual de dados do processo
        if (q < 0) { //se der erro na alocação do quadro, libera o espaço alocado até agora e retorna -1
            libera_espaco(i);
            return -1;
        }
        le_pagina(prog, p, q); // carrega a pagina do disco para o quadro fisico alocado
        pt[128 + p] = 0x8000 | q; // registra na tabela de paginas do processo, com permissão de escrita (0x8000) e o numero do quadro fisico alocado
    }

    /*
    A pilha ocupa NPILHA paginas depois do programa. Ela comeca zerada e
    gravavel; o ponteiro inicial e definido em monta_processo().
    */
    for (p = prog_np[prog]; p < prog_np[prog] + NPILHA; p++) { // percorre as paginas de pilha do processo
        q = aloca_quadro(i, 2, 128 + p); // aloca um quadro fisico para a pagina virtual de pilha do processo
        if (q < 0) {
            libera_espaco(i);
            return -1;
        }
        zera_quadro(q);
        pt[128 + p] = 0x8000 | q;
    }

    return 0;

}

/*
Trata a excecao 5, que ocorre quando um processo tenta acessar uma pagina de codigo que nao esta presente na memoria.
Como cria_espaco() deixa as páginas de código ausentes, essa funcao carrega a pagina do disco para um quadro fisico e atualiza a tabela de paginas do processo.
*/
int trata_falta_codigo(int *quadro){
    int prog;
    int pag;
    int q;
    int *pt;

    /*
    O quadro salvo pela excecao tem o IP na posicao 7. A funcao so trata
    faltas de busca de codigo em carga por demanda; outras faltas devem
    ser tratadas como erro pelo chamador.
    */
    if (quadro == 0 || CARGA_DEMANDA == 0 ||
        atual < 0 || atual >= MAX_PROC ||
        tabela[atual].estado == LIVRE) {
        return -1;
    }

    prog = tabela[atual].prog;
    if (prog < 0 || prog >= n_progs || tabela[atual].pt == 0) {
        return -1;
    }

    pag = (quadro[7] >> 9) & 127;
    if (pag >= prog_np[prog] || pag >= prog_pd[prog]) {
        return -1;
    }

    pt = (int *) tabela[atual].pt;
    if (pt[pag] != 0) {
        return -1;
    }

    /*
    Estado 3 identifica codigo que pode ser removido por FIFO/LRU.
    aloca_quadro tambem invalida a entrada da vitima, se necessario.
    */
    q = aloca_quadro(atual, 3, pag);
    if (q < 0) {
        return -1;
    }

    le_pagina(prog, pag, q);
    pt[pag] = 0x4000 | q;

    /*
    Se a pagina comeca com o imediato de uma instrucao iniciada na pagina
    anterior, o IP salvo aponta para esse imediato. Volta ao opcode para
    que a CPU reexecute a instrucao agora que a pagina esta presente.
    */
    if (pag > 0 && pag < 16 &&
        (prog_sd[prog] & (1 << pag)) != 0) {
        quadro[7] = quadro[7] - 2;
    }

    n_faltas++;
    est[tabela[atual].pid - 1].faltas++;
    return 0;

}

/*
interrompe a inicializacao quando o kernel ou o diretorio do disco
nao podem ser usados com seguranca.
*/
void erro_inicia_memoria(char *mensagem){
    so_imprime("[SO] erro ao iniciar memoria: ");
    so_imprime(mensagem);
    escreve_caractere('\n');
    so_halt();
}

/*
le o arquivo do disco, verifica condicoes pra criar o pool e cria o pool depois do kernel

*/
void inicia_memoria(void){
    int fim;
    int q;
    int p;
    int *tab;
    int *dir;

    /*
    O pool fica entre o fim da imagem do kernel e QUADRO_FIM.
    Os quadros a partir desse limite incluem as pilhas da BIOS e nao
    podem ser entregues aos processos.
    */
    if (QUADRO_FIM < 3 || QUADRO_FIM > 128) {
        erro_inicia_memoria("limite de quadros do sistema invalido");
        return;
    }

    fim = fim_kernel();
    if (fim <= 0) {
        erro_inicia_memoria("nao foi possivel localizar o fim do kernel");
        return;
    }

    quadro_ini = (fim + 511) / 512;
    if (quadro_ini + 2 >= QUADRO_FIM) {
        erro_inicia_memoria("kernel nao deixa quadros para o pool");
        return;
    }

    tab_kernel = quadro_ini * 512;
    quadro_zero = (quadro_ini + 1) * 512;

    /*
    O vetor qf_* tem 128 entradas, mas o pool termina antes das pilhas
    reservadas para o sistema. LIMITE_QUADROS pode reduzir o pool.
    */
    pool_ini = quadro_ini + 2;
    pool_fim = QUADRO_FIM;
    if (LIMITE_QUADROS < 0) {
        erro_inicia_memoria("LIMITE_QUADROS nao pode ser negativo");
        return;
    }
    if (LIMITE_QUADROS > 0 &&
        pool_ini + LIMITE_QUADROS < pool_fim) {
        pool_fim = pool_ini + LIMITE_QUADROS;
    }

    /*
    Inicializa os metadados dos quadros. O estado 0 identifica quadros
    fora do pool; os quadros reservados do sistema usam estado 2 e os
    quadros disponiveis para processos comecam no estado 1 (livre).
    */
    for (q = 0; q < 128; q++) {
        qf_estado[q] = 0;
        qf_dono[q] = -1;
        qf_pag[q] = -1;
        qf_cont[q] = 0;
        qf_cheg[q] = 0;
    }

    for (q = 0; q < pool_ini; q++) {
        qf_estado[q] = 2;
    }
    for (q = pool_ini; q < pool_fim; q++) {
        qf_estado[q] = 1;
    }

    /*
    A tabela do kernel mapeia as paginas virtuais de codigo e de dados
    para os quadros fisicos de mesmo numero. O tipo 1 e somente leitura
    para processos de usuario; o kernel roda em modo supervisor.
    */
    tab = (int *) tab_kernel;
    for (p = 0; p < 128; p++) {
        tab[p] = 0x4000 | p;
        tab[128 + p] = 0x4000 | p;
    }

    /*
    Le o diretorio do setor linear 0 e copia seus campos para as tabelas
    usadas pelo kernel. Depois zera o quadro, que sera compartilhado como
    pagina somente leitura contendo zeros pelos processos.
    */
    le_setor(0, 0, 0, quadro_zero);
    dir = (int *) quadro_zero;
    n_progs = dir[0];
    if (n_progs < 1 || n_progs > MAX_PROGS) {
        zera_quadro(quadro_zero / 512);
        erro_inicia_memoria("quantidade de programas invalida no diretorio");
        return;
    }

    for (p = 0; p < n_progs; p++) {
        prog_ini[p] = dir[1 + p * 4];
        prog_np[p] = dir[2 + p * 4];
        prog_pd[p] = dir[3 + p * 4];
        prog_sd[p] = dir[4 + p * 4];

        if (prog_ini[p] < 1 || prog_np[p] < 1 ||
            prog_np[p] > 1440 ||
            prog_ini[p] + prog_np[p] > 1440 ||
            prog_pd[p] > prog_np[p]) {
            zera_quadro(quadro_zero / 512);
            erro_inicia_memoria("entrada de programa invalida no diretorio");
            return;
        }
    }

    zera_quadro(quadro_zero / 512);

    seq_cheg = 0;
    cont_env = 0;
    n_faltas = 0;
    n_subst = 0;
    n_falha_cria = 0;
}

// métricas

/*
altera o estado de um processo e atualiza as estatisticas relacionadas
ao tempo ue ele passou em cada estado
a função recebe:
- i: a posição do processo na tabela
- novo: estado para o qual vai mudar
o fluxo é:
1: descobre qual registro de estatisticapertence ao processo usadno o pid
2: consulta o tique atual do relogio
3: verifica o estado anterior
4: acumula o tempo que o processo passou naquele estado
5: atualiza o estado para novo
6: incrementa o contador de entradas no novo estado
7: se o novo estado for LIVRE, registra o momento em que o processo terminou 

*/
void muda_estado(int i, int novo){
    int e;
    int agora;
    int ant;
    e = tabela[i].pid - 1;
    agora = le_tiques();
    ant = tabela[i].estado;
    if(ant == PRONTO){
        est[e].t_pronto = est[e].t_pronto + agora - est[e].desde;
    }
    if(ant == EXECUTANDO){
        est[e].t_exec = est[e].t_exec + agora - est[e].desde;
    }
    if(ant == BLOQUEADO){
        est[e].t_bloq = est[e].t_bloq+ agora - est[e].desde;
    }

    if(novo == EXECUTANDO && est[e].resp_pend == 1){
        est[e].resp_soma = est[e].resp_soma + agora - est[e].desde;
        est[e].resp_n = est[e].resp_n + 1;
        est[e].resp_pend = 0;
    }
    est[e].desde = agora;
    tabela[i].estado = novo;
    if (novo == PRONTO) {
        est[e].n_pronto = est[e].n_pronto + 1;
    }
    if (novo == BLOQUEADO) {
        est[e].n_bloq = est[e].n_bloq + 1;
    }
    if (novo == EXECUTANDO) {
        est[e].n_exec = est[e].n_exec + 1;
    }
    if (novo == LIVRE) {
        est[e].fim = agora;
    }
}

/*
recalcular a prioridade de um processo com base em quanto do seu
quantum ele utilizou
ex: quantum = 2
O processo utilizou os 2 tiques: usado = 2
A prioridade calculcada a partir do uso sera 1000
se a prioridade antes era 500, a nova sera (1000+ 500)/2

o calculo considera o uso de CPU para atualizar a prioridade. Quanto
maior o valor numerico, menor a prioridade no proximo escalonamento.
*/
void atualiza_prio(int i){
    int e;
    int usado;
    e = tabela[i].pid - 1;
    usado = QUANTUM - quantum_restante;
    est[e].prio = (est[e].prio + usado * 1000 / QUANTUM) / 2;
}

/*
recebe uma soma de valores
n: qtd de valores
*/
void imprime_media(int soma, int n){
    int v;
    if (n == 0){
        so_imprime_int(0);
        return;
    }
    v = soma * 10 / n;
    so_imprime_int(v / 10);
    escreve_caractere('.');
    so_imprime_int(v % 10);
}

/*
gera o relatorio no console com as estatisticas
*/
void so_relatorio(void){
    int p;
    int total;
    total = le_tiques();
    if (ocioso_ativo == 1) {
        ocioso_total = ocioso_total + total - ocioso_desde;
        ocioso_ativo = 0;
    }
    so_imprime("\n==== RELATORIO ====\n");
    linha("escalonador (1=RR, 2=PRIO): ", ESCALONADOR);
    linha("quantum (tiques): ", QUANTUM);
    linha("instrucoes por tique: ", ticks_por_fatia);
    linha("processos criados: ", proximo_pid - 1);
    linha("tempo total de execucao (tiques): ", total);
    linha("tempo ocioso (tiques): ", ocioso_total);
    linha("interrupcoes de relogio (10): ", inits[10]);
    linha("interrupcoes de console (8): ", le_cnt_console());
    linha("chamadas de sistema, trap 7: ", inits[7]);
    linha("violacoes de pagina (excecao 1): ", inits[1]);
    linha("faltas de pagina (excecao 5): ", inits[5]);
    linha("processos mortos por excecao: ", n_mortos_excecao);
    linha("preempcoes: ", n_preempcoes);
    linha("memoria: carga por demanda (1=sim): ", CARGA_DEMANDA);
    linha("memoria: politica (1=FIFO, 2=LRU): ", POLITICA);
    linha("memoria: quadros no pool: ", pool_fim - pool_ini);
    linha("memoria: faltas de pagina de codigo atendidas: ", n_faltas);
    linha("memoria: substituicoes de quadro: ", n_subst);
    linha("memoria: criacoes falhas por falta de memoria: ", n_falha_cria);
    for (p = 0; p < proximo_pid - 1; p++) {
        so_imprime("-- pid ");
        so_imprime_int(p + 1);
        so_imprime(": retorno=");
        so_imprime_int(est[p].fim - est[p].criacao);
        so_imprime(" preempcoes=");
        so_imprime_int(est[p].preempcoes);
        so_imprime(" faltas=");
        so_imprime_int(est[p].faltas);
        so_imprime(" resposta_media=");
        imprime_media(est[p].resp_soma, est[p].resp_n);
        so_imprime("\n   pronto: ");
        so_imprime_int(est[p].n_pronto);
        so_imprime("x/");
        so_imprime_int(est[p].t_pronto);
        so_imprime("  bloqueado: ");
        so_imprime_int(est[p].n_bloq);
        so_imprime("x/");
        so_imprime_int(est[p].t_bloq);
        so_imprime("  executando: ");
        so_imprime_int(est[p].n_exec);
        so_imprime("x/");
        so_imprime_int(est[p].t_exec);
        escreve_caractere('\n');
    }
}

/*
encerra
*/
void so_fim(void)
{
    so_relatorio();
    so_halt();
}

//processos

/*
contem um laço infinito
ela representa um processo ocioso(agurdando processos bloqueados
voltarem ao trabalho)
quando nao existe nenhum processo pronto para executar, mas ainda existem
processos vivos e bloqueados, o sistema execta esse processo ocioso. As
interrupções continuam permitindoq ue o sistema perceba quando algum evento
acontece e possa acordar processos.
*/
void ocioso(void){
    for(;;){

    }
}

// ocioso: modo usuario (S=0), P=1, interrupcoes ligadas, tabela identidade do kernel
void instala_ocioso(int *quadro){ //ponteiro quadro
    int k;
    for (k = 0; k < 16; k++){ //percorre as posicoes do contexto do processo
        quadro[k] = 0; // substitui por zero 
    }
    quadro[6] = (int) &pilha_ocioso[31]; //stack pointer; começamos pelo endereco da ultima posicao
    quadro[7] = (int) ocioso; // instruction pointer; define o endereco da primeira instr que sera executada
    quadro[8] = 0x4000; // status register; bits controlam execucao do processador 
    quadro[12] = tab_kernel; // registrador s4; endereço da tabela de paginas do kernel
}

void monta_processo(int i, int prog, int arg){ // i indice do proc, prog indice do prog, arg argumento que sera entregue ao proc
    int base;
    int k;
    base = i * 16; // cada processo tem um contexto com 16 posicoes dentro do quadro[]
    for (k = 0; k < 16; k++) {
        quadros[base + k] = 0; // inicialmente todas as posicoes recebem valor 0
    }
    quadros[base + 0] = arg; // posicao 0 recebe o argumento 
    quadros[base + 6] = (prog_np[prog] + NPILHA) * 512; // stack pointer; qtd paginas prog + qtd pagina reserv pilha -> converte em endereco
    quadros[base + 7] = 0; // instruction pointer; endereco inicial de execucao
    quadros[base + 8] = 0x4000; // registrador de estado
    quadros[base + 12] = tabela[i].pt; // registrador s4; endereco de tabelas de paginas do proc
}

/*
enfilera o numero i no final da fila
*/
void fila_entra(int i){
    fila[nf] = i;
    nf = nf + 1;
}

/*
remove o numero i do comeco da fila
*/
void fila_remove(int i){
    for(int k = 0; k < nf; k++){
        if(fila[k] == i){
            for(int j = k; j < nf - 1; j++){
                fila[j] = fila[j + 1];
            }
            nf = nf - 1;
            return;
        }
    }
}

int so_cria(int prog, int arg){
    int i;
    int e;
    if (proximo_pid > MAX_PID){ // se o proximo pid passa do limite de pid, funcao falha
        return -1;
    }
    if (prog < 0 || prog >= n_progs){ // se o programa for negativo ou igual/maior que n_progs, falha
        return -1;
    }
    for (i = 0; i < MAX_PROC; i++){ 
        if (tabela[i].estado == LIVRE){ // percorre o loop e procura uma posicao com estado livre
            tabela[i].prog = prog;  // registra qual programa vai ser criado
            if (cria_espaco(i, prog) < 0){  // prepara a memoria do espaco. se falhar, incrementa contador e retorna erro (chama libera_espaco)
                n_falha_cria++;
                return -1;
            }
            monta_processo(i, prog, arg); // monta o contexto e os 16 valores iniciais do processo
            tabela[i].pid = proximo_pid; //recebe o proximo pid disponivel
            tabela[i].motivo = 0;
            tabela[i].arg = 0;
            e = proximo_pid - 1; //pid comecam em 1, indices do vetor comecam em 0 
            est[e].criacao = le_tiques(); //instante que o processo foi criado
            est[e].desde = est[e].criacao; //instante que comeca a contabilizacao do estado atual
            est[e].prio = 500; // prioridade inicial
            proximo_pid++; //incrementa o pid
            muda_estado(i, PRONTO); //processo se torna pronto
            fila_entra(i); //insere o indice i na fila de processos prontos
            return tabela[i].pid; //retorna o pid do processo criado
        }
    }
    return -1; //nao encontrou posicao livre para criar outro processo
}

/*
busca o pid(process identifier)
*/
int busca_pid(int pid){
    for(int i = 0; i < MAX_PROC; i++){
        if(tabela[i].estado != LIVRE && tabela[i].pid == pid){
            return i;
        }
    }
    return -1;
}

/*
verifica se tem pelo menos 1 processo ativo na tabela de processos.
*/
int ha_vivos(void){
    for(int i = 0; i < MAX_PROC; i++){
        if(tabela[i].estado != LIVRE) return 1;
    }
    return 0;
}

/*
essa função salva o contexto(os 16 registradores) do processo atual
na tabela global de quadros antes de uma troca de contexto
*/
void salva_quadro(int *quadro){
    if(atual < 0) return;
    int base = atual * 16;

    for(int k = 0; k < 16; k++){
        quadros[base + k] = quadro[k];
    }
}

/*
é o caminho inverso do salva_quadro. Ela carrega de volta os 
16 registradores salvos do processo atual para a CPU antes dele
voltar a executar.
*/
void restaura_quadro(int *quadro){
    if (atual < 0) return;
    int base = atual * 16;

    for(int k = 0; k < 16; k++){
        quadro[k] = quadros[base + k];
    }
}

/*
é uma função auxiliar de linha
recebe o indice de um processo e retorna a sua prioridade
*/
int prio_de(int i){
    return est[tabela[i].pid - 1].prio;
}

/* 
essa função serve pra escolher qual processo receberá a CPU
fluxo:
1:se ja existe um processo executando e ele continua no estado
EXECUTANDO, mantem o processo e restaura
2:caso contrario define atual = -1
3: Se Escalonador = 2, percorre a fila procurando o processo
com a menor prioridade numérioca.
4: remove o escolhido da fila
5: Se o sistema estava contabilizando tempo ocioso, encerra esse
processo.
6: atualiza atual para o índice do processo escolhido
7: reinicia o quantum
8: muda o estado de escolhido para EXECUTANDO.

*/
void so_escalona(void){
    int melhor;
    int i;
    int agora;
    if(atual >= 0 && tabela[atual].estado == EXECUTANDO){
        return;
    }
    atual = -1;
    if(nf == 0) return;
    melhor = 0;
    if(ESCALONADOR == 2){
        for(int k = 1; k < nf; k++){
            if(prio_de(fila[k]) < prio_de(fila[melhor])){
                melhor = k;
            }
        }
    }
    i = fila[melhor];
    for(int k = melhor; k < nf - 1; k++){
        fila[k] = fila[k + 1];
    }
    nf = nf - 1;
    if(ocioso_ativo == 1){
        agora = le_tiques();
        ocioso_total = ocioso_total + agora - ocioso_desde;
        ocioso_ativo = 0;
    }
    atual = i;
    quantum_restante = QUANTUM;
    muda_estado(i, EXECUTANDO);
}

/*
faz um processo bloqueado voltar a ficar pronto
recebe
*/
void desbloqueia(int k, int ret){
    quadros[k * 16] = ret;
    muda_estado(k, PRONTO);
    est[tabela[k].pid - 1].resp_pend = 1;
    fila_entra(k);
}

/* 
acorda processos que estavam esperando o término de outro processo
*/
void acorda_esperando(int pid){
    for(int k = 0; k < MAX_PROC; k++){
        if(tabela[k].estado == BLOQUEADO && tabela[k].motivo == ESPERA_PROC
            && tabela[k].arg == pid){
                desbloqueia(k, 0);
            }
    }
}

/*
verifica se algum processo bloqueado já pode voltar a executar
ele percorre os processos e trata dois tipos de espera
caso 1 - ESPERA_LE:
-tenta ler um caractere com o le_console()
-se recebeu um caractere(c >= 0), desbloqueia o processo
e entrega seu caractere como retorno

caso 2 - ESPERA_ESCREVE
-verifica se a saída está pronta com saida_pronta()
-se tiver escreve o caractere
-desbloqueia
*/
void so_pendencias(void){
    int c;
    for(int k = 0; k < MAX_PROC; k++){
        if(tabela[k].estado == BLOQUEADO){
            if(tabela[k].motivo == ESPERA_LE){
                c = le_console();
                if(c >= 0) desbloqueia(k, c);
            } else if (tabela[k].motivo == ESPERA_ESCREVE){
                if(saida_pronta()){
                    escreve_caractere(tabela[k].arg);
                    desbloqueia(k, 0);
                }
            }
        }
    }
}

/*
essa funcao coordena a troca de contexto entre processos
fluxo:
1: se o processo atual não morreui, salva seu contexto
2: verifica pendencias de entrada e saida
3: executa o escalonador para escolher quem vai usar a CPU
4: se nao encontrou processo pronto
4.5: se ainda existem processos vivos, ativa o processo ocioso, 
registra o inicio do periodo ocioso e instala seu contexto
4.6: se nao existem processos vivos, encerra o sistema com so_fim()
5: se encontrou  um processo, restaura seu contexto
6: retorna o valor que estava no registrador de retorno
*/
int so_troca(int *quadro, int morto){
    if(morto == 0){
        salva_quadro(quadro);
    }
    so_pendencias();
    so_escalona();
    if(atual < 0){
        if(ha_vivos()){
           if (ocioso_ativo == 0) {
                ocioso_ativo = 1;
                ocioso_desde = le_tiques();
            }
            instala_ocioso(quadro);
            return 0; 
        }
        so_fim();
    }
    restaura_quadro(quadro);
    return quadro[0];
}

/*
bloqueia o processo que está executando porque ele precisa 
esperar alguma coisa
*/
int bloqueia(int *quadro, int motivo, int arg)
{
    atualiza_prio(atual);
    muda_estado(atual, BLOQUEADO);
    tabela[atual].motivo = motivo;
    tabela[atual].arg = arg;
    return so_troca(quadro, 0);
}

/*
Encerra o processo indicado por pid; pid zero indica o processo atual.
No T3, tambem libera os quadros de memoria que pertencem ao processo.
*/
int so_mata(int *quadro, int pid){
    int i;

    i = atual;
    if (pid != 0) {
        i = busca_pid(pid);
    }
    if (i < 0 || i >= MAX_PROC || tabela[i].estado == LIVRE) {
        return -1;
    }

    if (tabela[i].estado == PRONTO) {
        fila_remove(i);
    }

    acorda_esperando(tabela[i].pid);
    muda_estado(i, LIVRE);
    libera_espaco(i);

    if (tabela[i].pid == 1) {
        so_fim();
    }

    if (i != atual) {
        return 0;
    }

    return so_troca(quadro, 1);
}

/*
adiciona o argumento a2 na criacao do processo a1, que é o indice do programa no diretorio do disco
*/
int so_syscall(int *quadro, int num, int a1, int a2)
{
    int i;
    int c;
    inits[7] = inits[7] + 1;
    if (num == SO_LE) {
        c = le_console();
        if (c >= 0) {
            return c;
        }
        return bloqueia(quadro, ESPERA_LE, 0);
    }
    if (num == SO_ESCREVE) {
        if (saida_pronta()) {
            escreve_caractere(a1);
            return 0;
        }
        return bloqueia(quadro, ESPERA_ESCREVE, a1);
    }
    if (num == SO_CRIA_PROC) {
        return so_cria(a1, a2);
    }
    if (num == SO_MATA_PROC) {
        return so_mata(quadro, a1);
    }
    if (num == SO_ESPERA_PROC) {
        i = busca_pid(a1);
        if (i < 0 || i == atual) {
            return -1;
        }
        return bloqueia(quadro, ESPERA_PROC, a1);
    }
    return -1;
}


/*
Trata as excecoes do sistema operacional, que podem ser:
1 - violacao de acesso
5 - falta de pagina
*/
void so_excecao(int *quadro, int num){
    if (quadro == 0 || num < 1 || num > 5 ||
        atual < 0 || atual >= MAX_PROC ||
        tabela[atual].estado == LIVRE) {
        so_halt();
        return;
    }

    inits[num] = inits[num] + 1;

    /*
    Uma falta de quadro pode ser resolvida quando o codigo da pagina
    ainda esta no disco. Ao retornar, a ponte restaura o quadro e a CPU
    tenta novamente a instrucao que causou a falta.
    */
    if (num == 5 && trata_falta_codigo(quadro) == 0) {
        return;
    }

    n_mortos_excecao = n_mortos_excecao + 1;
    so_mata(quadro, 0);
}

/*
interrupcao do relogio: trata pendencias e aplica a preempcao por quantum
Adaptado do T2: agora faz o envelhecimento dos quadros de memoria, se a politica for LRU
*/
void so_tick(int *quadro){
    int antigo;
    inits[10] = inits[10] + 1;

    if (POLITICA == 2 && ENVELHECE_A_CADA > 0) {
        cont_env = cont_env + 1;
        if (cont_env >= ENVELHECE_A_CADA) {
            cont_env = 0;
            envelhece();
        }
    }

    so_pendencias();
    if (atual < 0) {
        so_escalona();
        if (atual >= 0) {
            restaura_quadro(quadro);
        }
        return;
    }
    quantum_restante = quantum_restante - 1;
    if (quantum_restante > 0) {
        return;
    }
    atualiza_prio(atual);
    if (nf == 0) {
        quantum_restante = QUANTUM;      /* ninguem esperando: continua */
        return;
    }
    antigo = atual;
    salva_quadro(quadro);
    muda_estado(atual, PRONTO);
    fila_entra(atual);
    so_escalona();
    restaura_quadro(quadro);
    if (atual != antigo) {
        n_preempcoes = n_preempcoes + 1;
        est[tabela[antigo].pid - 1].preempcoes = est[tabela[antigo].pid - 1].preempcoes + 1;
    }
}

/*
Inicializa a memoria virtual, cria o processo init e instala seu contexto
no quadro de boot para que ele comece a executar em modo usuario.
*/
void so_inicia(int *quadro_boot){
    int i;
    int pid_init;

    if (quadro_boot == 0) {
        so_halt();
        return;
    }

    for (i = 0; i < MAX_PROC; i++) {
        tabela[i].estado = LIVRE;
        tabela[i].pid = 0;
        tabela[i].motivo = 0;
        tabela[i].arg = 0;
        tabela[i].pt = 0;
    }

    proximo_pid = 1;
    atual = -1;
    nf = 0;
    quantum_restante = QUANTUM;
    n_preempcoes = 0;
    n_mortos_excecao = 0;
    ocioso_total = 0;
    ocioso_ativo = 0;
    ocioso_desde = 0;

    inicia_memoria();

    pid_init = so_cria(PROG_INIT, 0);
    if (pid_init < 0) {
        so_imprime("[SO] erro: nao foi possivel criar o processo init\n");
        so_halt();
        return;
    }

    so_escalona();
    if (atual < 0) {
        so_halt();
        return;
    }

    restaura_quadro(quadro_boot);
}

