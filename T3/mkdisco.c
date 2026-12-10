/*
mkdisco.c - monta o arquivo de imagem do disco usado pelo T3

Uso:
    mkdisco disco.img init.mob worker.mob ...

O simulador representa o disco como um arquivo binario com:
- 2 faces;
- 40 trilhas por face;
- 18 setores por trilha;
- 512 bytes por setor.

Setor linear 0 e reservado ao diretorio dos programas.
Os setores seguintes recebem os bytes dos arquivos .mob, em sequencia.
*/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define FACES_DISCO      2
#define TRILHAS_DISCO   40
#define SETORES_POR_TRILHA 18
#define TAM_SETOR       512
#define TAM_DISCO       (FACES_DISCO * TRILHAS_DISCO * SETORES_POR_TRILHA * TAM_SETOR)
#define MAX_PROGS       16

/*
informacoes de um programa que sao gravadas no setor 0.

- ini: setor linear inicial no disco;
- np: quantidade de paginas/setores ocupados pelo programa;
- pd: primeira pagina que contem dados gravaveis;
- sd: mascara de paginas que comecam com o imediato de uma instrucao
  iniciada na pagina anterior.
*/
typedef struct {
    unsigned int ini;
    unsigned int np;
    unsigned int pd;
    unsigned int sd;
} InformacaoPrograma;

/*
grava uma palavra de 16 bits no formato big-endian usado pelo Mancha.
*/
void escreve_palavra(unsigned char *p, unsigned int endereco, unsigned int valor)
{
    p[endereco] = (unsigned char) ((valor >> 8) & 255);
    p[endereco + 1] = (unsigned char) (valor & 255);
}

/*
grava o diretorio no setor 0.

O formato usado pelo diretorio e compartilhado com so_inicia():
- palavra 0: numero de programas;
- cada programa ocupa 4 palavras:
  setor inicial, numero de paginas, primeira pagina de dados e mascara sd.
*/
void grava_diretorio(unsigned char *disco,
                     InformacaoPrograma *programas,
                     int n)
{
    unsigned int pos;
    int i;

    pos = 0;
    escreve_palavra(disco, pos, n);
    pos = pos + 2;

    for (i = 0; i < n; i++) {
        escreve_palavra(disco, pos, programas[i].ini);
        escreve_palavra(disco, pos + 2, programas[i].np);
        escreve_palavra(disco, pos + 4, programas[i].pd);
        escreve_palavra(disco, pos + 6, programas[i].sd);
        pos = pos + 8;
    }
}

/*
le uma palavra de 16 bits de uma imagem de programa.
Enderecos ausentes sao tratados como zero.
*/
unsigned int le_palavra(unsigned char *imagem, unsigned int endereco)
{
    unsigned int alto;
    unsigned int baixo;

    alto = imagem[endereco];
    baixo = imagem[endereco + 1];
    return (alto << 8) | baixo;
}

/*
informa se a instrucao em endereco exige uma palavra adicional de imediato.

Os modos imediato, absoluto e de deslocamento usam MOD=4, MOD=5 ou MOD=6.
Nas instrucoes do formato registrador e especial, esses modos ficam nos
bits 5 a 3 da palavra. A unica instrucao especial do formato condicional
que usa um operando desta forma e jmpc (codop 8).
*/
int instrucao_requer_imediato(unsigned char *imagem, unsigned char *codigo_presente, unsigned int endereco)
{
    unsigned int palavra;
    unsigned int formato;
    unsigned int codop;
    unsigned int mod;

    if (endereco + 1 >= TAM_DISCO)
        return 0;
    if (!codigo_presente[endereco] || !codigo_presente[endereco + 1])
        return 0;

    palavra = le_palavra(imagem, endereco);
    formato = (palavra >> 14) & 3;

    if (formato == 0) {
        mod = (palavra >> 3) & 7;
    } else if (formato == 1) {
        mod = (palavra >> 3) & 7;
    } else if (formato == 2) {
        codop = (palavra >> 10) & 15;
        if (codop != 8)
            return 0;
        mod = (palavra >> 3) & 7;
    } else {
        return 0;
    }

    return mod == 4 || mod == 5 || mod == 6;
}

