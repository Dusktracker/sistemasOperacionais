// tela.c -- desenho da tela do simulador do Mancha completo, no mesmo
// estilo do simulador do Mancha Mínimo (curses, layout com cursor de
// linha "y" avançando seção a seção -- ver mancha_minimo/src/tela.c).
//
// O console ocupa TODA a altura que sobrar depois das outras seções, e
// pode ser rolado com PgUp/PgDn/Home/End.

#include "tela.h"
#include "instrucao.h"

#include <curses.h>
#include <locale.h>
#include <string.h>
#include <stdio.h>

#define COR_STATUS   1
#define COR_TITULO   2
#define COR_MEM_IP   3
#define COR_MENSAGEM 4
#define COR_SUPERV   5

#define MEM_LINHAS             6
#define MEM_PALAVRAS_POR_LINHA 8

// Linhas que NÃO são do console (ver tela_desenha, na ordem):
//  1 título
//  1 cabeçalho do console
//  1 status, 2 registradores de usuário, 2 de supervisor, 1 flags,
//  1 relógio/disco, 1 próxima instrução      -> 8
//  1 título da memória + MEM_LINHAS
//  1 mensagem
//  3 rodapé (separador, comando, ajuda)
#define LINHAS_FIXAS (1 + 1 + 8 + 1 + MEM_LINHAS + 1 + 3)
#define CONSOLE_MINIMO 3

// Estado da rolagem do console: quantas linhas (já quebradas) estamos
// acima do final da saída. 0 = colado no final (comportamento normal).
static int g_rolagem = 0;
// Altura do console na última vez em que foi desenhado (usada para
// saber o tamanho de uma "página" ao rolar).
static int g_console_linhas = CONSOLE_MINIMO;

void tela_inicializa(void)
{
  setlocale(LC_ALL, "");
  initscr();
  cbreak();
  noecho();
  timeout(0);
  keypad(stdscr, TRUE);
  curs_set(0);

  if (has_colors()) {
    start_color();
    init_pair(COR_STATUS,   COLOR_BLACK, COLOR_CYAN);
    init_pair(COR_TITULO,   COLOR_BLACK, COLOR_WHITE);
    init_pair(COR_MEM_IP,   COLOR_BLACK, COLOR_YELLOW);
    init_pair(COR_MENSAGEM, COLOR_YELLOW, COLOR_BLACK);
    init_pair(COR_SUPERV,   COLOR_BLACK, COLOR_GREEN);
  }
}

void tela_finaliza(void) { endwin(); }

// As teclas de rolagem são consumidas aqui: quem chama (main.c) recebe
// ERR, como se nenhuma tecla tivesse sido digitada.
int tela_le_tecla(void)
{
  int ch = getch();
  int pagina = g_console_linhas > 1 ? g_console_linhas - 1 : 1;

  switch (ch) {
    case KEY_PPAGE: g_rolagem += pagina; return ERR;   // PgUp: sobe
    case KEY_NPAGE: g_rolagem -= pagina; return ERR;   // PgDn: desce
    case KEY_HOME:  g_rolagem = 1 << 30; return ERR;   // vai pro começo
    case KEY_END:   g_rolagem = 0;       return ERR;   // volta pro final
    default:        return ch;
  }
}

// ---------------------------------------------------------------- console

// Pega a próxima linha "visual" do texto a partir de i: termina em '\n'
// ou quando atinge 'largura' caracteres (quebra automática).
// Devolve o índice de onde começa a linha seguinte.
static int proxima_linha(const char *s, int tam, int i, int largura,
                         int *ini, int *fim)
{
  *ini = i;
  int j = i;
  while (j < tam && s[j] != '\n' && j - i < largura) j++;
  *fim = j;
  if (j < tam && s[j] == '\n') j++;      // consome o '\n'
  return j;
}

