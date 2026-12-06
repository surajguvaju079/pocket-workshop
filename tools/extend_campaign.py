"""Append 100 reproducible puzzles without changing any of the first 100 stages."""
import copy
import json
import random
from pathlib import Path
from expand_campaign import route, stage
from harden_campaign import harden_levels

ROOT = Path(__file__).resolve().parents[1]
CHAPTERS = [
    ('Precision Workshop', 'saw', 'Longer routes. Plan every turn and machine entrance.', 'Craft worktable'),
    ('Bookbinders Alley', 'repairs', 'Weave two recipes through a shared workshop.', 'Reading bookcase'),
    ('Clocktower Square', 'calendar', 'Precise entrances and ordered checks reward careful thinking.', 'Pendulum clock'),
    ('Market Lane', 'town', 'Three materials, three benches. Keep every delivery separate.', 'Market bench'),
    ('Glasshouse Gardens', 'flower', 'Grow to four and five colour pairs. Match A–E to a–e.', 'Garden glasshouse'),
]
NAMES = ['First delivery', 'Turning point', 'Corner craft', 'Neat passage', 'Careful crossing',
         'Hidden bend', 'Workshop rhythm', 'Close quarters', 'Ordered steps', 'Halfway home',
         'Double back', 'Fine finish', 'Narrow passage', 'Quiet precision', 'The long way',
         'Final touches', 'Clever connection', 'Perfect timing', 'Master craft', 'Grand restoration']

def extend_levels(original, include_large=True):
    assert len(original) >= 100
    levels = copy.deepcopy(original[:100])
    rng = random.Random(20261205)
    for offset in range(100):
        chapter, rank = divmod(offset, 20)
        if chapter == 4:
            from multi_pair_campaign import make_stage
            levels.append(make_stage(101+offset))
            continue
        lanes = 1 if chapter == 0 else 2 if chapter < 3 else 3
        lengths = ([12 + rank // 3] if lanes == 1 else
                   [9 + rank // 6, 8 + rank // 7] if lanes == 2 else
                   [7 + rank // 10, 7 + rank // 10, 7 + rank // 10 + (chapter == 4)])
        for _ in range(200):
            paths, occupied = [], set()
            for length in lengths:
                path = route(rng, length, frozenset(occupied))
                if path is None:
                    break
                paths.append(path)
                occupied.update(path)
            if len(paths) == lanes:
                break
        else:
            raise RuntimeError(f'Cannot generate stage {101+offset}')
        recipes = [['cut', 'paint', 'polish'], ['paint', 'cut', 'polish'], ['polish', 'paint']][:lanes]
        if lanes == 3 and rank < 5:
            recipes = [['cut'], ['polish'], ['paint']]
        level = stage(101+offset, paths, recipes, NAMES[rank], min(5, 3 + rank//8), rng)
        level['district'] = 5 + chapter
        harden_levels([level])
        levels.append(level)
    assert levels[:100] == original[:100]
    assert len({json.dumps(l['fixed'], sort_keys=True) for l in levels}) == 200
    if include_large:
        from large_campaign import extend_large
        levels = extend_large(levels)
    return levels

def main():
    path = ROOT/'data/levels.json'
    original = json.loads(path.read_text())
    levels = extend_levels(original)
    path.write_text(json.dumps(levels, indent=2)+'\n')
    districts_path = ROOT/'data/districts.json'
    districts = json.loads(districts_path.read_text())[:5]
    districts += [dict(zip(('name', 'icon', 'description', 'project'), chapter)) for chapter in CHAPTERS]
    from large_campaign import CHAPTERS as LARGE_CHAPTERS
    districts += [dict(zip(('name', 'icon', 'description', 'project'), chapter)) for chapter in LARGE_CHAPTERS]
    districts_path.write_text(json.dumps(districts, indent=2)+'\n')
    print('300 stages, 15 districts; the first 100 stages are unchanged.')

if __name__ == '__main__':
    main()
