import test from 'node:test'
import assert from 'node:assert/strict'
import {mkdtemp,rm,writeFile,mkdir,readFile} from 'node:fs/promises'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {runInNewContext} from 'node:vm'
import {projectData,projectRoute} from './project.mjs'

test('coverage, debt, daily brief and point-in-time history',async t=>{
  const root=await mkdtemp(join(tmpdir(),'tc-health-'))
  t.after(()=>rm(root,{recursive:true,force:true}))
  const store=join(root,'cache')
  for(const d of ['lib/features/trips','lib/core','coverage'])await mkdir(join(root,d),{recursive:true})
  await writeFile(join(root,'lib/features/trips/a.dart'),'// TODO: fix\n')
  await writeFile(join(root,'lib/core/c.dart'),'')
  await writeFile(join(root,'coverage/lcov.info'),'SF:lib\\features\\trips\\a.dart\nDA:12,0\nDA:16,1\nend_of_record')
  const c={id:'TASK-011',title:'Đi chơi',stage:2,ready:true,questions:[],priority:0}
  const input={root,store,cards:[c],merged:'2026-12-20T02:00:00Z\tfeat(TASK-002): base'}
  const a=await projectData(input)
  assert.equal(a.health.modules.find(m=>m.name==='trips').debt.length,1)
  assert.equal(a.health.modules.find(m=>m.name==='trips').percent,50)
  assert.equal(a.health.modules.find(m=>m.name==='core').percent,null)
  assert.deepEqual(a.brief.next,['TASK-011'])
  assert.equal((await projectData(input)).snapshots.length,1)
  c.stage=7
  const b=await projectData(input)
  assert.equal(b.snapshots.length,2)
  let body,status
  const res={writeHead(n){status=n;return this},end(value){body=JSON.parse(value)}}
  await projectRoute({req:{method:'GET',url:'/project/snapshot?at='+a.snapshots[0].at},res,store,project:b})
  assert.equal(body.cards[0].stage,2)
  await projectRoute({req:{method:'GET',url:'/project/snapshot?at=../x'},res,store,project:b})
  assert.equal(status,404)
})
test('chat explains task blockers from evidence and handles unknown IDs',async()=>{
  const window={}
  runInNewContext(await readFile(new URL('project.js',import.meta.url),'utf8'),{window})
  const data={cards:[{id:'TASK-045',title:'RD-22 Chi tiêu',reviewNote:'Bị trùng nền',reasons:['Chờ TASK-029']}],project:{brief:{next:[]}}}
  assert.match(window.projectView.answer('tại sao task 045 chưa làm được?',data).text,/Chờ TASK-029/)
  assert.match(window.projectView.answer('TASK-999',data).text,/Chưa tìm thấy/)
})