static int desenha_console(int y0, int col0, int largura, int n_linhas, disp_t *disp)
{
  if (largura < 1) largura = 1;

  int tam;
  const char *saida = console_saida(disp, &tam);

  // 1ª passada: quantas linhas visuais existem no total?
  int total = 0;
  for (int i = 0, ini, fim; i < tam; ) {
    i = proxima_linha(saida, tam, i, largura, &ini, &fim);
    total++;
  }

  // limita a rolagem ao que existe
  int max_rolagem = total > n_linhas ? total - n_linhas : 0;
  if (g_rolagem > max_rolagem) g_rolagem = max_rolagem;
  if (g_rolagem < 0) g_rolagem = 0;

  // índice (em linhas visuais) da primeira linha que aparece na tela
  int primeira = total - n_linhas - g_rolagem;

  // cabeçalho
  mvhline(y0, col0, ACS_HLINE, largura);
  if (g_rolagem > 0)
    mvprintw(y0, col0 + 2, " console (saida) -- ROLADO: %d linhas acima do fim (End volta) ",
             g_rolagem);
  else
    mvprintw(y0, col0 + 2, " console (saida) -- PgUp/PgDn rolam ");

  // limpa a área
  for (int k = 0; k < n_linhas; k++) { move(y0 + 1 + k, col0); clrtoeol(); }

  // 2ª passada: desenha só as linhas visíveis
  int idx = 0;
  for (int i = 0, ini, fim; i < tam; idx++) {
    i = proxima_linha(saida, tam, i, largura, &ini, &fim);
    if (idx < primeira) continue;
    if (idx >= primeira + n_linhas) break;
    move(y0 + 1 + (idx - primeira), col0);
    for (int j = ini; j < fim; j++) {
      unsigned char c = (unsigned char)saida[j];
      if (c == '\t') c = ' ';
      if (c >= 32) addch(c);              // ignora caracteres de controle
    }
  }

  return y0 + n_linhas + 1;
}

// ------------------------------------------------------------- memória

static int desenha_memoria(int y0, int col0, cpu_t *cpu, mem_t *mem)
{
  uint16_t ip = cpu_r(cpu, 7);
  int metade = (MEM_LINHAS * MEM_PALAVRAS_POR_LINHA * 2) / 2;
  int base = (ip - metade) & ~0xF;
  if (base < 0) base = 0;
  if (base > 0xFFFF - MEM_LINHAS * MEM_PALAVRAS_POR_LINHA * 2)
    base = 0xFFFF - MEM_LINHAS * MEM_PALAVRAS_POR_LINHA * 2;

  mvprintw(y0, col0, "memoria (janela de enderecos virtuais em volta do ip; traduzidos p/ segmento de codigo):");
  for (int i = 0; i < MEM_LINHAS; i++) {
    uint16_t end = (uint16_t)(base + i * MEM_PALAVRAS_POR_LINHA * 2);
    move(y0 + 1 + i, col0);
    printw("%04X: ", end);
    for (int j = 0; j < MEM_PALAVRAS_POR_LINHA; j++) {
      uint16_t e = (uint16_t)(end + j * 2);
      uint32_t real = cpu_traduz_exibicao(cpu, e, false);
      uint16_t palavra = mem_le_palavra(mem, real);
      bool eh_ip = (e == ip);
      if (eh_ip) attron(COLOR_PAIR(COR_MEM_IP) | A_BOLD);
      printw("%04X ", palavra);
      if (eh_ip) attroff(COLOR_PAIR(COR_MEM_IP) | A_BOLD);
    }
  }
  return y0 + 1 + MEM_LINHAS;
}

// --------------------------------------------------------------- geral

