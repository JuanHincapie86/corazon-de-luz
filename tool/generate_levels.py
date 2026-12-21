#!/usr/bin/env python3
"""Genera los tableros de «Corazón de Luz» a partir de árboles de luz verificables.

Cada nivel nace de un árbol conexo:
  * la raíz es el sol (grado 1);
  * las hojas son faroles;
  * los nodos internos son conductos (recto, codo o T).

Las rotaciones iniciales nunca coinciden con la solución de referencia y el
script comprueba, con la misma lógica de propagación del juego, que el tablero
inicial no esté resuelto. El nivel 1 (tutorial 3×3) está diseñado a mano; el
resto se genera de forma determinista a partir de las semillas de SPECS.

Uso:
  python tool/generate_levels.py --out tool/levels_generated.txt
  python tool/assemble_blueprints.py
  # El resultado queda en lib/features/game/data/level_blueprints.dart
"""
from __future__ import annotations

import argparse
import random
from dataclasses import dataclass, field

# Orden de direcciones: Norte, Este, Sur, Oeste (horario).
DIRS = [(-1, 0), (0, 1), (1, 0), (0, -1)]
BIT = [1 << d for d in range(4)]
BASE_PORTS = {
    "S": BIT[0],
    "B": BIT[0],
    "I": BIT[0] | BIT[2],
    "L": BIT[0] | BIT[1],
    "T": BIT[0] | BIT[1] | BIT[2],
}
ROTATABLE = {"I", "L", "T"}

HEART = [
    "..##.##..",
    ".#######.",
    "#########",
    "#########",
    "#########",
    ".#######.",
    "..#####..",
    "...###...",
    "....#....",
]

# El tutorial es el único nivel diseñado a mano: un tablero 3×3 compacto que
# cabe entero en la primera pantalla y presenta fuente, recto, codo, tee y dos
# faroles en tres giros. El resto de niveles se generan con el algoritmo.
TUTORIAL_INITIAL = [
    "S1 I0 L1",
    ". B1 T1",
    ". . B0",
]
TUTORIAL_SOLUTION = [
    "S1 I1 L2",
    ". B1 T2",
    ". . B0",
]


@dataclass(frozen=True)
class LevelSpec:
    id: int
    chapter: int
    title: str
    width: int
    height: int
    shape: str
    cut: int
    cells: int
    branches: int
    two_prob: float
    main_ratio: float
    seed: int
    note: str = ""


