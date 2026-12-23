// Only declared prerequisites form graph edges. Parallel file notes are advisory.
const unique=values=>[...new Set(values)]
const keys=text=>text.match(/\bTASK-\d{3}\b/g)||[]
const cleanPath=p=>p.trim().replaceAll('\\','/').replace(/^\.\//,'')

function readEdges(files){
  const incoming=new Map()
  function add(target,source){
    if(!incoming.has(target))incoming.set(target,new Set())
    incoming.get(target).add(source)
  }
  for(const {name,text} of files){
    if(name==='_MASTER-PLAN.md'){
      for(const row of text.split(/\r?\n/)){
        const columns=row.split('|').map(x=>x.trim())
        if(!/^TASK-\d{3}$/.test(columns[1]))continue
        const tail=columns.at(-1)||columns.at(-2)
        for(const part of tail.split('·')){
          const list=part.trim().match(/^((?:TASK-)?\d{3}\b(?:,\s*(?:TASK-)?\d{3}\b)*)\s*(.*)$/)
          if(!list||/^\(file/i.test(list[2]))continue
          for(const n of list[1].match(/\d{3}/g))add(columns[1],'TASK-'+n)
        }
      }
      continue
    }
    if(!/^TASK-\d{3}\.md$/.test(name))continue
    const id=name.slice(0,-3)
    const header=text.replaceAll('*','')
    const chain=header.match(/^Chain:\s*(.+)$/im)?.[1]
    if(chain&&!/^none/i.test(chain)&&/→|->/.test(chain)){
      const order=chain.split(/→|->/).map(step=>keys(step)[0])
      for(let i=1;i<order.length;i++)if(order[i]&&order[i-1])add(order[i],order[i-1])
    }
    const deps=header.match(/^Dependencies:[ \t]*(.+)$/im)?.[1]||''
    for(const chunk of deps.split('·')){
      // A later task can be mentioned here as a consumer of this task.
      const match=chunk.trim().match(/^(phiếu này chặn )?(TASK-\d{3}(?:,\s*TASK-\d{3})*)\s*\(blocks\b/i)
      if(!match)continue
      const forward=match[1]||/—\s*(?:(?:hai|ba) )?phiếu sau\b/i.test(chunk)
      for(const other of keys(match[2]))forward?add(other,id):add(id,other)
    }
  }
  return incoming
}

function paths(text){
  const section=text.split(/^##\s+(?:12[.)]|Files to Create\/Modify)/im)[1]?.split(/^## /m)[0]||''
  return unique([...section.matchAll(/^\s*(?:[-*]|\d+\.|\|)\s*[\x60*]*((?:[\w.-]+\/)*[\w.-]+\.[\w]+)(?=[\x60*\s|]|$)/gm)]
    .map(m=>cleanPath(m[1])).filter(p=>!p.includes('../'))).sort()
}

function cycle(start,byId){
  const visited=new Set()
  function reaches(id){
    if(id===start.id)return true
    if(visited.has(id))return false
    visited.add(id)
    return byId.get(id)?.deps.some(reaches)
  }
  return start.deps.some(reaches)
}

function decisions(c){
  const pending=[...(c.blocks||[])]
  if(c.stage!==7){
    if(c.decision)pending.push(c.decision)
    if(['BLOCKED','NEEDS-FIX'].includes(c.review))pending.push(c.reviewNote||c.review)
    for(const pr of c.prs||[]){
      if(pr.state==='OPEN'&&pr.reviewDecision==='CHANGES_REQUESTED')pending.push('PR #'+pr.number+' cần chỉnh sửa theo review')
    }
  }
  return unique(pending.filter(Boolean))
}

export function enrich(cards,{files=[],changes={}}={}){
  const graph=readEdges(files)
  const sources=new Map(files.map(f=>[f.name,f.text]))
  const byId=new Map(cards.map(c=>[c.id,c]))
  const owners=new Map()
  const active=new Set()
  for(const c of cards){
    c.deps=[...(graph.get(c.id)||[])].sort()
    c.dependents=[]
    c.conflicts=[]
    c.planned=paths(sources.get(c.id+'.md')||'')
    c.questions=decisions(c)
    if(c.stage===7)continue
    const modified=(changes[c.id]||[]).map(cleanPath)
    if(modified.length||c.sessions?.some(s=>s.live))active.add(c.id)
    for(const path of unique([...c.planned,...modified])){
      const key=path.toLowerCase()
      if(!owners.has(key))owners.set(key,{path,ids:[]})
      owners.get(key).ids.push(c.id)
    }
  }
  const overlaps=new Map()
  for(const {path,ids} of owners.values()){
    for(const id of ids)for(const other of ids){
      if(id===other)continue
      const pair=id+'|'+other
      if(!overlaps.has(pair)){
        const conflict={id:other,files:[],active:active.has(other)}
        overlaps.set(pair,conflict)
        byId.get(id).conflicts.push(conflict)
      }
      overlaps.get(pair).files.push(path)
    }
  }
  for(const c of cards){
    for(const pre of c.deps)byId.get(pre)?.dependents.push(c.id)
  }
  for(const c of cards){
    c.dependents.sort()
    c.conflicts.sort((a,b)=>Number(b.active)-Number(a.active)||b.files.length-a.files.length||a.id.localeCompare(b.id))
    for(const conflict of c.conflicts)conflict.files.sort()
    const reasons=c.reasons=[]
    if(c.stage===7)reasons.push('Đã hoàn tất')
    else{
      if(!sources.has(c.id+'.md'))reasons.push('Chưa có phiếu')
      if(c.id.startsWith('TASK-')&&c.review!=='PASS')reasons.push('Chưa có kết luận PASS')
      if(c.questions.length)reasons.push('Còn nội dung cần xử lý')
      if(c.stage>=3||active.has(c.id))reasons.push('Đã bắt đầu hoặc đang có thay đổi')
      if(cycle(c,byId))reasons.push('Phụ thuộc vòng')
      for(const id of c.deps){
        if(!byId.has(id))reasons.push('Thiếu dữ liệu '+id)
        else if(byId.get(id).stage!==7)reasons.push('Chờ '+id)
      }
      for(const conflict of c.conflicts){
        if(conflict.active)reasons.push('Trùng '+conflict.files.length+' tệp với '+conflict.id+' đang hoạt động')
      }
    }
    c.ready=!reasons.length
    const downstream=c.dependents.filter(id=>byId.get(id).stage!==7).length
    c.priority=(c.ready?10000:0)+100*downstream-c.conflicts.length
  }
  return cards
}