/*
calcula a mascara sd percorrendo as instrucoes presentes no segmento T.

Quando uma palavra de imediato comeca em uma pagina p, mas a palavra de
instrucao comecou na pagina p-1, o bit p da mascara e ligado.
Isso permite ao kernel carregar a palavra anterior sem interpretar o
imediato como uma nova instrucao.
*/
unsigned int calcula_sd(unsigned char *imagem, unsigned char *codigo_presente, unsigned int endereco_max)
{
    unsigned int endereco;
    unsigned int tamanho;
    unsigned int pagina;
    unsigned int sd;

    sd = 0;
    endereco = 0;

    while (endereco < endereco_max) {
        tamanho = 2;

        if (instrucao_requer_imediato(imagem, codigo_presente, endereco))
            tamanho = 4;

        if (tamanho == 4) {
            pagina = (endereco + 2) / TAM_SETOR;
            if (pagina > 0 &&
                pagina < 32 &&
                pagina != endereco / TAM_SETOR)
                sd = sd | (1u << pagina);
        }

        endereco = endereco + tamanho;
    }

    return sd;
}

/*
monta a imagem de um programa a partir de um arquivo .mob.

- linhas T: bytes do segmento de codigo;
- linhas D: bytes do segmento de dados;
- linhas P: simbolos publicos, ignorados aqui;
- o maior endereco encontrado define quantas paginas o programa ocupa.
*/
int monta_programa(const char *nome_mob, unsigned char *disco, unsigned int setor_atual, InformacaoPrograma *info)
{
    FILE *arquivo;
    char linha[256];
    unsigned char *imagem;
    unsigned char *codigo_presente;
    unsigned char *dados_presente;
    unsigned int endereco;
    unsigned int valor;
    unsigned int maior_codigo;
    unsigned int maior_dados;
    unsigned int maior;
    unsigned int primeiro_dados;
    unsigned int np;
    unsigned int pd;
    unsigned int setor;
    unsigned int pagina;
    char tipo;
    int resultado;

    /* 
    verifica se o arquivo existe, consegue abrir e se tem o formato correto
    */
    arquivo = fopen(nome_mob, "r");
    if (arquivo == NULL) {
        fprintf(stderr, "erro: nao foi possivel abrir %s\n", nome_mob);
        return -1;
    }
    if (fgets(linha, sizeof(linha), arquivo) == NULL ||
        strncmp(linha, "mobj 1", 6) != 0) {
        fprintf(stderr, "erro: %s nao e um arquivo objeto mobj 1\n", nome_mob);
        fclose(arquivo);
        return -1;
    }

    /*
    aloca memoria para as imagens do programa, separando o T e D
    */
    imagem = (unsigned char *) calloc(TAM_DISCO, 1);
    codigo_presente = (unsigned char *) calloc(TAM_DISCO, 1);
    dados_presente = (unsigned char *) calloc(TAM_DISCO, 1);

    if (imagem == NULL || codigo_presente == NULL || dados_presente == NULL) {
        fprintf(stderr, "erro: memoria insuficiente\n");
        fclose(arquivo);
        free(imagem);
        free(codigo_presente);
        free(dados_presente);
        return -1;
    }

    maior_codigo = 0;
    maior_dados = 0;
    primeiro_dados = TAM_DISCO;

    while (fgets(linha, sizeof(linha), arquivo) != NULL) {
        resultado = sscanf(linha, " %c %x %x", &tipo, &endereco, &valor);
        if (resultado != 3)
            continue;

        if (tipo == 'T') {
            if (endereco >= TAM_DISCO)
                continue;

            imagem[endereco] = (unsigned char) (valor & 255);
            codigo_presente[endereco] = 1;
            if (endereco + 1 > maior_codigo)
                maior_codigo = endereco + 1;
        } else if (tipo == 'D') {
            if (endereco >= TAM_DISCO)
                continue;

            imagem[endereco] = (unsigned char) (valor & 255);
            dados_presente[endereco] = 1;
            if (endereco + 1 > maior_dados)
                maior_dados = endereco + 1;
            if (endereco < primeiro_dados)
                primeiro_dados = endereco;
        }
    }

    fclose(arquivo);

    maior = maior_codigo;
    if (maior_dados > maior)
        maior = maior_dados;

    if (maior == 0)
        np = 1;
    else
        np = (maior + TAM_SETOR - 1) / TAM_SETOR;

    if (np > TAM_DISCO / TAM_SETOR) {
        fprintf(stderr, "erro: programa %s ocupa paginas demais\n", nome_mob);
        free(imagem);
        free(codigo_presente);
        free(dados_presente);
        return -1;
    }

    /*
    pd e a primeira pagina contendo dados inicializados.
    Quando nao houver dados, todas as paginas podem ser tratadas como codigo.
    */
    if (primeiro_dados == TAM_DISCO)
        pd = np;
    else
        pd = primeiro_dados / TAM_SETOR;

    /*
    A mascara sd informa quais paginas comecam com dados que pertencem
    a uma instrucao iniciada na pagina anterior.
    */
    info->ini = setor_atual;
    info->np = np;
    info->pd = pd;
    info->sd = calcula_sd(imagem, codigo_presente, maior_codigo);

    /*
    Cada pagina virtual vira exatamente um setor no disco.
    Os bytes nao usados da pagina ja sao zero, pois imagem foi calloc().
    */
    for (pagina = 0; pagina < np; pagina++) {
        setor = setor_atual + pagina;
        if (setor * TAM_SETOR + TAM_SETOR > TAM_DISCO) {
            fprintf(stderr, "erro: disco cheio ao montar %s\n", nome_mob);
            free(imagem);
            free(codigo_presente);
            free(dados_presente);
            return -1;
        }

        memcpy(disco + setor * TAM_SETOR,
               imagem + pagina * TAM_SETOR,
               TAM_SETOR);
    }

    free(imagem);
    free(codigo_presente);
    free(dados_presente);
    return np;
}

