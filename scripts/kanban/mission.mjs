import {randomUUID} from 'node:crypto'
import {mkdir,readFile,writeFile,rename} from 'node:fs/promises'
import {existsSync} from 'node:fs'
import {join} from 'node:path'
import {execFile} from 'node:child_process'
import {promisify} from 'node:util'

const execute=promisify(execFile)
const assert=(condition,message)=>{if(!condition)throw Error(message)}
const number=(n,max)=>Number.isInteger(n)&&n>=0&&n<=max
const today=at=>new Date(at+7*3600000).toISOString().slice(0,10)
const idle=p=>p.state==='stopped'||p.state==='done'
const dated=()=>Date.now()

// Amounts reported by a session are cumulative. Attribute increments to their reporting day.
export function spending(log,limits,now=Date.now()){
  const rows=new Map(),last=new Map(),day=today(now)
  function add(scope,name,delta,key,known){
    const k=scope+'/'+name
    if(!rows.has(k))rows.set(k,{scope,name,usd:0,limit:limits[scope],missing:new Set()})
    const row=rows.get(k)
    row.usd+=delta
    if(known)row.missing.delete(key)
    else row.missing.add(key)
  }
  add('day',day,0,'',true)
  for(const e of log){
    if((e.kind&&e.kind!=='signal')||!e.tool||!e.key||!e.id||!Number.isFinite(e.at)||Math.abs(e.at)>8e15)continue
    const key=JSON.stringify([e.id,e.tool,e.key])
    const known=Number.isFinite(e.usd)&&e.usd>=0
    const delta=known?Math.max(0,e.usd-(last.get(key)||0)):0
    if(known)last.set(key,Math.max(last.get(key)||0,e.usd))
    const has=last.has(key)
    add('task',e.id,delta,key,has)
    add('tool',e.tool,delta,key,has)
    if(today(e.at)===day)add('day',day,delta,key,has)
  }
  return [...rows.values()].map(({missing,...row})=>({...row,unknown:missing.size}))
}