SPECS: list[LevelSpec] = [
    # ── Capítulo I · Amanecer en el Valle ────────────────────────────────
    LevelSpec(1, 0, "Primer destello", 4, 4, "full", 0, 6, 1, 0.0, 0.84, 11, "Tutorial"),
    LevelSpec(2, 0, "Brisa del valle", 4, 4, "full", 0, 8, 1, 0.0, 0.82, 23),
    LevelSpec(3, 0, "Cañaveral", 4, 4, "full", 0, 10, 2, 0.0, 0.78, 37),
    LevelSpec(4, 0, "Cerros azules", 5, 4, "full", 0, 12, 2, 0.2, 0.78, 41),
    LevelSpec(5, 0, "Guadua y sol", 5, 5, "full", 0, 14, 2, 0.25, 0.78, 53),
    LevelSpec(6, 0, "Primer sol", 5, 5, "full", 0, 16, 3, 0.25, 0.76, 67),
    # ── Capítulo II · El río de las luces ────────────────────────────────
    LevelSpec(7, 1, "El río Tuluá", 5, 5, "octagon", 1, 18, 3, 0.35, 0.75, 71),
    LevelSpec(8, 1, "Puente de la unión", 6, 5, "octagon", 1, 20, 3, 0.38, 0.75, 83),
    LevelSpec(9, 1, "Malecón del río", 6, 5, "octagon", 1, 22, 3, 0.4, 0.75, 97),
    LevelSpec(10, 1, "Palmas del parque", 6, 6, "octagon", 2, 21, 3, 0.42, 0.76, 101),
    LevelSpec(11, 1, "Parque Boyacá", 6, 6, "octagon", 1, 25, 4, 0.45, 0.74, 113),
    LevelSpec(12, 1, "Noche de faroles", 6, 6, "full", 0, 27, 4, 0.45, 0.74, 127),
    # ── Capítulo III · Feria y memoria ───────────────────────────────────
    LevelSpec(13, 2, "Plaza del mecato", 6, 6, "octagon", 2, 24, 3, 0.5, 0.76, 131),
    LevelSpec(14, 2, "Manjar blanco", 7, 6, "octagon", 2, 27, 4, 0.5, 0.74, 149),
    LevelSpec(15, 2, "Chuleta valluna", 7, 6, "octagon", 1, 29, 4, 0.5, 0.74, 157),
    LevelSpec(16, 2, "Parque de la guadua", 7, 7, "octagon", 2, 30, 4, 0.52, 0.74, 173),
    LevelSpec(17, 2, "Coliseo de ferias", 7, 7, "octagon", 3, 21, 3, 0.55, 0.75, 181),
    LevelSpec(18, 2, "Casa de la cultura", 7, 7, "octagon", 2, 34, 5, 0.55, 0.72, 191),
    # ── Capítulo IV · Corazón del Valle ──────────────────────────────────
    LevelSpec(19, 3, "Corazón latiendo", 7, 7, "octagon", 2, 35, 4, 0.58, 0.74, 211),
    LevelSpec(20, 3, "Cafetal y cacao", 7, 8, "octagon", 2, 38, 5, 0.6, 0.72, 223),
    LevelSpec(21, 3, "Feria de Tuluá", 8, 8, "octagon", 2, 40, 5, 0.6, 0.72, 227),
    LevelSpec(22, 3, "La Villa de Céspedes", 8, 8, "octagon", 2, 44, 5, 0.62, 0.72, 239),
    LevelSpec(23, 3, "Unión, trabajo y paz", 8, 8, "octagon", 2, 47, 6, 0.62, 0.7, 251),
    LevelSpec(24, 3, "Corazón del Valle", 9, 9, "heart", 0, 50, 6, 0.58, 0.72, 263, "Final"),
]


def allowed_cells(spec: LevelSpec) -> set[tuple[int, int]]:
    w, h = spec.width, spec.height
    if spec.shape == "heart":
        return {
            (r, c)
            for r, row in enumerate(HEART)
            for c, ch in enumerate(row)
            if ch == "#"
        }
    cells = set()
    for r in range(h):
        for c in range(w):
            if spec.shape == "full":
                cells.add((r, c))
                continue
            if spec.shape == "octagon":
                cut = spec.cut
                if (
                    r + c >= cut
                    and r + (w - 1 - c) >= cut
                    and (h - 1 - r) + c >= cut
                    and (h - 1 - r) + (w - 1 - c) >= cut
                ):
                    cells.add((r, c))
    return cells


def neighbours(cell: tuple[int, int]):
    r, c = cell
    for d, (dr, dc) in enumerate(DIRS):
        yield (r + dr, c + dc), d


def rotate_mask(mask: int, steps: int) -> int:
    out = 0
    for d in range(4):
        if mask & BIT[d]:
            out |= BIT[(d + steps) % 4]
    return out


def rotation_for_ports(ports: int, base: int) -> int:
    for k in range(4):
        if rotate_mask(base, k) == ports:
            return k
    raise ValueError("ports incompatible with tile base")


