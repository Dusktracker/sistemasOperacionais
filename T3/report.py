#!/usr/bin/env python3
"""Rebuild and run the T3 workloads for every configuration in the report."""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import NoReturn


T3_DIR = Path(__file__).resolve().parent
REPO_DIR = T3_DIR.parent
MANCHA_DIR = REPO_DIR / "mancha-master-288f6bad318e970e154af9aa751a43cabe95e96f"
SIMULATOR_DIR = MANCHA_DIR / "simulador_completo"
LIMITS = (0, 50, 46, 44, 42, 40, 38, 36, 34, 32, 30, 28, 26, 24, 22, 20, 18, 16)


@dataclass(frozen=True)
class TestResult:
    limit: int
    faults: int
    replacements: int
    instructions: int
    completed: bool


def fail(message: str) -> "NoReturn":
    print(f"Erro: {message}", file=sys.stderr)
    raise SystemExit(1)


def run(command: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    try:
        return subprocess.run(
            command,
            cwd=cwd,
            check=True,
            text=True,
            encoding="utf-8",
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
    except FileNotFoundError as error:
        fail(f"comando nao encontrado: {command[0]} ({error})")
    except subprocess.CalledProcessError as error:
        if error.stdout:
            print(error.stdout, file=sys.stderr, end="")
        if error.stderr:
            print(error.stderr, file=sys.stderr, end="")
        fail(f"comando falhou ({error.returncode}): {' '.join(command)}")


def config_text(demand: int, policy: int, limit: int, aging: int) -> str:
    return (
        f"#define CARGA_DEMANDA {demand}\n"
        f"#define POLITICA {policy}\n"
        f"#define LIMITE_QUADROS {limit}\n"
        f"#define ENVELHECE_A_CADA {aging}\n"
        "#define ESCALONADOR 2\n"
        "#define QUANTUM 2\n"
    )


def parse_value(output: str, label: str) -> int:
    match = re.search(rf"^{re.escape(label)}(-?\d+)\s*$", output, re.MULTILINE)
    if match is None:
        fail(f"o relatorio da simulacao nao contem a metrica '{label}'")
    return int(match.group(1))


def compile_headless_runner(temp_dir: Path) -> Path:
    compiler = shutil.which("gcc")
    if compiler is None:
        fail("gcc nao encontrado; e necessario para compilar o runner headless")

    source_dir = SIMULATOR_DIR / "src"
    executable = temp_dir / "report_runner"
    sources = [
        T3_DIR / "report_runner.c",
        source_dir / "cpu.c",
        source_dir / "dispositivos.c",
        source_dir / "instrucao.c",
        source_dir / "objeto.c",
        source_dir / "memoria.c",
    ]
    run(
        [
            compiler,
            "-std=gnu11",
            "-O2",
            f"-I{source_dir}",
            "-o",
            str(executable),
            *(str(source) for source in sources),
        ],
        T3_DIR,
    )
    return executable


def build_workspace(workspace: Path) -> None:
    for source in T3_DIR.iterdir():
        if source.is_file() and source.suffix in {".c", ".h", ".asm"}:
            shutil.copy2(source, workspace / source.name)
    shutil.copy2(T3_DIR / "Makefile", workspace / "Makefile")

    (workspace / "config.h").write_text(
        config_text(demand=1, policy=1, limit=0, aging=1),
        encoding="utf-8",
    )
    make = shutil.which("make") or shutil.which("gmake")
    if make is None:
        fail("make nao encontrado")

    run(
        [
            make,
            "all",
            f"MANCHA={MANCHA_DIR}",
        ],
        workspace,
    )


def execute_test(
    workspace: Path,
    runner: Path,
    *,
    demand: int,
    policy: int,
    limit: int,
    aging: int,
) -> TestResult:
    (workspace / "config.h").write_text(
        config_text(demand, policy, limit, aging),
        encoding="utf-8",
    )
    run(
        [
            str(MANCHA_DIR / "compilador_c" / "bin" / "mcc"),
            "so.c",
            "-o",
            "so.asm",
        ],
        workspace,
    )
    run(
        [
            str(SIMULATOR_DIR / "bin" / "montador"),
            str(MANCHA_DIR / "bios_mancha" / "src" / "bios.asm"),
            "ponte.asm",
            "so.asm",
            "fim.asm",
            "-o",
            "so.mob",
        ],
        workspace,
    )

    completed = subprocess.run(
        [str(runner), str(workspace / "so.mob"), str(workspace / "disco.img")],
        cwd=workspace,
        check=False,
        text=True,
        encoding="utf-8",
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    output = completed.stdout
    if completed.returncode not in (0, 2):
        fail(f"runner falhou ({completed.returncode}): {completed.stderr.strip()}")

    if completed.stderr:
        print(completed.stderr, file=sys.stderr, end="")

    instructions_match = re.search(
        r"^\[SIMULADOR\] instrucoes executadas: (\d+)\s*$",
        output,
        re.MULTILINE,
    )
    if instructions_match is None:
        fail("o runner nao informou a quantidade de instrucoes executadas")

    created = parse_value(output, "processos criados: ")
    create_failures = parse_value(output, "memoria: criacoes falhas por falta de memoria: ")
    expected_access_violations = parse_value(output, "violacoes de pagina (excecao 1): ")
    killed_by_exception = parse_value(output, "processos mortos por excecao: ")
    process_returns = [
        int(value)
        for value in re.findall(r"^-- pid \d+: retorno=(-?\d+)", output, re.MULTILINE)
    ]
    process_records_finished = len(process_returns) == 10 and all(
        return_time >= 0 for return_time in process_returns
    )

    return TestResult(
        limit=63 if limit == 0 else limit,
        faults=parse_value(output, "memoria: faltas de pagina de codigo atendidas: "),
        replacements=parse_value(output, "memoria: substituicoes de quadro: "),
        instructions=int(instructions_match.group(1)),
        completed=(
            completed.returncode == 0
            and created == 10
            and create_failures == 0
            and expected_access_violations == 1
            and killed_by_exception == 2
            and process_records_finished
        ),
    )


def format_number(value: int) -> str:
    return f"{value:,}".replace(",", ".")


def print_table(section: str, title: str, rows: list[TestResult]) -> None:
    print(f"\n### {section}. Resultados — {title}\n")
    print("| Limite de quadros | Faltas | Substituições | Instruções | Concluiu? |")
    print("|---:|---:|---:|---:|:---:|")
    for result in rows:
        completion = "Sim" if result.completed else "Não ✗"
        print(
            f"| {result.limit} (sem limite) | {result.faults} | "
            f"{result.replacements} | {format_number(result.instructions)} | {completion} |"
            if result.limit == 63
            else f"| {result.limit} | {result.faults} | {result.replacements} | "
            f"{format_number(result.instructions)} | {completion} |"
        )


def main() -> int:
    if not MANCHA_DIR.is_dir():
        fail(f"diretorio do Mancha nao encontrado: {MANCHA_DIR}")

    with tempfile.TemporaryDirectory(prefix="t3-report-") as temporary:
        temporary_path = Path(temporary)
        workspace = temporary_path / "workspace"
        workspace.mkdir()
        runner = compile_headless_runner(temporary_path)
        build_workspace(workspace)

        reference = execute_test(
            workspace, runner, demand=0, policy=1, limit=0, aging=1
        )
        fifo: list[TestResult] = []
        lru1: list[TestResult] = []
        lru4: list[TestResult] = []

        for limit in LIMITS:
            fifo.append(
                execute_test(
                    workspace, runner, demand=1, policy=1, limit=limit, aging=1
                )
            )
            lru1.append(
                execute_test(
                    workspace, runner, demand=1, policy=2, limit=limit, aging=1
                )
            )
            lru4.append(
                execute_test(
                    workspace, runner, demand=1, policy=2, limit=limit, aging=4
                )
            )

        boundaries = {
            "FIFO": execute_test(
                workspace, runner, demand=1, policy=1, limit=17, aging=1
            ),
            "LRU(1)": execute_test(
                workspace, runner, demand=1, policy=2, limit=21, aging=1
            ),
            "LRU(4), limite 15": execute_test(
                workspace, runner, demand=1, policy=2, limit=15, aging=4
            ),
            "LRU(4), limite 14": execute_test(
                workspace, runner, demand=1, policy=2, limit=14, aging=4
            ),
        }

    print("## 6. Resultados\n")
    print("### 6.1. Referência: carga completa versus carga por demanda\n")
    print(
        f"A Parte I, com **carga completa**, executou a carga de referência em "
        f"**{format_number(reference.instructions)} instruções**."
    )
    print(
        f"Na Parte II, com **carga por demanda**, usando FIFO e o pool sem limite "
        f"artificial (63 quadros), foram registradas "
        f"**{fifo[0].faults} faltas**, **{fifo[0].replacements} substituições** e "
        f"**{format_number(fifo[0].instructions)} instruções**.\n"
    )
    increase = (fifo[0].instructions / reference.instructions - 1) * 100
    print(
        f"Isso representa aproximadamente **{increase:.2f}% a mais de instruções** "
        "em relação à referência de carga completa.\n"
    )
    print_table("6.2", "FIFO", fifo)
    print_table("6.3", "LRU(1)", lru1)
    print_table("6.4", "LRU(4)", lru4)

    print("\n### 6.5. Menor limite que concluiu a carga\n")
    print("| Política | Menor limite com conclusão | Resultado logo abaixo |")
    print("|---|---:|---|")
    lru4_minimum = (
        boundaries["LRU(4), limite 15"]
        if boundaries["LRU(4), limite 15"].completed
        else lru4[-1]
    )
    lru1_below = next(result for result in lru1 if result.limit == 20)
    for policy, passing, below in (
        ("FIFO", boundaries["FIFO"], fifo[-1]),
        ("LRU(1)", boundaries["LRU(1)"], lru1_below),
        ("LRU(4)", lru4_minimum, boundaries["LRU(4), limite 14"]),
    ):
        minimum = str(passing.limit) if passing.completed else "nao encontrado"
        below_status = "concluiu" if below.completed else "não concluiu"
        print(f"| {policy} | **{minimum} quadros** | {below.limit} quadros: {below_status} |")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
