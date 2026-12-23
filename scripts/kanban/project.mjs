import {readFile,writeFile,stat,mkdir,readdir,unlink} from 'node:fs/promises'
import {join} from 'node:path'
import {gzipSync,gunzipSync} from 'node:zlib'
import {createHash} from 'node:crypto'

const day=at=>new Date(at+7*3600000).toISOString().slice(0,10)
const cache=new Map()
const moduleOf=path=>{
  const p=path.replaceAll('\\','/').match(/(?:^|\/)(?:lib|test)\/(?:features\/)?([^/]+)\//)
  return p?.[1]||'root'
}
async function scan(root){
  const existing=cache.get(root)
  if(existing&&Date.now()-existing.at<120000)return existing
  const map=new Map()
  function group(path){
    const name=moduleOf(path)
    if(!map.has(name))map.set(name,{name,files:0,tests:0,lines:0,hits:0,debt:[]})
    return map.get(name)
  }
  const missing=[]
  for(const dir of ['lib','test']){
    const paths=await readdir(join(root,dir),{recursive:true}).catch(()=>{missing.push(dir);return []})
    const dart=paths.filter(p=>p.endsWith('.dart')&&!/\.(?:g|freezed|mocks)\.dart$/.test(p))
    for(let i=0;i<dart.length;i+=12){
      await Promise.all(dart.slice(i,i+12).map(async name=>{
        const path=dir+'/'+name.replaceAll('\\','/')
        if(dir==='test'){if(path.endsWith('_test.dart'))group(path).tests++;return}
        const m=group(path)
        m.files++
        const text=await readFile(join(root,path),'utf8').catch(()=>{missing.push(path);return ''})
        text.split('\n').forEach((line,j)=>{
          if(/\/\/.*\b(?:TODO|FIXME|HACK)\b/i.test(line))m.debt.push(path+':'+(j+1))
        })
      }))
    }
  }
  const file=join(root,'coverage/lcov.info')
  const raw=await readFile(file,'utf8').catch(()=>'')
  const at=raw?(await stat(file).catch(()=>null))?.mtimeMs:null
  const measured=new Map()
  let path
  for(const row of raw.split(/\r?\n/)){
    if(row.startsWith('SF:'))path=row.slice(3).replaceAll('\\','/')
    if(row==='end_of_record')path=null
    const match=row.match(/^DA:(\d+),(\d+)/)
    if(!path||!match)continue
    const key=path+':'+match[1],m=group(path)
    if(!measured.has(key)){m.lines++;measured.set(key,false)}
    if(+match[2]>0&&!measured.get(key)){m.hits++;measured.set(key,true)}
  }
  const modules=[...map.values()].sort((a,b)=>a.name.localeCompare(b.name))
  const percent=(hits,lines)=>lines?Math.round(1000*hits/lines)/10:null
  const sum=k=>modules.reduce((n,m)=>n+m[k],0)
  for(const m of modules)m.percent=percent(m.hits,m.lines)
  const result={at:Date.now(),modules,missing,coverageAt:at,percent:percent(sum('hits'),sum('lines'))}
  cache.set(root,result)
  return result
}
const archives=new Map()
async function remember(store,snapshot){
  const dir=join(store,'project-history')
  let items=archives.get(store)
  if(!items){
    await mkdir(dir,{recursive:true})
    items=(await readdir(dir)).filter(f=>/^\d{13}-[a-f0-9]{20}\.gz$/.test(f)).sort().reverse()
    archives.set(store,items)
  }
  const raw=JSON.stringify(snapshot)
  const hash=createHash('sha256').update(raw).digest('hex').slice(0,20)
  const now=Date.now()
  if(!items[0]?.endsWith(hash+'.gz')||day(+items[0].slice(0,13))!==day(now)){
    const file=Math.max(now,(+items[0]?.slice(0,13)||0)+1)+'-'+hash+'.gz'
    await writeFile(join(dir,file),gzipSync(raw),{flag:'wx'})
    items.unshift(file)
    // Keep detailed checkpoints and at least one daily sample for older days.
    const days=new Set()
    const retained=[]
    for(const name of items){
      const date=day(+name.slice(0,13))
      if(retained.length<240||(!days.has(date)&&days.size<90)){
        retained.push(name);days.add(date)
      }else await unlink(join(dir,name)).catch(()=>{})
    }
    items=retained
    archives.set(store,items)
  }
  return items.map(f=>({at:+f.slice(0,13)}))
}
export async function projectData({root,store,cards,history=[],merged='',commits='',changes={}}){
  const now=Date.now()
  const health=await scan(root)
  const git=[...new Set((merged+'\n'+commits).split('\n').filter(Boolean))].map(line=>{
    const [stamp,...rest]=line.split('\t')
    return {at:Date.parse(stamp),text:rest.join(' ')}
  }).filter(e=>Number.isFinite(e.at))
  const decisions=history.filter(e=>e.kind==='answer').map(e=>({at:e.at,text:e.id+' · '+e.question+' → '+e.note}))
  const events=[...git,...decisions].sort((a,b)=>b.at-a.at)
  const ids=list=>list.map(c=>c.id)
  const done=cards.filter(c=>c.stage===7)
  const recent=done.filter(c=>{
    const at=Math.max(Date.parse(c.merge?.split('\t')[0])||0,...(c.prs||[]).filter(p=>!p.spec).map(p=>Date.parse(p.mergedAt)||0))
    return at>=now-7*86400000&&at<=now
  })
  const brief={
    date:day(now),done:done.length,recent:ids(recent),
    next:ids(cards.filter(c=>c.ready).sort((a,b)=>b.priority-a.priority)),
    decisions:ids(cards.filter(c=>c.questions?.length).sort((a,b)=>b.dependents.length-a.dependents.length)),
    stalled:ids(cards.filter(c=>c.sessions?.some(s=>s.stuck))),
    conflicts:ids(cards.filter(c=>c.conflicts?.some(x=>x.active))),
    bugs:ids(cards.filter(c=>c.id.startsWith('BUG-')&&c.stage!==7)),
    failed:ids(cards.filter(c=>c.prs?.some(p=>p.state==='OPEN'&&p.checks?.some(v=>['FAILURE','FAILED','ERROR','TIMED_OUT'].includes(v)))))
  }
  const state={
    cards:cards.map(({id,title,stage,review,questions,answers,deps})=>({id,title,stage,review,questions,answers,deps})),
    changes,coverage:health.percent,lastCommit:git[0]?.text
  }
  const snapshots=await remember(store,state).catch(()=>[])
  return {brief,health,events:events.slice(0,1200),snapshots}
}
export async function projectRoute({req,res,store}){
  const url=new URL(req.url,'http://localhost')
  const send=(code,data)=>res.writeHead(code,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify(data))
  const at=url.searchParams.get('at')
  const name=archives.get(store)?.find(f=>f.slice(0,13)===at)
  if(req.method==='GET'&&url.pathname==='/project/snapshot'&&name){
    try{
      const raw=await readFile(join(store,'project-history',name))
      return send(200,JSON.parse(gunzipSync(raw)))
    }catch{}
  }
  return send(404,{message:'Không tìm thấy mốc đã lưu'})
}
