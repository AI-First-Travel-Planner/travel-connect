import test from 'node:test'
import assert from 'node:assert/strict'
import {enrich} from './insights.mjs'

function fixture(rows,changes={},extra=[]){
  const cards=rows.map(([id,,fields])=>({id,stage:2,review:'PASS',...fields}))
  const files=rows.map(([id,header])=>({name:id+'.md',text:header+'\n## 12. Files to Create/Modify\n- `lib/a.dart` — tạo mới\n\nGhi chú `test/unrelated.dart`'}))
  enrich(cards,{files:[...files,...extra],changes})
  return cards
}
test('chain and blocks go forward only, file-only references are not dependencies',()=>{
  const [a,b,c]=fixture([
    ['TASK-020','**Chain**: CH-020 TASK-020 → TASK-025 → TASK-026\n**Dependencies**: TASK-025, TASK-026 (blocks) — hai phiếu sau cần dữ liệu',{stage:7}],
    ['TASK-025','**Dependencies**: TASK-020 (blocks) · TASK-026 (file) — dùng chung'],
    ['TASK-026','**Dependencies**: TASK-025 (blocks) · TASK-020 (blocks, qua TASK-025)']
  ])
  assert.deepEqual(a.deps,[])
  assert.equal(b.ready,true)
  assert.equal(c.ready,false)
  assert.deepEqual(c.deps,['TASK-020','TASK-025'])
  assert.deepEqual(a.dependents,['TASK-025','TASK-026'])
  assert.deepEqual(b.planned,['lib/a.dart'])
})
test('master plan, missing dependency, cycle, no pass and unanswered decisions',()=>{
  const [a,b,c,d,e]=fixture([
    ['TASK-001','**Dependencies**: TASK-002 (blocks)'],
    ['TASK-002','**Dependencies**: TASK-001 (blocks)'],
    ['TASK-003','**Chain**: none'],
    ['TASK-004','',{review:undefined}],
    ['TASK-005','',{blocks:['B-01'],decision:'Chờ xác nhận'}]
  ],{},[{name:'_MASTER-PLAN.md',text:'| TASK-003 | Màn | 006, 007 (blocks) · 008 (file) |'}])
  assert.ok([a,b].every(x=>x.reasons.some(r=>/vòng/i.test(r))))
  assert.deepEqual(c.deps,['TASK-006','TASK-007'])
  assert.match(c.reasons.join(' '),/TASK-006/)
  assert.ok([c,d,e].every(x=>!x.ready))
  assert.deepEqual(e.questions,['B-01','Chờ xác nhận'])
})
test('current file changes and live work block unsafe parallel starts, dormant overlap only warns',()=>{
  const [a,b,c]=fixture([
    ['TASK-001','',{stage:3,sessions:[{live:true}]}],
    ['TASK-002',''],
    ['TASK-003','',{review:'BLOCKED',reviewNote:'Thiếu hợp đồng'}]
  ],{'TASK-001':['test/x.dart'],'TASK-002':['test/x.dart']})
  assert.deepEqual(b.conflicts.find(x=>x.id===a.id),{id:'TASK-001',active:true,files:['lib/a.dart','test/x.dart']})
  assert.equal(b.ready,false)
  assert.deepEqual(c.questions,['Thiếu hợp đồng'])
})
test('no spec evidence never qualifies',()=>{
  const c={id:'TASK-999',review:'PASS',stage:2}
  enrich([c],{})
  assert.equal(c.ready,false)
})
