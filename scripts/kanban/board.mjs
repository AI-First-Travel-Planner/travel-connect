export function ids(text=''){
  const found=new Set()
  for(const [,type,start,end] of text.toUpperCase().matchAll(/\b(TASK|BUG)-(\d{3})\b(?:\s*(?:→|–|…|-|\.\.\.)\s*(?:\1-)?(\d{3})\b)?/g)){
    const last=end && +end>=+start && end-start<100 ? +end : +start
    for(let i=+start;i<=last;i++) found.add(type+'-'+String(i).padStart(3,'0'))
  }
  return [...found]
}
export function board({files=[],journals=[],trees=[],merged='',commits='',prs=[],signals=[],blockers=''}){
  const all=new Map()
  function card(id,stage=0,at){
    if(!all.has(id)) all.set(id,{id,stage:0,title:'',blocks:[],trees:[],prs:[],sessions:[],notes:[],at:0})
    const c=all.get(id)
    c.stage=Math.max(stage,c.stage)
    c.at=Math.max(c.at,Number(at)||Date.parse(at)||0)
    return c
  }
  for(const {name,text,at,tree} of files){
    if(name==='_MASTER-PLAN.md'){
      for(const [,id,title] of text.matchAll(/^\| (TASK-\d{3}) \| ([^|]+)/gm)) card(id).title||=title.trim()
      continue
    }
    const [id]=ids(name)
    if(!id) continue
    const c=card(id,1,at)
    c.title=text.match(/^#\s+(.+)/m)?.[1].replace(/^(TASK|BUG)-\d+\s*[:·—-]?\s*/,'')||c.title
    if(tree) c.specTree=tree
    c.source=name
    if(id.startsWith('BUG')){
      c.notes=text.split(/\r?\n/).filter(l=>/^- (Còn lại|Tạm khoá|Kiểm thử|Test|Review)|flutter test|review.*APPROVE/i.test(l)).slice(-5)
      if(c.notes.some(l=>/review.*(APPROVE|REQUEST CHANGES|BLOCK)/i.test(l)))card(id,5)
    }
  }
  for(const row of blockers.split('\n')){
    const [,key,type,date,issue,affected,owner,state]=row.split('|').map(x=>x.trim())
    if(!key?.startsWith('B-')||!state?.startsWith('Mở')) continue
    for(const id of ids(affected))card(id).blocks.push([key,type,issue,owner,state].join(' · '))
  }
  for(const {name,text,at} of journals){
    let current
    const primary=ids(name)[0]
    for(const line of text.replaceAll('*','').split(/\r?\n/)){
      if(line.startsWith('#'))current=line.match(/^#+\s+Task-review (TASK-\d{3})/i)?.[1]
      function review(id,result,detail){
        const c=card(id,2,at)
        c.review=result
        c.reviewAt=at
        c.reviewNote=detail.slice(0,600)
        c.journal=name
      }
      for(const [,id,result,detail] of line.matchAll(/(TASK-\d{3})(?: lần \d+)?(?: \(\d+\/\d+\))?\s*:?\s+(PASS|NEEDS-FIX|BLOCKED)\b([^·]*)/g))
        review(id,result,result+detail)
      const result=line.match(/^- Lần \d+:\s*(PASS|BLOCKED|NEEDS-FIX)/)?.[1]
      if(current&&result)review(current,result,line)
      const verdict=line.match(/Verdict:\s*(PASS|BLOCKED|NEEDS-FIX)/i)
      if(primary&&verdict)review(primary,verdict[1].toUpperCase(),line)
      if(primary && /review|test|kiểm thử|chờ (?:Sang|chốt)/i.test(line)){
        const c=card(primary,0,at)
        c.notes=[...c.notes,line.slice(0,350)].slice(-4)
        c.journal=name
      }
      if(/chờ Sang|chờ (?:chọn|chốt)/i.test(line)){
        const targets=ids(line)
        if(targets.length===1)card(targets[0]).decision=line.slice(0,400)
      }
    }
  }
  for(const tree of trees) for(const id of ids(tree.branch)){
    const c=card(id,tree.spec||tree.draft?1:3)
    c.trees.push(tree)
  }
  for(const [log,done] of [[commits,false],[merged,true]]){
    for(const line of log.split('\n')){
      const [,date,kind,id,title]=line.match(/^([^\t]+)\t(feat|fix|test)\(((?:TASK|BUG)-\d{3})\):\s*(.+)/)||[]
      if(!id||done&&kind==='test')continue
      if(!done&&all.get(id)?.commit)continue
      const c=card(id,done?7:kind==='test'?4:3,date)
      c.title||=title
      if(done)c.merge||=line
      else c.commit||=line
    }
  }
  for(const pr of prs){
    const list=ids(pr.title)
    if(!list.length)list.push(...ids(pr.headRefName))
    if(!list.length&&!pr.spec&&pr.state==='OPEN')list.push('PR-'+pr.number)
    for(const id of list){
      const c=card(id,pr.spec?2:pr.state==='MERGED'?7:6,pr.updatedAt)
      c.prs.push(pr)
      c.title||=pr.title
    }
  }
  for(const s of signals){
    const c=card(s.id,0,s.at)
    c.sessions.push({...s,live:s.live??(!s.stop&&Date.now()-s.at<900000)})
  }
  for(const c of all.values()){
    const app=c.prs.filter(p=>!p.spec)
    const lastMerge=Math.max(Date.parse(c.merge?.split('\t')[0])||0,...app.filter(p=>p.state==='MERGED').map(p=>Date.parse(p.mergedAt||p.updatedAt)||0))
    if(app.some(p=>p.state==='OPEN'&&Date.parse(p.updatedAt)>lastMerge))c.stage=6
    c.sessions.sort((a,b)=>b.at-a.at)
    const live=c.sessions.find(s=>s.live)
    if(live&&c.stage<6)c.stage=live.stage
    if(c.specTree)c.trees.push(c.specTree)
    c.title||='Chưa có tiêu đề'
    c.alert=c.blocks.length>0||c.stage!==7&&(['BLOCKED','NEEDS-FIX'].includes(c.review)||!!c.decision)
  }
  return [...all.values()].sort((a,b)=>a.id.localeCompare(b.id))
}