def initial_is_solved(tiles: dict[tuple[int, int], tuple[str, int]], source) -> bool:
    """Propagación BFS idéntica a la del dominio Dart."""
    all_bulbs = [p for p, (t, _) in tiles.items() if t == "B"]
    if not all_bulbs:
        return False
    queue = [source]
    seen = {source}
    while queue:
        cell = queue.pop()
        kind, rot = tiles[cell]
        ports = rotate_mask(BASE_PORTS[kind], rot)
        for nb, d in neighbours(cell):
            if not ports & BIT[d]:
                continue
            if nb not in tiles or nb in seen:
                continue
            other_kind, other_rot = tiles[nb]
            other_ports = rotate_mask(BASE_PORTS[other_kind], other_rot)
            if other_ports & BIT[(d + 2) % 4]:
                seen.add(nb)
                queue.append(nb)
    return all(b in seen for b in all_bulbs)


def find_simple_path(
    start: tuple[int, int],
    length: int,
    allowed: set[tuple[int, int]],
    rng: random.Random,
    node_limit: int = 120_000,
):
    """Camino simple aleatorio de longitud exacta mediante DFS con poda."""
    path = [start]
    visited = {start}
    nodes = 0

    def dfs():
        nonlocal nodes
        nodes += 1
        if nodes > node_limit:
            return None
        if len(path) == length:
            return list(path)
        candidates = []
        for (r, c), _ in neighbours(path[-1]):
            if (r, c) in allowed and (r, c) not in visited:
                candidates.append((r, c))
        rng.shuffle(candidates)
        for nb in candidates:
            visited.add(nb)
            path.append(nb)
            result = dfs()
            if result is not None:
                return result
            path.pop()
            visited.remove(nb)
        return None

    return dfs()


def attach_branches(path, branch_cells, branch_count, allowed, rng):
    """Injerta ramas adaptativas en nodos internos del camino principal.

    Cada rama consume las celdas libres que pueda (hasta completar el cupo) y
    termina siempre en una hoja-farol. Se permite una rama extra para absorber
    huecos que de otro modo quedarían aislados en formas con esquinas.
    """
    occupied = set(path)
    edges: list[tuple[tuple[int, int], tuple[int, int]]] = []
    used_roots: set[tuple[int, int]] = set()
    remaining = branch_cells
    used_branches = 0
    max_branches = branch_count + 1

    while remaining > 0 and used_branches < max_branches:
        pending_min = max(0, branch_count - used_branches - 1)
        max_length = remaining - pending_min
        if max_length <= 0:
            break
        attached = False
        for _ in range(80):
            roots = [p for p in path[1:-1] if p not in used_roots]
            rng.shuffle(roots)
            found = None
            for root in roots:
                starts = [
                    (r, c)
                    for (r, c), _ in neighbours(root)
                    if (r, c) in allowed and (r, c) not in occupied
                ]
                rng.shuffle(starts)
                for nb in starts:
                    for length in range(max_length, 0, -1):
                        branch = find_simple_path(
                            nb, length, allowed - occupied, rng, 5_000
                        )
                        if branch is not None:
                            found = (root, branch)
                            break
                    if found:
                        break
                if found:
                    break
            if found:
                root, branch = found
                prev = root
                for cell in branch:
                    edges.append((prev, cell))
                    prev = cell
                occupied.update(branch)
                used_roots.add(root)
                remaining -= len(branch)
                used_branches += 1
                attached = True
                break
        if not attached:
            break
    return edges


def render_tile(kind: str, rotation: int) -> str:
    return "." if kind == "." else f"{kind}{rotation}"


