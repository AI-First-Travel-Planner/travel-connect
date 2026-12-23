import test from 'node:test'
import assert from 'node:assert/strict'
import {execFile,spawn} from 'node:child_process'
import {promisify} from 'node:util'
import {copyFile,mkdir,mkdtemp,rm,writeFile} from 'node:fs/promises'
import {join} from 'node:path'
import {tmpdir} from 'node:os'
import {once} from 'node:events'
import {createServer} from 'node:net'
import {request as httpRequest} from 'node:http'
import {setTimeout as sleep} from 'node:timers/promises'

test('HTTP trong repo thử, duyệt, chống lệnh cũ, tín hiệu ngoài và chi phí', {timeout:120000},async t=>{
  const cwd=await mkdtemp(join(tmpdir(),'tc-board-'))
  const folder=join(cwd,'scripts/kanban')
  let child
  t.after(async()=>{
    if(child&&child.exitCode===null&&!child.signalCode){
      const closed=once(child,'close')
      child.kill()
      await closed
    }
    await rm(cwd,{recursive:true,force:true,maxRetries:3})
  })
  for(const path of [folder,'docs/progress/bugs','docs/progress/journal'])await mkdir(path===folder?path:join(cwd,path),{recursive:true})
  for(const name of ['server.mjs','control.mjs','board.mjs','insights.mjs','mission.mjs','project.mjs','visual.mjs','index.html','mission.js','project.js','visual.js'])
    await copyFile(join(import.meta.dirname,name),join(folder,name))
  await writeFile(join(cwd,'docs/progress/BLOCKERS.md'),'| B-20 | DEC | 22/12 | Cần chốt | BUG-111 | Sang | Mở |')
  await writeFile(join(cwd,'docs/progress/bugs/BUG-111.md'),'# BUG-111: Giao diện')
  const server=join(folder,'server.mjs')
  const local=(cmd,...args)=>promisify(execFile)(cmd,args,{cwd,windowsHide:true})
  await local('git','init')
  const report=(action,step,...args)=>local(process.execPath,server,action,'BUG-111',step,'Demo','demo','session1',...args)
  await report('report','test','--tokens=111','--usd=0.035')
  const listener=createServer().listen(0,'127.0.0.1')
  await once(listener,'listening')
  const port=listener.address().port
  await new Promise(resolve=>listener.close(resolve))
  const origin='http://127.0.0.1:'+port
  child=spawn(process.execPath,[server],{cwd,env:{...process.env,KANBAN_PORT:String(port),KANBAN_OFFLINE:'1'},windowsHide:true})
  let data
  for(let i=0;i<180&&!data?.cards;i++){
    await sleep(150)
    try{data=await (await fetch(origin+'/api')).json()}catch{}
  }
  assert.ok(data?.cards)
  const request=(body,token=data.csrf)=>fetch(origin+'/action',{method:'POST',headers:{origin,'content-type':'application/json','x-kanban-token':token},body:JSON.stringify({id:'BUG-111',...body})})
  const c=data.cards[0]
  assert.equal(c.sessions[0].tokens,111)
  assert.equal(c.sessions[0].usd,0.035)
  const approval={action:'approve',question:c.questions[0],note:'A'}
  assert.equal((await request(approval,'bad')).status,403)
  assert.equal((await request({action:'review',scope:'old'})).status,409)
  assert.equal((await request(approval)).status,200)
  assert.equal((await request(approval)).status,409)
  const toggle=action=>request({action,key:'session1',tool:'Demo'})
  assert.equal((await toggle('pause')).status,200)
  await assert.rejects(report('check','test'),e=>e.code===3&&e.stdout.trim()==='PAUSE')
  assert.equal((await toggle('resume')).status,200)
  assert.equal((await report('check','test')).stdout.trim(),'CONTINUE')
  const current=(await (await fetch(origin+'/api')).json()).cards[0]
  assert.equal(current.answers[0].note,'A')
  assert.equal(current.blocks.length,1)

  // Mission Control routes share the token check and feed the snapshot.
  for(const name of ['mission.js','project.js','visual.js']){
    const r=await fetch(origin+'/'+name)
    assert.equal(r.status,200)
    assert.match(r.headers.get('content-type'),/javascript/)
  }
  assert.equal((await fetch(origin+'/server.mjs')).status,404)
  const mission=(body,token=data.csrf)=>fetch(origin+'/mission',{method:'POST',headers:{origin,'content-type':'application/json','x-kanban-token':token},body:JSON.stringify(body)})
  const limits={action:'limits',limits:{day:5,task:1,tool:2,strict:true}}
  assert.equal((await mission(limits,'bad')).status,403)
  assert.equal((await mission({action:'limits',limits:{day:-1,task:0,tool:0,strict:true}})).status,409)
  assert.equal((await mission(limits)).status,200)
  assert.equal((await mission({action:'launch',ids:['BUG-111'],runner:'Nope',parallel:1,maxFix:1,goal:'',scopes:{}})).status,409)
  assert.equal((await mission({action:'ask',prompt:''})).status,400)
  assert.equal((await fetch(origin+'/visual/capture',{method:'POST',headers:{origin,'content-type':'application/json'},body:'{}'})).status,403)
  assert.equal((await fetch(origin+'/project/snapshot?at=1')).status,404)
  const after=await (await fetch(origin+'/api')).json()
  assert.deepEqual(after.mission.limits,limits.limits)
  assert.ok(after.project.brief)
  assert.ok(Array.isArray(after.visual.screens))

  // Đường bị chặn: Host lạ (DNS rebinding), trang khác, Origin hay loại dữ liệu sai, lệnh lạ, đi ra ngoài thư mục.
  const raw=(path,headers={},method='GET')=>new Promise((ok,bad)=>{
    const r=httpRequest({host:'127.0.0.1',port,path,method,headers:{host:'127.0.0.1:'+port,...headers}},res=>{res.resume();ok(res.statusCode)})
    r.on('error',bad);r.end()
  })
  assert.equal(await raw('/api',{host:'localhost:'+port}),403)
  assert.equal(await raw('/api',{host:'evil.example'}),403)
  assert.equal(await raw('/api',{'sec-fetch-site':'cross-site'}),403)
  assert.equal((await fetch(origin+'/action',{method:'POST',headers:{origin:'http://evil.example','content-type':'application/json','x-kanban-token':data.csrf},body:JSON.stringify({id:'BUG-111',action:'review'})})).status,403)
  assert.equal((await fetch(origin+'/action',{method:'POST',headers:{origin,'content-type':'text/plain','x-kanban-token':data.csrf},body:JSON.stringify({id:'BUG-111',action:'review'})})).status,403)
  assert.equal((await request({action:'exec',cmd:'calc'})).status,409)
  for(const path of ['/../server.mjs','/%2e%2e/server.mjs','/scripts/kanban/server.mjs','/visual.js/../server.mjs'])
    assert.equal(await raw(path),404,path)
})

test('CLI gõ sai lệnh hay thiếu tham số thì in cách dùng, thoát mã 2, không mở server',{timeout:30000},async()=>{
  const server=join(import.meta.dirname,'server.mjs')
  const call=(...args)=>promisify(execFile)(process.execPath,[server,...args],{windowsHide:true,timeout:15000,env:{...process.env,KANBAN_PORT:'1'}})
  for(const args of [['reprot','TASK-001','code','Codex'],['chek','TASK-001'],['report','TASK-1','code','Codex'],['report','TASK-001','nope','Codex'],['check','TASK-001','code'],['report','TASK-001','code','Codex','m','k1','--tokens=abc'],['report','TASK-001','code','Codex','m','k1','--usd=-1']])
    await assert.rejects(call(...args),e=>e.code===2&&/report TASK-NNN/.test(e.stderr),args.join(' '))
})