/*
monta a imagem completa do disco.
O primeiro argumento e o nome do arquivo de saida.
Os argumentos seguintes sao os arquivos .mob na ordem do diretorio.
*/
int main(int argc, char **argv)
{
    FILE *arquivo;
    unsigned char *disco;
    InformacaoPrograma programas[MAX_PROGS];
    unsigned int setor_atual;
    int n_progs;
    int i;
    int np;

    if (argc < 3) {
        fprintf(stderr,
                "uso: %s disco.img init.mob worker.mob ...\n",
                argv[0]);
        return 1;
    }

    n_progs = argc - 2;
    if (n_progs > MAX_PROGS) {
        fprintf(stderr,
                "erro: no maximo %d programas cabem no diretorio\n",
                MAX_PROGS);
        return 1;
    }

    /*
    calloc() garante que setores sem conteudo sejam preenchidos com zeros.
    */
    disco = (unsigned char *) calloc(TAM_DISCO, 1);
    if (disco == NULL) {
        fprintf(stderr, "erro: memoria insuficiente para montar o disco\n");
        return 1;
    }

    /* O setor 0 fica reservado ao diretorio. */
    setor_atual = 1;

    for (i = 0; i < n_progs; i++) {
        np = monta_programa(argv[i + 2],
                            disco,
                            setor_atual,
                            &programas[i]);
        if (np < 0) {
            free(disco);
            return 1;
        }
        setor_atual = setor_atual + (unsigned int) np;
    }

    grava_diretorio(disco, programas, n_progs);

    arquivo = fopen(argv[1], "wb");
    if (arquivo == NULL) {
        fprintf(stderr, "erro: nao foi possivel criar %s\n", argv[1]);
        free(disco);
        return 1;
    }

    if (fwrite(disco, 1, TAM_DISCO, arquivo) != TAM_DISCO) {
        fprintf(stderr, "erro: falha ao escrever %s\n", argv[1]);
        fclose(arquivo);
        free(disco);
        return 1;
    }

    fclose(arquivo);
    free(disco);
    return 0;
}