def build_candidate(spec: LevelSpec, rng: random.Random):
    allowed = allowed_cells(spec)
    if spec.cells > len(allowed):
        raise ValueError(f"Nivel {spec.id}: pide {spec.cells} celdas y la forma solo tiene {len(allowed)}")

    main_len = round(spec.cells * spec.main_ratio)
    branch_cells = spec.cells - main_len
    if branch_cells < spec.branches:
        main_len -= spec.branches - branch_cells
        branch_cells = spec.branches
    if main_len < spec.branches + 2:
        raise ValueError(f"Nivel {spec.id}: demasiadas ramas para tan pocas celdas")
    boundary = [
        (r, c)
        for (r, c) in sorted(allowed)
        if sum(1 for (nr, nc), _ in neighbours((r, c)) if (nr, nc) in allowed) < 4
    ]
    starts = boundary or sorted(allowed)

    for _ in range(600):
        source = rng.choice(starts)
        main = find_simple_path(source, main_len, allowed, rng)
        if main is None:
            continue
        edges = attach_branches(main, branch_cells, spec.branches, allowed, rng)

        adjacency: dict[tuple[int, int], set[tuple[int, int]]] = {}
        for a, b in [(main[i], main[i + 1]) for i in range(len(main) - 1)] + edges:
            adjacency.setdefault(a, set()).add(b)
            adjacency.setdefault(b, set()).add(a)
        tree_cells = set(adjacency)
        # Toleramos un par de huecos si la forma tiene esquinas imposibles de
        # rellenar con ramas simples; el nivel sigue teniendo la misma esencia.
        if len(tree_cells) < spec.cells - 2 or len(tree_cells) > spec.cells:
            continue

        solution: dict[tuple[int, int], tuple[str, int]] = {}
        ok = True
        for cell, adjs in adjacency.items():
            degree = len(adjs)
            ports = 0
            for nb in adjs:
                dr, dc = nb[0] - cell[0], nb[1] - cell[1]
                ports |= BIT[DIRS.index((dr, dc))]
            if cell == source:
                if degree != 1:
                    ok = False
                    break
                solution[cell] = ("S", rotation_for_ports(ports, BASE_PORTS["S"]))
            elif degree == 1:
                solution[cell] = ("B", rotation_for_ports(ports, BASE_PORTS["B"]))
            elif degree == 2:
                if ports in (BIT[0] | BIT[2], BIT[1] | BIT[3]):
                    kind = "I"
                else:
                    kind = "L"
                solution[cell] = (kind, rotation_for_ports(ports, BASE_PORTS[kind]))
            elif degree == 3:
                solution[cell] = ("T", rotation_for_ports(ports, BASE_PORTS["T"]))
            else:
                ok = False
                break
        if not ok:
            continue

        movables = [c for c in sorted(solution) if solution[c][0] in ROTATABLE]
        if not movables:
            continue

        initial: dict[tuple[int, int], tuple[str, int]] = {}
        twos = 0
        par = 0
        for cell in sorted(solution):
            kind, sol_rot = solution[cell]
            if kind not in ROTATABLE:
                initial[cell] = (kind, sol_rot)
                continue
            if kind == "I":
                delta = 1
            else:
                delta = 2 if rng.random() < spec.two_prob else 1
            if delta == 2:
                twos += 1
            par += delta
            # Restamos delta a la solución: así el jugador llega a ella con
            # exactamente `delta` giros horarios (1 o 2), que es lo que suma
            # `par`.
            initial[cell] = (kind, (sol_rot - delta) % 4)

        expected_twos = spec.two_prob * len(movables)
        if abs(twos - expected_twos) > 1.25 and spec.two_prob < 0.95:
            continue
        if initial_is_solved(initial, source):
            continue

        return {
            "source": source,
            "main": main,
            "edges": edges,
            "solution": solution,
            "initial": initial,
            "par": par,
            "twos": twos,
            "movables": len(movables),
            "bulbs": sum(1 for k, _ in solution.values() if k == "B"),
            "tees": sum(1 for k, _ in solution.values() if k == "T"),
            "allowed": len(allowed),
        }
    return None


