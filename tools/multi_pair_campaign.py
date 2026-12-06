"""Author the final workshop with four, then five independently solved colour pairs."""
import copy
import json
import random
from pathlib import Path
from expand_campaign import route, stage, direction, key
from harden_campaign import harden_levels

ROOT = Path(__file__).resolve().parents[1]

def make_stage(ident):
    rng = random.Random(20261206 + ident)
    rank = ident - 181
    lanes = 4 if rank < 10 else 5
    # Split a bent walk into disjoint short routes. Endpoints can be inside the board.
    for attempt in range(500):
        lengths = ([6, 6, 7, 7] if lanes == 4 else [5, 5, 6, 6, 6])[:]
        rng.shuffle(lengths)
        total = sum(lengths) + lanes - 1
        walk = route(rng, total)
        if walk is None:
            continue
        paths, cursor = [], 0
        for length in lengths:
            paths.append(walk[cursor:cursor+length])
            cursor += length + 1
        bends = [sum(direction(p[i-1],p[i]) != direction(p[i],p[i+1]) for i in range(1,len(p)-1)) for p in paths]
        if all(n >= 1 for n in bends):
            break
    else:
        raise RuntimeError(f'Cannot pack {lanes} pairs for stage {ident}')
    # Introduce extra pairs gently, then bring back processing steps on selected routes.
    recipes = [[] for _ in range(lanes)]
    local = rank % 10
    if local >= 3:
        for lane in range(lanes):
            if lane % 2 == local % 2:
                recipes[lane] = [['cut'], ['polish'], ['paint']][(lane+rank)%3]
    title = ('Four colours' if lanes == 4 else 'Five colours') + ' · ' + ['First links','Around the blocks','Close connections','Workshop paths','Gentle twists','Hidden corners','Shared space','Careful crossings','Master links','Garden celebration'][local]
    level = stage(ident, paths, recipes, title, 4 if local < 5 else 5, rng)
    level['district'] = 9
    for delivery in level['deliveries']:
        delivery['checkpoints'] = []  # Add clues only when uniqueness needs them.
    occupied = {cell for path in paths for cell in path}
    available = [(x,y) for y in range(6) for x in range(6) if (x,y) not in occupied]
    rng.shuffle(available)
    for cell in available[:2]:
        level['fixed'][key(cell)] = {'kind':'obstacle'}
    harden_levels([level])
    return level

def main():
    path = ROOT/'data/levels.json'
    original = json.loads(path.read_text())
    levels = copy.deepcopy(original[:180]) + [make_stage(i) for i in range(181,201)]
    assert levels[:180] == original[:180]
    assert len({json.dumps(l['fixed'],sort_keys=True) for l in levels}) == 200
    levels += copy.deepcopy(original[200:])  # Preserve the larger-grid expansion.
    path.write_text(json.dumps(levels,indent=2)+'\n')
    print('Stages 1–180 unchanged; 181–190 have four pairs and 191–200 have five.')

if __name__ == '__main__':
    main()