export function activity(s,event){
  const item=event?.item
  const blocks=event?.message?.content
  const add=text=>{
    const at=Date.now()
    if(s.activity?.[0]?.text===text&&at-s.activity[0].at<2000)return
    s.activity=[{at,text},...(s.activity||[])].slice(0,32)
  }
  const files=value=>[...new Set((String(value||'').replaceAll('\\','/').match(/\b(?:lib|test|android|assets|docs|scripts|specs)\/[\w./-]+\.(?:dart|md|js|html|css|mjs|kt|xml|yaml|arb)\b/g)||[]).filter(f=>!f.includes('..')))].slice(0,4).join(', ')
  function describe(kind,raw){
    const label=/flutter(?:\.bat)?\s+test\b/i.test(raw)?'Kiểm thử Flutter':
      /flutter(?:\.bat)?\s+analyze\b/i.test(raw)?'Phân tích Flutter':
      /read|grep|glob/i.test(kind)||/\b(?:Get-Content|cat|rg|grep)\b/i.test(raw)?'Đọc':
      /edit|write|file_change/i.test(kind)?'Sửa':'Thao tác CLI'
    add([label,files(raw)].filter(Boolean).join(' · '))
  }
  if(item?.type==='command_execution')describe('command',item.command)
  if(item?.type==='file_change')for(const f of item.changes||[])describe('file_change',f.path)
  if(Array.isArray(blocks))for(const b of blocks)if(b.type==='tool_use')describe(b.name,b.input?.file_path||b.input?.command||b.input?.path)
}
export async function verifyFlutter({path,branch,sdk=process.env.FLUTTER_ROOT||'C:/src/flutter',progress=()=>{}}){
  // Code under test has not been reviewed yet: pass only what Flutter and Windows need, no tokens or credentials.
  const keep=['PATH','Path','SystemRoot','SYSTEMROOT','windir','TEMP','TMP','HOME','USERPROFILE','LOCALAPPDATA','APPDATA','PUB_CACHE','JAVA_HOME','ANDROID_HOME','ANDROID_SDK_ROOT','PROCESSOR_ARCHITECTURE','NUMBER_OF_PROCESSORS','ComSpec',
    'HTTP_PROXY','HTTPS_PROXY','NO_PROXY','http_proxy','https_proxy','no_proxy','PUB_HOSTED_URL','FLUTTER_STORAGE_BASE_URL']
  const env=Object.fromEntries(keep.filter(k=>process.env[k]!=null).map(k=>[k,process.env[k]]))
  const opts={cwd:path,windowsHide:true,timeout:1200000,maxBuffer:20e6,env:{...env,FLUTTER_ROOT:sdk,FLUTTER_SUPPRESS_ANALYTICS:'true',CI:'true'}}
  let step='kiểm tra worktree'
  try{
    if(!existsSync(join(path,'pubspec.yaml'))||!branch?.startsWith('app/kanban/'))throw Error()
    if((await execute('git',['branch','--show-current'],opts)).stdout.trim()!==branch)throw Error()
    const dart=join(sdk,'bin/cache/dart-sdk/bin',process.platform==='win32'?'dart.exe':'dart')
    const snapshot=join(sdk,'bin/cache/flutter_tools.snapshot')
    if(!existsSync(dart)||!existsSync(snapshot))return {ok:false,blocked:true,note:'Thiếu Flutter SDK. Kiểm tra FLUTTER_ROOT.'}
    for(const args of [['pub','get','--enforce-lockfile'],['analyze','--no-pub'],['test','--no-pub','--coverage']]){
      step='flutter '+args.join(' ')
      progress(step)
      await execute(dart,[snapshot,...args],opts)
    }
    return {ok:true,note:'Flutter analyze và test --coverage đạt'}
  }catch(e){
    const blocked=step.includes('pub get')||step==='kiểm tra worktree'||!!e.killed||typeof e.code!=='number'
    const files=[...new Set((String(e.stdout||'')+String(e.stderr||'')).replaceAll('\\','/').match(/\b(?:lib|test)\/[\w./-]+\.dart(?::\d+)?/g)||[])].slice(0,4)
    return {ok:false,blocked,note:[step+' không đạt',...files].join(' · ')}
  }
}
export class Mission{
  plans=[]
  limits={day:0,task:0,tool:0,strict:true}
  spend=[]
  tests=new Map()
  asks=[]
  asking=false
  constructor({store,controls,verify=verifyFlutter}){
    this.store=store
    this.path=join(store,'mission.state')
    this.controls=controls
    this.verify=verify
  }
  async init(){
    if(!existsSync(this.path))return
    const saved=JSON.parse(await readFile(this.path,'utf8'))
    this.plans=saved.plans
    this.limits=saved.limits
    this.asks=saved.asks||[]
    for(const p of this.plans){
      if(p.state==='running')p.state='paused'
      for(const item of p.items)if(item.state==='running'){
        item.state='hold'
        item.note='Máy chủ khởi động lại. Kiểm tra worktree và phiên cũ trước khi tiếp tục.'
        item.interrupted=true
      }
    }
    await this.save()
  }
  async save(){
    await mkdir(this.store,{recursive:true})
    await writeFile(this.path+'.tmp',JSON.stringify({limits:this.limits,plans:this.plans,asks:this.asks}))
    await rename(this.path+'.tmp',this.path)
  }
  data(cards,history){
    this.spend=spending(history,this.limits)
    // Questions from the brief and chat have no card, so they only count toward the day.
    const day=this.spend.find(r=>r.scope==='day')
    for(const a of this.asks)if(today(a.at)===day.name){
      if(a.usd==null)day.unknown++
      else day.usd+=a.usd
    }
    const alerts=[]
    for(const r of this.spend)if(r.limit){
      if(r.usd>=r.limit*.8)alerts.push(r.name+' · đã dùng '+Math.round(r.usd/r.limit*100)+'% hạn mức')
      if(r.unknown)alerts.push(r.name+' · thiếu chi phí '+r.unknown+' phiên')
    }
    return {plans:this.plans,limits:this.limits,spend:this.spend,alerts,busy:this.controls.jobs.size+this.tests.size+Number(this.asking)}
  }
  // Returns a callback that records the cost once the CLI has run: a number, null when the CLI ran without
  // reporting it, or undefined when it never started (nothing to record).
  startAsk(){
    assert(!this.asking,'Đang có câu hỏi khác, chờ trả lời xong')
    const day=this.spend.find(r=>r.scope==='day')
    if(this.limits.day){
      assert(day,'Đang tải dữ liệu chi phí, thử lại sau')
      assert(day.usd<this.limits.day,'Đã hết ngân sách ngày')
      if(this.limits.strict){
        assert(!day.unknown,'Thiếu số liệu chi phí · '+day.name)
        assert(!this.controls.jobs.size,'Chờ chi phí phiên đang chạy')
      }
    }
    this.asking=true
    return async usd=>{
      this.asking=false
      if(usd===undefined)return
      const known=Number.isFinite(usd)&&usd>=0
      this.asks=[{at:dated(),usd:known?usd:null},...this.asks].slice(0,500)
      // Apply now so the next question sees it without waiting for the 30 s refresh.
      const row=this.spend.find(r=>r.scope==='day')
      if(row)known?row.usd+=usd:row.unknown++
      await this.save()
    }
  }
  release(i){
    if(i.key&&this.tests.has(i.key))this.tests.delete(i.key)
  }
  check(id,tool){
    for(const r of this.spend){
      if(!this.limits[r.scope]||r.scope==='task'&&r.name!==id||r.scope==='tool'&&r.name!==tool)continue
      assert(r.usd<this.limits[r.scope],'Đã hết ngân sách · '+r.name)
      assert(!this.limits.strict||!r.unknown,'Thiếu số liệu chi phí · '+r.name)
    }
    assert(!this.limits.strict||!this.limits.day||!this.asking,'Chờ chi phí câu hỏi đang chạy')
    if(this.limits.strict)for(const {s} of this.controls.jobs.values()){
      assert(!this.limits.day&&!(this.limits.tool&&s.tool===tool)&&!(this.limits.task&&s.id===id),'Chờ chi phí phiên đang chạy')
    }
  }
  owns(id){return this.plans.some(p=>!idle(p)&&p.items.some(i=>i.id===id&&i.state!=='done'))}
  async command(b,cards){
    if(b.action==='limits'){
      const l=b.limits
      assert(l&&typeof l.strict==='boolean'&&['day','task','tool'].every(k=>Number.isFinite(l[k])&&l[k]>=0&&l[k]<=1e7),'Hạn mức không hợp lệ')
      this.limits={day:l.day,task:l.task,tool:l.tool,strict:l.strict}
    }else if(b.action==='launch'){
      const {ids,runner,parallel,maxFix,goal}=b
      assert(Array.isArray(ids)&&ids.length&&ids.length<=100&&new Set(ids).size===ids.length,'Chọn 1–100 mã khác nhau')
      assert(Object.hasOwn(this.controls.runners,runner)&&number(parallel,3)&&parallel&&number(maxFix,3),'Công cụ hoặc giới hạn không hợp lệ')
      assert(typeof goal==='string'&&goal.length<=600,'Mục tiêu tối đa 600 ký tự')
      const items=ids.map(id=>{
        const c=cards.find(c=>c.id===id)
        assert(/^(TASK|BUG)-\d{3}$/.test(id)&&c&&c.actions.start.scope===b.scopes?.[id]&&!this.owns(id),'Phạm vi đã đổi hoặc trùng kế hoạch · '+id)
        assert(c.stage<3,'Thẻ đã triển khai · '+id)
        return {id,state:'waiting',step:'start',fixes:0,note:'Đang xếp lịch',revision:c.revision,path:c.actions.start.path}
      })
      this.plans.unshift({id:randomUUID(),runner,ids,parallel,maxFix,goal:goal.trim(),at:dated(),state:'running',items})
    }else{
      const p=this.plans.find(p=>p.id===b.id&&!idle(p))
      assert(p&&['hold','continue','cancel'].includes(b.action),'Không tìm thấy kế hoạch đang mở')
      p.state={hold:'paused',continue:'running',cancel:'stopped'}[b.action]
      if(b.action==='cancel')for(const i of p.items)if(i.state==='running'||i.state==='waiting'){
        this.release(i)
        i.state='hold'
        i.note='Đã huỷ kế hoạch. Phiên CLI hoặc lượt kiểm thử đang chạy (nếu có) vẫn tiếp tục tới khi xong, dừng phiên ở thẻ nếu cần.'
      }
      if(b.action==='continue')for(const i of p.items)if(i.state==='hold'&&!i.interrupted)i.state='waiting'
    }
    await this.save()
    return 'Đã lưu thay đổi'
  }
  async tick(cards){
    const before=JSON.stringify(this.plans)
    const occupied=new Set(this.plans.flatMap(p=>p.items.filter(i=>i.state==='running').map(i=>i.id)))
    for(const p of this.plans){
      if(idle(p))continue
      const ordered=[...p.items].sort((a,b)=>Number(b.state==='running')-Number(a.state==='running'))
      for(const i of ordered){
        const c=cards.find(c=>c.id===i.id)
        const hold=note=>{this.release(i);i.state='hold';i.note=note}
        const fix=note=>{
          if(i.fixes>=p.maxFix)return hold('Đạt giới hạn sửa · '+note)
          i.step='fix';i.note=note;i.feedback=note;i.state='waiting'
        }
        if(!c||c.revision!==i.revision){hold('Phiếu thay đổi. Cần lập lại kế hoạch.');continue}
        if(i.state==='running'){
          if(i.step==='test'){
            const check=this.tests.get(i.key)
            if(!check){hold('Mất kết quả kiểm thử');continue}
            if(!check.result){i.note=check.note;continue}
            this.tests.delete(i.key)
            const {ok,blocked,note}=check.result
            if(!ok){blocked?hold(note):fix(note);continue}
            i.state='waiting';i.step='review';i.note=note
          }else{
            const s=c.sessions.find(x=>x.key===i.key)
            if(!s||s.stuck){i.note='Chờ xác nhận phiên, thiếu tín hiệu';continue}
            if(!s.stop){i.note=s.paused?'Phiên đang tạm dừng':s.note;continue}
            if(s.failed||!s.verdict){hold('CLI lỗi hoặc thiếu kết luận. Kiểm tra phiên.');continue}
            if(['FAIL','REQUEST CHANGES','NEEDS-FIX'].includes(s.verdict)){fix(s.finding||s.verdict);continue}
            if(!['PASS','APPROVE'].includes(s.verdict)){hold(s.finding||s.verdict);continue}
            if(i.step==='review'){
              i.state='done';i.step='pr';i.note='Đã kiểm thử và review. Chờ duyệt PR.'
              i.draft=['(app) '+i.id+' · '+c.title,'Nhánh '+s.branch,'Flutter analyze và test --coverage đạt','Review '+s.verdict,'Worktree '+i.path].join('\n')
              continue
            }
            i.state='waiting';i.step='test';i.note='Chờ kiểm thử'
          }
        }
        if(i.state!=='waiting'||p.state!=='running')continue
        if(p.items.filter(x=>x.state==='running').length>=p.parallel||this.controls.jobs.size+this.tests.size>=3)continue
        if(c.conflicts.some(x=>x.active||occupied.has(x.id))){i.note='Chờ giải phóng tệp chung';continue}
        if(c.sessions.some(x=>x.live||x.paused)){i.note='Chờ phiên khác';continue}
        if(i.step==='start'&&(!c.ready||c.actions.start.reason)){i.note=c.actions.start.reason||c.reasons?.[0]||'Chưa sẵn sàng';continue}
        if(c.stage===7||c.blocks.length||c.deps.some(d=>!cards.some(k=>k.id===d&&k.stage===7))||c.id.startsWith('TASK')&&c.review!=='PASS'){hold('Kiểm tra lại điều kiện triển khai');continue}
        if(i.step==='test'){
          const key=randomUUID()
          const test={note:'Đang kiểm thử'}
          this.tests.set(key,test)
          this.verify({path:i.path,branch:'app/kanban/'+i.id.toLowerCase(),progress:n=>{test.note=n}})
            .then(result=>{test.result=result},()=>{test.result={ok:false,blocked:true,note:'Không chạy được kiểm thử'}})
          i.key=key
        }else{
          try{
            this.check(i.id,p.runner)
            i.key=await this.controls.act(c,{id:i.id,action:i.step,runner:p.runner},{plan:p.id,path:i.path,feedback:i.step==='fix'?i.feedback:'',goal:p.goal})
            if(i.step==='fix')i.fixes++
          }catch(e){hold(e.code?'Kiểm tra Git, CLI và worktree':e.message);continue}
        }
        i.state='running';occupied.add(i.id)
        i.note='Đang chạy · '+i.step
      }
      if(p.items.every(i=>i.state==='done'))p.state='done'
      else if(p.items.every(i=>i.state==='done'||i.state==='hold'))p.state='paused'
    }
    if(before!==JSON.stringify(this.plans))await this.save()
  }
}