void tela_desenha(cpu_t *cpu, mem_t *mem, disp_t *disp,
                   const char *arquivo, bool rodando, int velocidade,
                   const char *mensagem, const char *linha_comando)
{
  erase();

  int altura, largura;
  getmaxyx(stdscr, altura, largura);

  // o console usa tudo o que sobra depois das outras seções
  int n_console = altura - LINHAS_FIXAS;
  if (n_console < CONSOLE_MINIMO) n_console = CONSOLE_MINIMO;
  g_console_linhas = n_console;

  int y = 0;

  attron(COLOR_PAIR(COR_TITULO) | A_BOLD);
  mvhline(y, 0, ' ', largura);
  mvprintw(y, 1, "Simulador Mancha completo  --  %s", arquivo);
  attroff(COLOR_PAIR(COR_TITULO) | A_BOLD);
  y++;

  y = desenha_console(y, 1, largura - 2, n_console, disp);

  bool supervisor = cpu_modo_supervisor(cpu);
  bool paginacao = cpu_paginacao_ativa(cpu);

  attron(COLOR_PAIR(COR_STATUS));
  mvhline(y, 0, ' ', largura);
  mvprintw(y, 1, "%s  modo=%s  %s  D%d  instr=%ld  evento: %s",
            rodando ? "RODANDO" : "PARADO",
            supervisor ? "SUP" : "USR",
            paginacao ? "paginacao" : "segmentacao",
            velocidade, cpu_num_instrucoes(cpu), cpu_ultimo_evento(cpu));
  attroff(COLOR_PAIR(COR_STATUS));
  y++;

  // registradores de usuário
  mvprintw(y, 1, "r0=%04X   r1=%04X   r2=%04X   r3=%04X   r4=%04X",
            cpu_r(cpu,0), cpu_r(cpu,1), cpu_r(cpu,2), cpu_r(cpu,3), cpu_r(cpu,4));
  y++;
  mvprintw(y, 1, "bp=%04X   sp=%04X   ip=%04X",
            cpu_r(cpu,5), cpu_r(cpu,6), cpu_r(cpu,7));
  y++;

  // registradores de supervisor
  attron(COLOR_PAIR(COR_SUPERV));
  mvprintw(y, 1, "sr=%04X   s1=%04X   s2=%04X   s3=%04X",
            cpu_s(cpu,0), cpu_s(cpu,1), cpu_s(cpu,2), cpu_s(cpu,3));
  y++;
  if (paginacao)
    mvprintw(y, 1, "pt=%04X (ponteiro da tabela de paginas)   s5=%04X   s6=%04X   s7=%04X",
              cpu_s(cpu,4), cpu_s(cpu,5), cpu_s(cpu,6), cpu_s(cpu,7));
  else
    mvprintw(y, 1, "cs=%04X   cl=%04X   ds=%04X   dl=%04X",
              cpu_s(cpu,4), cpu_s(cpu,5), cpu_s(cpu,6), cpu_s(cpu,7));
  attroff(COLOR_PAIR(COR_SUPERV));
  y++;

  // flags
  mvprintw(y, 1, "flags: S=%d P=%d I=%d D=%d   N=%d O=%d Z=%d C=%d%s",
            cpu_bit(cpu, SR_S), cpu_bit(cpu, SR_P), cpu_bit(cpu, SR_I), cpu_bit(cpu, SR_D),
            cpu_bit(cpu, SR_N), cpu_bit(cpu, SR_O), cpu_bit(cpu, SR_Z), cpu_bit(cpu, SR_C),
            cpu_parada(cpu) ? "     ** CPU PARADA (halt) **" : "");
  y++;

  // dispositivos
  bool ocupado, erro_disco;
  int ticks;
  disp_estado_disco(disp, 0, &ocupado, &erro_disco, &ticks);
  mvprintw(y, 1, "relogio: contador=%04X limite=%04X   disco0: %s%s   mascara interrupcoes=%02X",
            disp_relogio_contador(disp), disp_relogio_limite(disp),
            ocupado ? "ocupado" : "livre", erro_disco ? " (erro)" : "",
            disp_mascara_interrupcoes(disp));
  y++;

  // próxima instrução
  char desmontado[64];
  cpu_desmonta_proxima(cpu, desmontado, sizeof(desmontado));
  mvprintw(y, 1, "proxima instrucao em %04X: %s", cpu_r(cpu,7), desmontado);
  y++;

  y = desenha_memoria(y, 1, cpu, mem);

  attron(COLOR_PAIR(COR_MENSAGEM));
  mvhline(y, 1, ' ', largura - 2);
  if (mensagem != NULL && mensagem[0] != '\0') mvprintw(y, 1, "%s", mensagem);
  attroff(COLOR_PAIR(COR_MENSAGEM));

  // rodapé: sempre nas 3 últimas linhas do terminal
  int lin_cmd = altura - 2;
  mvhline(lin_cmd - 1, 0, ACS_HLINE, largura);
  mvprintw(lin_cmd, 1, "comando> %s", linha_comando);
  mvprintw(altura - 1, 1,
    "E<texto> entra  Z limpa  D<n> velocidade  1 passo  C continua  P para  R reinicia  F fim  PgUp/PgDn rola");

  refresh();
}