import {test} from 'node:test'
import assert from 'node:assert/strict'
import {mkdtemp,rm} from 'node:fs/promises'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {EventEmitter} from 'node:events'
import {PassThrough} from 'node:stream'
import {Controls,authorised,report,events,consume,applyReviews} from './control.mjs'

const id='TASK-041'
function sample(){
  return {id,stage:2,source:id+'.md',ready:true,questions:['Chọn A?'],deps:[],trees:[],conflicts:[],blocks:[],prs:[],sessions:[],notes:[],review:'PASS'}
}
async function fixture(t){
  const store=await mkdtemp(join(tmpdir(),'tc-kanban-'))
  t.after(()=>rm(store,{recursive:true,force:true}))
  const children=[]
  const spawn=(cmd,args,options)=>{
    const c=Object.assign(new EventEmitter(),{stdout:new PassThrough(),stderr:new PassThrough(),stdin:new PassThrough(),kill(){this.emit('close',null);return true},cmd,args,options})
    children.push(c)
    process.nextTick(()=>c.emit('spawn'))
    return c
  }
  const killed=[]
  const kill=child=>{killed.push(child);return child.kill()}
  const ctl=new Controls({store,root:store,runners:{Codex:'fake'},spawn,kill,prepare:async()=>{}})
  const c=sample()
  async function load(){
    const log=await events(store)
    c.sessions=ctl.signals(log).filter(s=>s.id===id)
    ctl.decorate([c],log)
  }
  await load()
  return {ctl,store,children,killed,c,load}
}
test('POST kiểm tra nguồn, token và loại dữ liệu',()=>{
  const h={origin:'http://127.0.0.1:47831','x-kanban-token':'abc','content-type':'application/json'}
  assert.ok(authorised(h,'abc',h.origin))
  assert.ok(!authorised(h,'xyz',h.origin))
  assert.ok(!authorised({...h,origin:'https://example.org'},'abc',h.origin))
})
test('không phê duyệt câu khác, lưu câu trả lời và giữ nguyên review',async t=>{
  const {ctl,c,load}=await fixture(t)
  await assert.rejects(ctl.act(c,{action:'approve',question:'test',note:'A'}))
  await ctl.act(c,{action:'approve',question:'Chọn A?',note:'Chọn A'})
  await load()
  assert.equal(c.answers[0].note,'Chọn A')
  assert.equal(c.review,'PASS')
  assert.equal(c.questions.length,0)
})
test('Autopilot nhận mã phiên, mục tiêu vào lệnh nhưng không vào nhật ký',async t=>{
  const {ctl,c,store,children,load}=await fixture(t)
  let input=''
  const key=await ctl.act(c,{action:'review',runner:'Codex'},{plan:'p1',path:c.actions.review.path,goal:'MUC-TIEU-RIENG',feedback:'LOI-TEST-RIENG'})
  children[0].stdin.on('data',d=>input+=d)
  await new Promise(r=>setImmediate(r))
  assert.match(key,/^[0-9a-f-]{36}$/)
  assert.match(input,/MUC-TIEU-RIENG/)
  assert.ok(!input.includes('LOI-TEST-RIENG'),'feedback chỉ gửi cho lượt sửa')
  const log=JSON.stringify(await events(store))
  assert.ok(!log.includes('MUC-TIEU-RIENG'))
  assert.ok(!log.includes('LOI-TEST-RIENG'))
  await load()
  await ctl.act(c,{action:'pause',key,tool:'Codex'})
  await load()
  await ctl.act(c,{action:'resume',key,tool:'Codex'})
  let resumed=''
  children[1].stdin.on('data',d=>resumed+=d)
  await new Promise(r=>setImmediate(r))
  assert.match(resumed,/MUC-TIEU-RIENG/,'tiếp tục giữ mục tiêu thu hẹp phạm vi')
})
test('phân công, chống chạy trùng, tạm dừng và tiếp tục phiên quản lý',async t=>{
  const {ctl,c,load,children,killed}=await fixture(t)
  assert.match(c.actions.review.model,/sol/i)
  assert.match(c.actions.start.model,/astra/i)
  await assert.rejects(ctl.act(c,{action:'start',runner:'cmd.exe'}))
  await assert.rejects(ctl.act(c,{action:'review',runner:'Codex'},{path:join(tmpdir(),'tc-other-worktree')}),/Worktree đã đổi/)
  assert.equal(children.length,0)
  await ctl.act(c,{action:'review',runner:'Codex'})
  await assert.rejects(ctl.act(c,{action:'review',runner:'Codex'}))
  await load()
  const {key,tool}=c.sessions[0]
  assert.ok(children[0].args.includes('read-only'))
  assert.equal(children[0].cmd,'fake','chỉ chạy CLI trong danh sách')
  assert.equal(children[0].options.shell,false,'không qua shell')
  assert.equal(children[0].options.cwd,c.actions.review.path,'chạy đúng worktree của kế hoạch')
  await ctl.act(c,{action:'pause',key,tool})
  assert.deepEqual(killed,[children[0]],'Pause dừng cả cây tiến trình qua kill được truyền vào')
  await load()
  assert.ok(c.sessions[0].paused)
  await ctl.act(c,{action:'resume',key,tool})
  assert.equal(children.length,2)
  children[1].stdout.write(JSON.stringify({type:'turn.completed',usage:{input_tokens:100,output_tokens:14}})+'\n')
  children[1].emit('close',0)
  await ctl.settled()
  await load()
  assert.equal(c.sessions[0].tokens,114)
  assert.ok(c.sessions[0].stop)
})
test('tín hiệu ngoài, phí bằng 0, không đếm lặp, lịch sử và yêu cầu dừng',async t=>{
  const {ctl,store,c,load}=await fixture(t)
  const input={id,tool:'Claude',key:'one',model:'m',path:store,branch:'test',stage:3,at:Date.now()-1000000,tokens:30,usd:0}
  await report(store,input)
  await report(store,{...input,stage:4,tokens:45,at:input.at+1000})
  await load()
  assert.equal(c.sessions[0].tokens,45)
  assert.equal(c.sessions[0].usd,0)
  assert.ok(c.sessions[0].stuck)
  assert.ok(c.timeline.length>=2)
  await ctl.act(c,{action:'pause',key:'one',tool:'Claude'})
  await load()
  assert.ok(c.sessions[0].paused)
})
test('số liệu thật từ Claude, không lưu nguyên hội thoại',()=>{
  const s={}
  consume(s,{type:'result',result:'không lưu câu nói',total_cost_usd:0.07,usage:{input_tokens:20,output_tokens:5,cache_read_input_tokens:2}})
  assert.equal(s.tokens,27)
  assert.equal(s.usd,0.07)
  assert.ok(!JSON.stringify(s).includes('không lưu'))
})
test('review mới thay thế PASS cũ, sửa phiếu phải kiểm lại',()=>{
  const c=sample()
  const files=[{name:id+'.md',text:'bản 1'}]
  applyReviews([c],files)
  const s={action:'review',stage:2,stop:true,at:10,verdict:'BLOCKED',revision:c.revision}
  c.sessions=[s]
  applyReviews([c],files)
  assert.equal(c.review,'BLOCKED')
  c.sessions.unshift({...s,at:11,verdict:'PASS'})
  applyReviews([c],files)
  assert.equal(c.review,'PASS')
  applyReviews([c],[{name:id+'.md',text:'bản 2'}])
  assert.notEqual(c.review,'PASS')
})
test('kết luận review code chuyển sang sửa lỗi và không lưu toàn bộ lời thoại',()=>{
  const c=sample()
  const s={action:'review',stage:5,stop:true,at:10}
  consume(s,{type:'result',result:'ghi chú riêng\nFINDING: sai điều kiện ở lib/a.dart\nVERDICT: REQUEST CHANGES'})
  c.sessions=[s]
  applyReviews([c],[])
  assert.match(c.codeReview,/lib\/a.dart/)
  assert.ok(!c.codeReview.includes('ghi chú riêng'))
})
