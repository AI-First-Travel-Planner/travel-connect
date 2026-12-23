import test from 'node:test'
import assert from 'node:assert/strict'
import {board,ids} from './board.mjs'

test('review theo mục và theo dòng, giữ kết luận mới nhất',()=>{
  const a=board({journals:[{text:'## Task-review TASK-030\n- Lần 1: BLOCKED\n- Task-review TASK-030 lần 2 (22/12): PASS.\n- TASK-045 **BLOCKED** (trùng TASK-029) · TASK-046 **NEEDS-FIX**'}]})
  assert.deepEqual(a.map(x=>[x.id,x.review]),[['TASK-030','PASS'],['TASK-045','BLOCKED'],['TASK-046','NEEDS-FIX']])
})
test('PR spec không hoàn tất app, merge app thắng worktree cũ',()=>{
  const a=board({trees:[{branch:'app/feat/task-020'}],merged:'2026-12-22\tfeat(TASK-020): điểm đến',prs:[{spec:true,title:'(app) TASK-028 → TASK-044',state:'OPEN'}]})
  assert.equal(a[0].stage,7)
  assert.equal(a.at(-1).stage,2)
  assert.equal(a.length,18)
  assert.deepEqual(ids('app/fix/bug-009-011'),['BUG-009','BUG-010','BUG-011'])
})
test('phiên cũ hết hạn và phiên song song',()=>{
  const signals=[1,2,3].map(i=>({id:'TASK-032',at:i===1?1:Date.now(),stage:4,tool:'tool'+i}))
  let [c]=board({signals})
  assert.equal(c.sessions.filter(s=>s.live).length,2)
  assert.equal(c.stage,4)
  assert.equal(board({signals:signals.slice(0,1)})[0].sessions[0].live,false)
})
test('blocker chỉ gắn theo cột Chặn',()=>{
  const a=board({blockers:'| B-07 | DEC | 22/12 | cần TASK-012 | TASK-015, TASK-013 | Sang | Mở |'})
  assert.deepEqual(a.map(c=>c.id),['TASK-013','TASK-015'])
  assert.equal(a[0].blocks.length,1)
})
test('phiếu chưa có commit, worktree nháp và commit test cũ',()=>{
  const cards=board({files:[{name:'BUG-008.md',text:'fix(BUG-008):'}],
    trees:[{branch:'app/feat/task-021',draft:true}],
    commits:'2026-12-22\tfix(BUG-017): xử lý\n2026-12-21\ttest(BUG-017): tái hiện'})
  assert.deepEqual(cards.map(c=>c.stage),[1,3,1])
})
test('PR app mở lại sau lần merge trước',()=>{
  const [c]=board({prs:['OPEN','MERGED'].map((state,i)=>({state,title:'TASK-021',updatedAt:'2026-12-'+(22-i)}))})
  assert.equal(c.stage,6)
})
test('kết quả kiểm thử và review bug giữ nguyên bằng chứng',()=>{
  const [c]=board({files:[{name:'BUG-017.md',text:'- flutter test: 5/5 xanh\n- Review lần 1: REQUEST CHANGES'}]})
  assert.equal(c.notes.length,2)
  assert.equal(c.stage,5)
})
