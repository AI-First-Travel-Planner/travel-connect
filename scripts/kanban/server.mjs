import {createServer} from 'node:http'
import {execFile,spawn} from 'node:child_process'
import {promisify} from 'node:util'
import {join,resolve} from 'node:path'
import {readFile,readdir,stat} from 'node:fs/promises'
import {randomUUID} from 'node:crypto'
import {homedir} from 'node:os'
import {Controls,authorised,events,report,stages,validId,applyReviews,fingerprint} from './control.mjs'
import {enrich} from './insights.mjs'
import {existsSync} from 'node:fs'
import {board,ids} from './board.mjs'
import {Mission} from './mission.mjs'
import {projectData,projectRoute} from './project.mjs'
import {visualData,visualRoute} from './visual.mjs'

const root=resolve(import.meta.dirname,'../..'), specs=join(root,'specs')
const run=async(cwd,cmd,...args)=>(await promisify(execFile)(cmd,args,{
  cwd,windowsHide:true,timeout:20000,maxBuffer:5e6,env:{...process.env,GH_PROMPT_DISABLED:'1',GIT_TERMINAL_PROMPT:'0'}
})).stdout.trim()
const git=(cwd,...args)=>run(cwd,'git',...args)
const store=resolve(root,await git(root,'rev-parse','--git-common-dir'),'travel-kanban')
const [action,id,step,tool,model='—',key='default',...details]=process.argv.slice(2)
const usage=`Cách dùng:
  node scripts/kanban/server.mjs            mở bảng ở http://127.0.0.1:${process.env.KANBAN_PORT||47831}
  node scripts/kanban/server.mjs open       mở bảng và trình duyệt
  node scripts/kanban/server.mjs report TASK-NNN <bước> <công cụ> [model] [mã phiên] [ghi chú] [--tokens=N] [--usd=N]
  node scripts/kanban/server.mjs check  TASK-NNN <bước> <công cụ> [model] [mã phiên]
Bước: ${[...stages,'stop'].join(', ')}. check trả CONTINUE (mã 0) hoặc PAUSE (mã 3).`
const fail=()=>{console.error(usage);process.exit(2)}
if(action!==undefined&&!['open','report','check'].includes(action))fail()
if(action==='report'||action==='check'){
  if(!validId(id)||(!stages.includes(step)&&step!=='stop')||!tool||!/^[\w-]+$/.test(key))fail()
  const log=(await events(store)).filter(e=>e.id===id&&e.tool===tool&&e.key===key)
  const paused=log.findLast(e=>['pause','resume'].includes(e.kind))?.kind==='pause'
  if(action==='check'||paused&&step!=='stop'){
    console.log(paused?'PAUSE':'CONTINUE')
    process.exit(paused?3:0)
  }
  const cwd=process.cwd()
  const folder=resolve(cwd,await git(cwd,'rev-parse','--git-common-dir'),'travel-kanban')===store?cwd:root
  const branch=await git(folder,'branch','--show-current')
  const last=log.findLast(e=>e.kind==='signal')||{}
  const stop=step==='stop'
  const metrics={}
  for(const arg of details.filter(v=>/^--(tokens|usd)=/.test(v))){
    const [name,value]=arg.slice(2).split('=')
    const n=Number(value)
    if(!value||!Number.isFinite(n)||n<0||name==='tokens'&&!Number.isSafeInteger(n))throw Error('Số liệu không hợp lệ')
    metrics[name]=n
  }
  await report(store,{id,tool,model,key,branch,path:folder,stop,...metrics,
    stage:stop?last.stage:stages.indexOf(step),note:details.filter(v=>!/^--(tokens|usd)=/.test(v)).join(' ').slice(0,400)||last.note})
  process.exit(0)
}
async function detectRunners(){
  const result={}
  const windows=process.platform==='win32'
  const installed=async name=>{
    const cmd=windows?'where.exe':'which'
    const file=(await run(homedir(),cmd,windows?name+'.exe':name).catch(()=>'')).split(/\r?\n/)[0]
    return file&&existsSync(file)?file:null
  }
  let codex=await installed('codex')
  if(!codex&&windows){
    const location=await run(homedir(),'powershell.exe','-NoProfile','-NonInteractive','-Command',
      '(Get-AppxPackage OpenAI.Codex | Select-Object -First 1).InstallLocation').catch(()=>'')
    if(location)codex=join(location,'app/resources/codex.exe')
  }
  const claude=await installed('claude')||join(process.env.APPDATA||homedir(),'npm/node_modules/@anthropic-ai/claude-code/bin/claude.exe')
  if(codex&&existsSync(codex))result.Codex=codex
  if(existsSync(claude))result.Claude=claude
  return result
}
const csrf=randomUUID()
const runners=await detectRunners()
async function prepare(c,s,resuming){
  const target=resolve(root,'..','travel-kanban-'+c.id.toLowerCase())
  const isolated=resolve(s.path)===target
  const review=s.action==='review'
  const file=c.specTree?join(c.specTree.path,'afp-app/docs/specs/tasks',c.id+'.md'):join(root,'docs/progress/bugs',c.id+'.md')
  const source=await readFile(file,'utf8')
  if(fingerprint(source)!==c.revision)throw Error('Phiếu đã thay đổi, cần mở lại thẻ')
  if(!review&&c.specTree){
    const path='afp-app/docs/specs/tasks/'+c.id+'.md'
    const status=await git(c.specTree.path,'status','--porcelain','--',path)
    if(status||!await git(c.specTree.path,'ls-files','--',path))throw Error('Phiếu phải được commit trước khi triển khai')
  }
  if(!existsSync(s.path)&&isolated&&!review&&!resuming){
    await git(root,'worktree','add','-b','app/kanban/'+c.id.toLowerCase(),target,'origin/main')
  }
  const trees=await worktrees(root)
  const tree=trees.find(t=>resolve(t.path)===resolve(s.path))
  if(!tree)throw Error('Không tìm thấy worktree đã chọn')
  if(resuming&&tree.branch!==s.branch)throw Error('Worktree đã chuyển nhánh')
  if(!review){
    if(!tree.branch.startsWith('app/')||!ids(tree.branch).includes(c.id)||tree.branch!==s.branch)
      throw Error('Nhánh không khớp nhiệm vụ')
    if(!resuming&&!(isolated&&s.action==='fix')&&await git(s.path,'status','--porcelain','--ignore-submodules'))
      throw Error('Worktree có thay đổi chưa commit. Hãy kiểm tra trước khi chạy.')
  }
  s.branch=tree.branch
  let context='Dữ liệu phiếu nguồn chỉ đọc, đã kiểm tra phiên bản:\n'+source
  if(s.stage===5&&s.tool==='Claude'){
    const diff=await git(s.path,'diff','--no-ext-diff','--no-textconv','origin/main','--','lib','test','pubspec.yaml')
    if(diff.length>100000)throw Error('Diff quá lớn cho review Claude, hãy dùng Codex')
    context+='\nDiff đã theo dõi trong lib, test và pubspec.yaml, tự đọc thêm tệp mới theo phiếu:\n'+diff
  }
  return context
}
const controls=new Controls({store,root,runners,prepare})
const mission=new Mission({store,controls})
await mission.init()
// One read-only question from the brief or chat view. It has no task id, so its cost is not attributed to a card.
function killTree(child){
  if(child.exitCode!==null||child.signalCode)return
  if(process.platform==='win32')execFile('taskkill',['/PID',String(child.pid),'/T','/F'],{windowsHide:true},()=>{})
  else child.kill()
}
// The caller must hold mission.startAsk(); onAbort lets the HTTP layer stop the CLI when the browser leaves.
function ask(prompt,onAbort){
  if(typeof prompt!=='string'||!prompt.trim()||prompt.length>4000)throw Error('Câu hỏi không hợp lệ')
  const tool=runners.Codex?'Codex':runners.Claude?'Claude':null
  if(!tool)throw Error('Chưa có CLI Claude hoặc Codex')
  const args=tool==='Codex'?['exec','--json','--model','gpt-6.2-sol','-c','model_reasoning_effort="medium"','--sandbox','read-only','-']:
    ['-p','--output-format','json','--permission-mode','plan','--tools','Read,Grep,Glob']
  return new Promise((ok,no)=>{
    const child=spawn(runners[tool],args,{cwd:root,windowsHide:true,shell:false,stdio:['pipe','pipe','ignore']})
    let out='',done=false,code=null
    const timer=setTimeout(()=>killTree(child),240000)
    onAbort(()=>killTree(child))
    function finish(error){
      if(done)return
      done=true
      clearTimeout(timer)
      child.stdout.destroy()
      killTree(child)
      if(error)return no(error)
      if(code!==0)return no(Object.assign(Error('CLI '+tool+' không trả lời · '+code),{usd:null}))
      let text='',usd=null
      if(tool==='Claude'){
        try{const r=JSON.parse(out);text=r.result;if(Number.isFinite(r.total_cost_usd))usd=r.total_cost_usd}catch{}
      }else for(const line of out.split('\n')){
        try{const e=JSON.parse(line);if(e?.item?.type==='agent_message')text=e.item.text}catch{}
      }
      typeof text==='string'&&text.trim()?ok({text:text.trim().slice(0,6000),usd}):no(Object.assign(Error('CLI không trả về nội dung'),{usd}))
    }
    child.stdout.setEncoding('utf8')
    child.stdout.on('data',d=>{if(out.length<4e6)out+=d})
    child.once('error',()=>finish(Error('Không mở được CLI')))
    child.once('close',c=>{code=c;finish()})
    // A grandchild can keep stdout open after the CLI exits; do not wait on it for long.
    child.once('exit',c=>{code=c;setTimeout(finish,2000)})
    child.stdin.on('error',()=>{})
    child.stdin.end(prompt)
  })
}
async function readDir(dir,match,tree){
  const names=(await readdir(dir)).filter(n=>match.test(n))
  return Promise.all(names.map(async name=>{
    const file=join(dir,name)
    return {name,text:await readFile(file,'utf8'),at:(await stat(file)).mtimeMs,tree}
  }))
}
async function worktrees(path,spec=false){
  const list=await git(path,'worktree','list','--porcelain')
  return list.split(/\r?\n\r?\n/).map((block,i)=>({
    path:i===0?path:block.match(/^worktree (.+)/m)?.[1],
    head:block.match(/^HEAD (.+)/m)?.[1],
    branch:block.match(/^branch refs\/heads\/(.+)/m)?.[1]||'',spec
  })).filter(t=>t.path&&existsSync(t.path))
}
const repos=['travel-connect','travel-spec']
const github=[{},{}]
async function sync(){
  await Promise.all(repos.map(async(repo,i)=>{
    const cache=github[i]
    try{
      const rows=JSON.parse(await run(root,'gh','pr','list','--repo','AI-First-Travel-Planner/'+repo,
        '--state','all','--limit','100','--json','number,title,state,updatedAt,mergedAt,headRefName,reviewDecision,statusCheckRollup'))
      cache.rows=rows.filter(p=>p.state==='OPEN'||(!i&&p.state==='MERGED'))
        .filter(p=>!i||/^\(app\)/i.test(p.title)||p.headRefName.startsWith('app/'))
        .map(({statusCheckRollup,...p})=>({...p,spec:!!i,checks:statusCheckRollup?.map(x=>x.conclusion||x.state||x.status)}))
      cache.at=Date.now()
      cache.error=false
    }catch{cache.error=true}
  }))
}
async function collect({tick=true}={}){
  const warnings=[]
  async function optional(label,p,fallback=[]){
    try{return await p}catch{warnings.push(label);return fallback}
  }
  const progress=join(root,'docs/progress')
  const log=(ref)=>git(root,'log','--format=%cI%x09%s',ref)
  const [app,sub,merged,headLog,files,journals,rootBlocks,entries]=await Promise.all([
    worktrees(root),optional('Worktree spec',worktrees(specs,true)),
    optional('origin/main',log('origin/main'),''),
    optional('Commit nhánh',log('origin/main..HEAD'),''),
    readDir(join(progress,'bugs'),/^BUG-\d+\.md$/),readDir(join(progress,'journal'),/^\d.*\.md$/),
    readFile(join(progress,'BLOCKERS.md'),'utf8'),
    existsSync(store)?readDir(store,/\.json$/):[]
  ])
  const extraBlocks=new Set(rootBlocks.split(/\r?\n/))
  const logs=await Promise.all(app.filter(t=>t.path!==root&&ids(t.branch).length).map(async t=>{
    const local=join(t.path,'docs/progress')
    const match=new RegExp(ids(t.branch).join('|'),'i')
    for(const [folder,rows] of [['journal',journals],['bugs',files]]){
      const dir=join(local,folder)
      if(!existsSync(dir))continue
      for(const f of await optional(t.branch,readDir(dir,match))){
        const old=rows.find(r=>r.name===f.name)
        if(!old)rows.push(f)
        else if(old.at<f.at&&old.text!==f.text)Object.assign(old,f)
      }
    }
    const ledger=join(local,'BLOCKERS.md')
    if(existsSync(ledger)){
      const text=await optional(t.branch,readFile(ledger,'utf8'),'')
      for(const row of text.split(/\r?\n/)){
        if(match.test(row.split('|')[5]||'')&&!rootBlocks.includes(row.split('|')[1]?.trim()||''))extraBlocks.add(row)
      }
    }
    const history=await optional(t.branch,log('origin/main..refs/heads/'+t.branch),'')
    const matches=history.split('\n').filter(line=>ids(t.branch).some(id=>line.includes('('+id+')')))
    t.draft=!matches.some(line=>/\t(feat|fix|test)\(/.test(line))
    return matches.join('\n')
  }))
  const blockers=[...extraBlocks].join('\n')
  const commits=[headLog,...logs].join('\n').split('\n').sort().reverse().join('\n')
  const tasks='afp-app/docs/specs/tasks'
  const sources=await Promise.all(sub.map(async(t,i)=>{
    if(i&&!t.branch.startsWith('app/spec/'))return []
    const dir=join(t.path,tasks)
    if(!existsSync(dir))return []
    return optional('Phiếu '+t.branch,readDir(dir,i?/^TASK-\d+\.md$/:/^(TASK-\d+|_MASTER-PLAN)\.md$/,t))
  }))
  if(!sources[0]?.length)warnings.push('Thiếu phiếu tại specs/')
  const seen=new Set()
  for(const f of sources.flat())if(!seen.has(f.name)){files.push(f);seen.add(f.name)}
  const legacy=entries.flatMap(e=>{try{const row=JSON.parse(e.text);return validId(row.id)?[{...row,managed:false}]:[]}catch{return []}})
  const history=[...legacy,...await events(store)]
  const signals=controls.signals(history)
  const changes={}
  await Promise.all(app.filter(t=>ids(t.branch).length).map(async t=>{
    const status=await optional('Tệp '+t.branch,git(t.path,'status','--porcelain','-z','--ignore-submodules','--untracked-files=all','--','lib','test','assets','android','pubspec.yaml','pubspec.lock'),'')
    const paths=status.split('\0').filter(Boolean).map(line=>line.replace(/^[ MADRCU?!]{1,2} /,''))
    for(const task of ids(t.branch))changes[task]=[...changes[task]||[],...paths]
  }))
  const trees=[...app,...sub]
  const prs=github.flatMap((g,i)=>{
    if(g.error)warnings.push('GitHub '+repos[i]+' lỗi')
    else if(!g.at)warnings.push('Đang tải '+repos[i])
    return g.rows||[]
  })
  const cards=board({files,journals:journals.sort((a,b)=>a.name.localeCompare(b.name)),blockers,signals,trees,merged,commits,prs})
  applyReviews(cards,files)
  enrich(cards,{files,journals,changes})
  controls.decorate(cards,history)
  if(tick)await mission.tick(cards).catch(e=>warnings.push('Autopilot · '+e.message))
  const [project,visual]=await Promise.all([
    optional('Sức khỏe dự án',projectData({root,store,cards,history,merged,commits,changes}),null),
    optional('Bản đồ màn hình',visualData({root,cards,files}),null)
  ])
  return {cards,trees,at:Date.now(),github:github.map(g=>g.at),warnings,csrf,runners:Object.keys(runners),
    mission:mission.data(cards,history),project,visual,
    blockers:blockers.split(/\r?\n/).filter(l=>/^\| B-/.test(l)&&l.split('|').at(-2)?.trim().startsWith('Mở'))}
}
let snapshot,queue=Promise.resolve()
function serial(fn){
  const work=queue.then(fn)
  queue=work.catch(()=>{})
  return work
}
function refresh(){
  return serial(async()=>{
    try{snapshot=await collect()}
    catch(e){console.error(e.message);if(snapshot)snapshot.warnings=['Lỗi đọc dữ liệu cục bộ, đang giữ bản cũ']}
  })
}
async function handleAction(req,res){
  const reply=(status,message)=>res.writeHead(status,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify({message}))
  if(!authorised(req.headers,csrf,'http://'+host+':'+port))return reply(403,'Cần tải lại bảng')
  try{
    let bytes=0,parts=[]
    for await(const chunk of req){
      bytes+=chunk.length
      if(bytes>16384)return reply(413,'Yêu cầu quá dài')
      parts.push(chunk)
    }
    const body=JSON.parse(Buffer.concat(parts).toString('utf8'))
    if(!validId(body?.id)||typeof body.action!=='string')return reply(400,'Yêu cầu không hợp lệ')
    const message=await serial(async()=>{
      const previous=snapshot?.cards.find(c=>c.id===body.id)
      snapshot=await collect({tick:false})
      const card=snapshot.cards.find(c=>c.id===body.id)
      if(!previous||!card)throw Error('Không tìm thấy thẻ')
      if(['start','review','fix'].includes(body.action)&&body.scope!==card.actions[body.action].scope)
        throw Error('Thông tin đã đổi, vui lòng kiểm tra lại')
      return controls.act(card,body)
    })
    await refresh()
    return reply(200,message)
  }catch(e){
    return reply(409,e.code||e instanceof SyntaxError?'Không thể thực hiện. Kiểm tra Git, CLI và dữ liệu đầu vào.':e.message.slice(0,220))
  }
}
async function handleMission(req,res){
  const reply=(status,message)=>res.writeHead(status,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify({message}))
  if(!authorised(req.headers,csrf,'http://'+host+':'+port))return reply(403,'Cần tải lại bảng')
  try{
    let bytes=0,parts=[]
    for await(const chunk of req){
      bytes+=chunk.length
      if(bytes>16384)return reply(413,'Yêu cầu quá dài')
      parts.push(chunk)
    }
    const body=JSON.parse(Buffer.concat(parts).toString('utf8'))
    if(typeof body?.action!=='string')return reply(400,'Yêu cầu không hợp lệ')
    if(body.action==='ask'){
      if(typeof body.prompt!=='string'||!body.prompt.trim()||body.prompt.length>4000)return reply(400,'Câu hỏi không hợp lệ')
      const charge=mission.startAsk()
      let aborted=null
      res.once('close',()=>aborted?.())
      try{
        const {text,usd}=await ask(body.prompt,fn=>{aborted=fn})
        await charge(usd)
        return reply(200,text)
      }catch(e){await charge(e.usd);throw e}
    }
    // Hold, cancel and limits must land before Autopilot gets another tick, or a new session could start first.
    const message=await serial(async()=>{
      snapshot=await collect({tick:false})
      return mission.command(body,snapshot.cards)
    })
    await refresh()
    return reply(200,message)
  }catch(e){
    return reply(409,e instanceof SyntaxError?'Dữ liệu gửi lên không hợp lệ':e.message.slice(0,220))
  }
}
const scripts=new Set(['/visual.js','/project.js','/mission.js'])
const host='127.0.0.1', port=Number(process.env.KANBAN_PORT||47831)
createServer(async(req,res)=>{
  res.setHeader('Cache-Control','no-store')
  res.setHeader('Content-Security-Policy',"default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'")
  if(req.headers.host!==host+':'+port||req.headers['sec-fetch-site']==='cross-site'&&req.url!=='/'){
    res.writeHead(403).end();return
  }
  if(req.method==='POST'&&req.url==='/action')return handleAction(req,res)
  if(req.method==='POST'&&req.url==='/mission')return handleMission(req,res)
  if(req.url.startsWith('/visual/')){
    // Capturing touches a connected device, so it needs the same token as other actions.
    if(req.method==='POST'&&!authorised(req.headers,csrf,'http://'+host+':'+port)){res.writeHead(403).end();return}
    return visualRoute({root,req,res})
  }
  if(req.method!=='GET'){res.writeHead(405).end();return}
  if(req.url.startsWith('/project/'))return projectRoute({req,res,store})
  if(scripts.has(req.url)){
    try{
      const body=await readFile(join(import.meta.dirname,req.url.slice(1)))
      res.writeHead(200,{'Content-Type':'text/javascript; charset=utf-8'}).end(body)
    }catch{res.writeHead(404).end()}
    return
  }
  if(req.url==='/api'){
    res.writeHead(snapshot?200:503,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify(snapshot||{}))
  }else if(req.url==='/'){
    try{
      const body=await readFile(join(import.meta.dirname,'index.html'))
      res.writeHead(200,{'Content-Type':'text/html; charset=utf-8'}).end(body)
    }catch{res.writeHead(500).end()}
  }else res.writeHead(404).end()
}).on('error',e=>{
  console.error(e.code==='EADDRINUSE'?'Cổng '+port+' đang bận: bảng đã chạy, hoặc đặt KANBAN_PORT khác.':'Không mở được server: '+e.message)
  process.exit(1)
}).listen(port,host,()=>{
  const url='http://'+host+':'+port
  console.log(url)
  if(action==='open')execFile('explorer.exe',[url],{windowsHide:true},()=>{})
})
await refresh()
if(process.env.KANBAN_OFFLINE!=='1'){
  void sync().then(refresh)
  setInterval(()=>void sync().then(refresh),180000)
}
setInterval(refresh,30000)