def to_blueprint(spec: LevelSpec, data) -> dict:
    rows_initial = []
    rows_solution = []
    for r in range(spec.height):
        row_i = []
        row_s = []
        for c in range(spec.width):
            cell = (r, c)
            if cell in data["initial"]:
                kind, rot = data["initial"][cell]
                row_i.append(render_tile(kind, rot))
                kind_s, rot_s = data["solution"][cell]
                row_s.append(render_tile(kind_s, rot_s))
            else:
                row_i.append(".")
                row_s.append(".")
        rows_initial.append(" ".join(row_i))
        rows_solution.append(" ".join(row_s))
    return {
        "id": spec.id,
        "chapter": spec.chapter,
        "title": spec.title,
        "note": spec.note,
        "width": spec.width,
        "height": spec.height,
        "par": data["par"],
        "initial": rows_initial,
        "solution": rows_solution,
        "stats": data,
        "spec": spec,
    }


def dart_string_list(rows: list[str], indent: str = "      ") -> str:
    return "\n".join(f"{indent}'{row}'," for row in rows)


def format_dart(levels: list[dict]) -> str:
    chunks = []
    for lv in levels:
        s = lv["stats"]
        spec = lv["spec"]
        note = f" // {lv['note']}" if lv["note"] else ""
        chunks.append(
            "  LevelBlueprint(\n"
            f"    id: {lv['id']},\n"
            f"    chapter: {lv['chapter']},\n"
            f"    title: '{lv['title']}',{note}\n"
            f"    width: {lv['width']},\n"
            f"    height: {lv['height']},\n"
            f"    parMoves: {lv['par']},\n"
            "    initial: [\n"
            f"{dart_string_list(lv['initial'])}\n"
            "    ],\n"
            "    solution: [\n"
            f"{dart_string_list(lv['solution'])}\n"
            "    ],\n"
            "  ),"
        )
    return "\n".join(chunks)


def print_overview(levels: list[dict]) -> None:
    for lv in levels:
        s = lv["stats"]
        spec = lv["spec"]
        print(
            f"#{lv['id']:>2} {lv['title']:<24} {lv['width']}x{lv['height']} "
            f"celdas={s['movables'] + s['bulbs'] + 1:>2} conductos={s['movables']:>2} "
            f"faroles={s['bulbs']} T={s['tees']} par={lv['par']:>2} "
            f"dobles={s['twos']:>2} forma={spec.shape}/{spec.cut}"
        )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--only", type=int, nargs="*", help="Genera solo estos ids")
    parser.add_argument("--overview", action="store_true")
    parser.add_argument("--out", type=str, default="")
    args = parser.parse_args()

    levels = []
    for spec in SPECS:
        if args.only and spec.id not in args.only:
            continue
        if spec.id == 1:
            levels.append(
                {
                    "id": spec.id,
                    "chapter": spec.chapter,
                    "title": spec.title,
                    "note": spec.note,
                    "width": 3,
                    "height": 3,
                    "par": 3,
                    "initial": TUTORIAL_INITIAL,
                    "solution": TUTORIAL_SOLUTION,
                    "stats": {
                        "movables": 3,
                        "bulbs": 2,
                        "tees": 1,
                        "twos": 0,
                    },
                    "spec": spec,
                }
            )
            continue
        data = None
        # Distintas semillas derivadas hacen la búsqueda reproducible y robusta.
        for attempt in range(40):
            rng = random.Random(spec.seed * 1009 + attempt * 7919)
            data = build_candidate(spec, rng)
            if data is not None:
                break
        if data is None:
            raise SystemExit(f"No se pudo generar el nivel {spec.id} ({spec.title})")
        levels.append(to_blueprint(spec, data))

    print_overview(levels)
    if args.overview:
        for lv in levels:
            print(f"\n-- #{lv['id']} {lv['title']} ({lv['width']}x{lv['height']}) --")
            for line in lv["solution"]:
                print("   ", line.replace(" .", " ."))
    dart = format_dart(levels)
    if args.out:
        with open(args.out, "w", encoding="utf-8") as fh:
            fh.write(dart + "\n")
        print(f"\nEscrito {args.out} ({len(levels)} niveles)")
    elif not args.overview:
        print("\n" + dart)


if __name__ == "__main__":
    main()
