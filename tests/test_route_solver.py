import itertools
import random
import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from route_solver import route_solutions, SearchLimit

def brute_solutions(level):
    """Small-board oracle: enumerate every placement/direction, then simulate it."""
    size=level['size']; fixed=level['fixed']; budget=level['inventory']
    free=[f'{x},{y}' for y in range(size) for x in range(size) if f'{x},{y}' not in fixed]
    owners={cell:d['lane'] for d in level['deliveries'] for cell in d.get('checkpoints',[])}
    found=set(); steps=((0,-1),(1,0),(0,1),(-1,0))
    for cells in itertools.combinations(free,budget):
        for directions in itertools.product(range(4),repeat=budget):
            board=dict(zip(cells,directions)); used=set(); valid=True
            for delivery in level['deliveries']:
                cell=delivery['start']; seen=set(); recipe=[]; ci=0; incoming=-1; checks=delivery.get('checkpoints',[])
                while True:
                    if cell in seen: valid=False; break
                    seen.add(cell); tile=fixed.get(cell,{}); kind=tile.get('kind','belt')
                    if cell in owners:
                        if owners[cell]!=delivery['lane'] or ci>=len(checks) or cell!=checks[ci]: valid=False; break
                        ci+=1
                    if kind=='bench':
                        valid=tile['lane']==delivery['lane'] and recipe==delivery['recipe'] and ci==len(checks)
                        break
                    if kind=='obstacle' or kind=='source' and cell!=delivery['start']: valid=False; break
                    if kind in {'cut','polish','paint'}:
                        if tile.get('entry_dir',incoming)!=incoming: valid=False; break
                        recipe.append(kind)
                    if kind=='belt': used.add(cell)
                    direction=tile.get('dir',board.get(cell))
                    if direction is None: valid=False; break
                    x,y=map(int,cell.split(',')); dx,dy=steps[direction]; x+=dx; y+=dy
                    if not (0<=x<size and 0<=y<size): valid=False; break
                    cell=f'{x},{y}'; incoming=direction
                if not valid: break
            if valid and used==set(board): found.add(tuple(sorted(board.items())))
    return found

class RouteSolverTests(unittest.TestCase):
    def fixture(self):
        return {'id':0,'size':3,'inventory':2,'exact_inventory':True,'fixed':{'0,0':{'kind':'source','dir':1,'lane':0},'2,1':{'kind':'bench','lane':0}},'deliveries':[{'lane':0,'start':'0,0','recipe':[],'checkpoints':[]}]}
    def count(self,level):
        return len(route_solutions(level)[0])
    def test_multiple_and_zero(self):
        level=self.fixture()
        self.assertEqual(self.count(level),2)
        level['fixed']['1,0']={'kind':'obstacle'}
        self.assertEqual(self.count(level),0)
    def test_checkpoint_selects_route(self):
        level=self.fixture(); level['deliveries'][0]['checkpoints']=['1,1']
        self.assertEqual(self.count(level),1)
        self.assertEqual(route_solutions(level)[0][0],{'1,0':2,'1,1':1})
    def test_order_is_required(self):
        level=self.fixture(); level['deliveries'][0]['checkpoints']=['1,0','1,1']
        self.assertEqual(self.count(level),1)
        level['deliveries'][0]['checkpoints'].reverse()
        self.assertEqual(self.count(level),0)
    def test_machine_entrance(self):
        level=self.fixture(); level['inventory']=1; level['deliveries'][0]['recipe']=['cut']
        level['fixed']['1,1']={'kind':'cut','dir':1,'entry_dir':2}
        self.assertEqual(self.count(level),1)
        level['fixed']['1,1']['entry_dir']=1
        self.assertEqual(self.count(level),0)
    def test_two_materials_joint_budget(self):
        level=self.fixture(); level['fixed'].pop('2,1')
        level['fixed']['2,0']={'kind':'bench','lane':0}
        level['fixed']['0,2']={'kind':'source','dir':1,'lane':1}
        level['fixed']['2,2']={'kind':'bench','lane':1}
        level['deliveries'].append({'lane':1,'start':'0,2','recipe':[],'checkpoints':[]})
        self.assertEqual(self.count(level),1)
        level['inventory']=1
        self.assertEqual(self.count(level),0)
    def test_ignores_reference_solution(self):
        level=self.fixture(); level['solution']={'nonsense':99}
        self.assertEqual(self.count(level),2)
    def test_timeout_is_not_uniqueness(self):
        with self.assertRaises(SearchLimit): route_solutions(self.fixture(),node_limit=1)
    def test_exhaustive_placement_oracle(self):
        rng=random.Random(2201)
        fixtures=[self.fixture()]
        for _ in range(16):
            level=self.fixture(); level['inventory']=rng.randint(1,3)
            for cell in ['0,1','0,2','1,2','2,2']:
                if rng.random()<.3: level['fixed'][cell]={'kind':'obstacle'}
            if rng.random()<.5: level['deliveries'][0]['checkpoints']=['1,1']
            fixtures.append(level)
        machine=self.fixture(); machine['inventory']=1; machine['deliveries'][0]['recipe']=['cut']
        machine['fixed']['1,1']={'kind':'cut','dir':1,'entry_dir':2}; fixtures.append(machine)
        paired=self.fixture(); paired['fixed'].pop('2,1'); paired['fixed']['2,0']={'kind':'bench','lane':0}
        paired['fixed']['0,2']={'kind':'source','dir':1,'lane':1}; paired['fixed']['2,2']={'kind':'bench','lane':1}
        paired['deliveries'].append({'lane':1,'start':'0,2','recipe':[],'checkpoints':[]})
        paired['inventory']=4; fixtures.append(paired)
        for level in fixtures:
            with self.subTest(level=level):
                actual={tuple(sorted(board.items())) for board in route_solutions(level,limit=1000)[0]}
                self.assertEqual(actual,brute_solutions(level))
    def test_checkpoint_cannot_be_fixed_or_shared(self):
        level=self.fixture(); level['deliveries'][0]['checkpoints']=['0,0']
        with self.assertRaises(ValueError): route_solutions(level)

if __name__=='__main__': unittest.main()
