import test from 'node:test'
import assert from 'node:assert/strict'
import {mkdtemp,rm} from 'node:fs/promises'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {Mission,spending,activity,verifyFlutter} from './mission.mjs'

async function setup(t){
 const store=await mkdtemp(join(tmpdir(),'tc-mission-'))
 t.after(()=>rm(store,{recursive:true,force:true}))
 const cards=[1,2,3].map(n=>({id:'TASK-00'+n,stage:2,title:'Việc '+n,revision:'v1',ready:true,
   conflicts:[],deps:[],blocks:[],planned:['lib/'+n+'.dart'],sessions:[],answers:[],review:'PASS',
   actions:{start:{scope:'v1',path:join(store,'app'+n),reason:''},fix:{reason:''},review:{reason:''}}}))
 const calls=[]
 const controls={jobs:new Map(),runners:{Codex:'demo'},async act(c,b,ctx){
   const s={id:c.id,action:b.action,managed:true,path:c.actions.start.path,branch:'app/kanban/'+c.id.toLowerCase(),key:'k'+calls.length,at:Date.now(),live:true}
   calls.push({...b,ctx})
   c.sessions.unshift(s)
   return s.key
 }}
 const m=new Mission({store,controls,verify:async()=>({ok:true,note:'đạt'})})
 await m.init()
 const input={action:'launch',ids:cards.map(c=>c.id),runner:'Codex',parallel:2,maxFix:1,goal:'thử',scopes:Object.fromEntries(cards.map(c=>[c.id,'v1']))}
 return {m,cards,calls,input,store,controls}
}
function finish(c,verdict){
 Object.assign(c.sessions[0],{stop:true,live:false,verdict})
 c.stage=3
}
test('song song hữu hạn, tránh trùng file và ngừng cấp lượt sau khi dừng',async t=>{
 const {m,cards,calls,input}=await setup(t)
 cards[1].conflicts=[{id:cards[0].id,active:false}]
 await m.command(input,cards)
 await m.tick(cards)
 assert.deepEqual(calls.map(x=>x.id),['TASK-001','TASK-003'])
 await m.command({action:'hold',id:m.plans[0].id},cards)
 finish(cards[0],'PASS')
 await m.tick(cards)
 assert.equal(calls.length,2)
})
test('không khởi động lại sau restart và từ chối scope cũ',async t=>{
 const {m,cards,input,store,controls}=await setup(t)
 await assert.rejects(m.command({...input,scopes:{}},cards))
 await m.command(input,cards)
 const fresh=new Mission({store,controls})
 await fresh.init()
 assert.equal(fresh.plans[0].state,'paused')
})
test('test thật trước review và sửa không quá giới hạn',async t=>{
 const {m,cards,calls,input}=await setup(t)
 await m.command({...input,ids:[cards[0].id]},cards)
 const cycle=async()=>{for(let i=0;i<4;i++)await m.tick(cards)}
 await cycle()
 finish(cards[0],'PASS')
 await cycle()
 finish(cards[0],'REQUEST CHANGES')
 await cycle()
 finish(cards[0],'PASS')
 await cycle()
 finish(cards[0],'REQUEST CHANGES')
 await cycle()
 assert.deepEqual(calls.map(x=>x.action),['start','review','fix','review'])
 assert.equal(m.plans[0].items[0].state,'hold')
})
const settle=()=>new Promise(r=>setImmediate(r))
test('huỷ hoặc đổi phiếu giải phóng mục đang chạy và slot kiểm thử',async t=>{
 const {m,cards,input}=await setup(t)
 m.verify=()=>new Promise(()=>{})
 await m.command({...input,ids:[cards[0].id,cards[1].id]},cards)
 await m.tick(cards)
 finish(cards[0],'PASS')
 Object.assign(cards[1].sessions[0],{stop:true,live:false,verdict:'PASS'});cards[1].stage=3
 await m.tick(cards)
 assert.equal(m.tests.size,2)
 cards[1].revision='v2'
 await m.tick(cards)
 assert.equal(m.tests.size,1)
 await m.command({action:'cancel',id:m.plans[0].id},cards)
 assert.equal(m.tests.size,0)
 assert.ok(m.plans[0].items.every(i=>i.state!=='running'))
})
test('lượt sửa nhận đúng lỗi kiểm thử dù phải chờ',async t=>{
 const {m,cards,calls,input}=await setup(t)
 m.verify=async()=>({ok:false,note:'flutter test không đạt · test/a_test.dart'})
 await m.command({...input,ids:[cards[0].id]},cards)
 await m.tick(cards)
 finish(cards[0],'PASS')
 await m.tick(cards)
 await settle()
 cards[0].conflicts=[{id:'TASK-009',active:true}]
 await m.tick(cards)
 await m.tick(cards)
 assert.equal(calls.length,1)
 cards[0].conflicts=[]
 await m.tick(cards)
 assert.equal(calls.at(-1).action,'fix')
 assert.match(calls.at(-1).ctx.feedback,/test\/a_test.dart/)
})
test('hỏi AI một lượt, tính vào ngân sách ngày',async t=>{
 const {m,cards}=await setup(t)
 await m.command({action:'limits',limits:{day:1,task:0,tool:0,strict:false}},cards)
 m.data(cards,[])
 const done=m.startAsk()
 assert.throws(()=>m.startAsk(),/câu hỏi khác/)
 await done(0.6)
 m.data(cards,[])
 await (m.startAsk())(0.5)
 m.data(cards,[])
 assert.equal(m.spend.find(r=>r.scope==='day').usd,1.1)
 assert.throws(()=>m.startAsk(),/hết ngân sách/)
 await m.command({action:'limits',limits:{day:5,task:0,tool:0,strict:true}},cards)
 await (m.startAsk())(undefined)
 m.data(cards,[])
 assert.equal(m.spend.find(r=>r.scope==='day').unknown,0,'CLI không mở được thì không ghi phí')
 await (m.startAsk())(null)
 m.data(cards,[])
 assert.throws(()=>m.startAsk(),/Thiếu số liệu/)
})
test('hạn mức ngày áp ngay, không chờ làm mới, strict chặn chéo với phiên',async t=>{
 const {m,cards,controls}=await setup(t)
 await m.command({action:'limits',limits:{day:1,task:0,tool:0,strict:false}},cards)
 assert.throws(()=>m.startAsk(),/Đang tải/)
 m.data(cards,[])
 await (m.startAsk())(1.2)
 assert.throws(()=>m.startAsk(),/hết ngân sách/)
 await m.command({action:'limits',limits:{day:5,task:0,tool:0,strict:true}},cards)
 m.data(cards,[])
 controls.jobs.set('x',{s:{id:'TASK-009',tool:'Codex'}})
 assert.throws(()=>m.startAsk(),/phiên đang chạy/)
 controls.jobs.clear()
 const done=m.startAsk()
 assert.throws(()=>m.check(cards[0].id,'Codex'),/câu hỏi đang chạy/)
 await done(null)
 assert.throws(()=>m.startAsk(),/Thiếu số liệu/)
})
test('thiếu kết luận không tự duyệt hoặc gửi PR',async t=>{
 const {m,cards,input}=await setup(t)
 await m.command({...input,ids:[cards[0].id]},cards)
 await m.tick(cards)
 finish(cards[0],undefined)
 await m.tick(cards)
 assert.equal(m.plans[0].items[0].state,'hold')
})
test('chi phí tăng dần qua nửa đêm, không nhân đôi phiên, chặn chi thiếu',async t=>{
 const {m,cards}=await setup(t)
 const e={tool:'Codex',key:'k',id:cards[0].id}
 const log=[{...e,at:Date.parse('2026-12-21T16:58Z'),usd:2},{...e,at:Date.parse('2026-12-21T17:01Z'),usd:3}]
 const rows=spending(log,{task:5,day:2,tool:0},Date.parse('2026-12-21T17:05Z'))
 assert.equal(rows.find(r=>r.scope==='day').usd,1)
 assert.equal(rows.find(r=>r.scope==='task').usd,3)
 await m.command({action:'limits',limits:{day:1,tool:0,task:0,strict:true}},cards)
 m.data(cards,[{...e,at:Date.now()}])
 assert.throws(()=>m.check(e.id,e.tool))
})
test('sự kiện CLI chỉ lộ loại thao tác và đường dẫn dự án',()=>{
 const s={}
 activity(s,{type:'item.started',item:{type:'command_execution',command:'flutter test test/widget_test.dart --dart-define=KEY=private'}})
 assert.match(s.activity[0].text,/test\/widget_test.dart/)
 assert.ok(!JSON.stringify(s).includes('private'))
})
test('không chạy lệnh test nếu thiếu worktree',async()=>{
 const result=await verifyFlutter({path:join(tmpdir(),'missing-'+Date.now())})
 assert.equal(result.ok,false)
})
