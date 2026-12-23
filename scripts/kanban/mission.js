// Classic script. The dashboard owns polling, auth and card navigation.
window.missionView=(()=>{
 const state={pending:false,message:'',error:false}
 const styles='<style>'+[
  '#panel .mission{max-width:1240px;margin:auto}',
  '.mission .split{display:grid;grid-template-columns:minmax(270px,2fr) minmax(300px,3fr);gap:20px;align-items:start}',
  '.mission article{margin-bottom:16px}.mission h2{font-size:17px;margin:0 0 8px}',
  '.mission label{font-weight:600;display:block;margin-top:16px;min-width:0}',
  '.mission :is(input,select,textarea){width:100%;display:block;margin-top:6px;padding:8px 12px;font:inherit;font-weight:400;border:1px solid #bcccca;border-radius:6px;color:var(--ink);background:white}',
  '.mission textarea{resize:vertical;min-height:68px}.mission input[type=checkbox]{width:auto;display:inline;margin-right:8px;accent-color:var(--leaf)}',
  '.mission .fields{display:grid;grid-template-columns:1fr 1fr;gap:12px}',
  '.mission small{display:block;margin-top:6px}.mission .primary{margin-top:20px;width:100%;padding:12px}',
  '.mission .actions{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px}.mission .line{padding:12px 0;border-top:1px solid var(--line)}',
  '.mission pre{white-space:pre-wrap;word-break:break-word}.mission progress{width:100%;accent-color:var(--leaf);height:10px}',
  '.mission .flash:not(:empty){padding:12px 16px;margin-bottom:16px;border-radius:6px;background:var(--mint);color:var(--deep)}',
  '.mission .flash.bad:not(:empty){background:#ffece1;color:#8a3718}.mission [data-card]{font:13px Consolas,monospace;color:var(--leaf);font-weight:600}',
  '.mission .summary{display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:12px}',
  '@media(max-width:880px){#panel .mission .split{display:block}}'
 ].join('')+'</style>'
 const options=(max,min)=>Array.from({length:max-min+1},(_,i)=>'<option>'+String(i+min)+'</option>').join('')
 function parse(value,cards){
   const ids=new Set()
   for(const word of value.toUpperCase().trim().split(/[\s,;]+/)){
     const match=word.match(/^(TASK|BUG)-(\d{3})(?:(?:\.\.|-|–)(?:\1-)?(\d{3}))?$/)
     if(!match)throw Error('Cần mã dạng TASK-028, BUG-007 hoặc TASK-028..044.')
     const [,kind,start,end=start]=match
     if(+start>+end)throw Error('Mã cuối phải lớn hơn hoặc bằng mã đầu.')
     for(let n=+start;n<=+end;n++){
       const id=kind+'-'+String(n).padStart(3,'0')
       if(!cards.some(c=>c.id===id))throw Error('Chưa có thẻ '+id+'.')
       ids.add(id)
     }
   }
   return [...ids]
 }
 function form(view,data,esc){
   if(view==='budget'){
     const l=data.mission.limits
     const field=(key,title)=>'<label>'+title+'<input name="'+key+'" type="number" step="0.01" min="0" required value="'+esc(l[key]??0)+'"></label>'
     return '<h2>Giới hạn chi tiêu</h2><p>Nhập số tiền theo USD. Đặt 0 để bỏ giới hạn.</p>'+
       field('day','Toàn dự án mỗi ngày')+field('task','Mỗi thẻ')+field('tool','Mỗi công cụ')+
       '<label><input type="checkbox" name="strict" '+(l.strict?'checked':'')+'>Chặn khi thiếu chi phí</label>'+
       '<p class="muted">Codex không báo chi phí. Khi bật mục này và có hạn mức ngày, một lượt Codex chưa rõ phí sẽ chặn lượt mới đến hết ngày.</p>'+
       '<small>Áp dụng khi có hạn mức. Hệ thống chỉ chặn lượt mới. Lượt đang chạy có thể vượt mức.</small><button class="primary">Lưu ngân sách</button>'
   }
   const ready=data.cards.filter(c=>c.ready&&!c.actions?.start?.reason).sort((a,b)=>b.priority-a.priority)
   return '<h2>Giao việc theo nhóm</h2><p>Chọn việc và giới hạn số lượt. Chỉ chạy sau khi bạn xác nhận.</p>'+
     '<label>Mục tiêu<textarea name="goal" maxlength="300" required placeholder="Hoàn thiện lịch trình và kiểm tra các thay đổi"></textarea></label>'+
     '<label>Thẻ công việc<textarea name="ids" required placeholder="TASK-028..044, BUG-007"></textarea></label>'+
     '<div class="actions">'+ready.slice(0,6).map(c=>'<button type="button" data-add="'+esc(c.id)+'" title="'+esc(c.title)+'">+ '+esc(c.id)+'</button>').join('')+'</div>'+
     '<small data-preview>Nhập từng mã hoặc dải mã. Thẻ chưa đủ điều kiện có thể phải chờ.</small>'+
     '<label>Công cụ<select name="runner" required>'+data.runners.map(r=>'<option>'+esc(r)+'</option>').join('')+'</select></label>'+
     '<div class="fields"><label>Phiên song song<select name="parallel">'+options(3,1)+'</select></label><label>Vòng sửa tối đa<select name="maxFix">'+options(3,0)+'</select></label></div>'+
     '<small>Đặt số vòng sửa bằng 0 để tắt tự sửa. Mỗi lượt chạy model có thể phát sinh phí.</small>'+
     '<button class="primary" '+(data.runners.length?'':'disabled')+'>Xem lại và chạy</button>'+
     (!data.runners.length?'<p>Chưa tìm thấy CLI.</p>':'')
 }
 const names={waiting:'Đang chờ',running:'Đang chạy',paused:'Tạm dừng',stopped:'Đã dừng',hold:'Cần kiểm tra',done:'Hoàn thành',test:'Kiểm thử',review:'Review',pr:'Bản nháp PR',start:'Triển khai',fix:'Sửa lỗi'}
 function plan(p,esc){
   const items=p.items||[]
   const done=items.filter(x=>x.state==='done').length
   const btn=(action,label)=>'<button data-plan="'+esc(p.id)+'" data-command="'+action+'">'+label+'</button>'
   return '<article><div class="summary"><strong>'+esc(p.goal)+'</strong><span class="tag">'+esc(names[p.state]||p.state)+'</span></div>'+
     '<small>'+esc(p.runner)+' · '+esc(p.parallel)+' phiên · tối đa '+esc(p.maxFix)+' vòng sửa · '+done+'/'+items.length+' thẻ</small>'+
     '<progress aria-label="Thẻ hoàn thành" max="'+Math.max(1,items.length)+'" value="'+done+'"></progress>'+
     items.map(item=>'<div class="line"><div class="row"><button data-card="'+esc(item.id)+'">'+esc(item.id)+'</button><span>'+esc(names[item.step]||item.step)+'</span><span class="tag '+(item.state==='hold'?'warn':'')+'">'+esc(names[item.state]||item.state)+'</span></div>'+
       '<small>Đã sửa '+esc(item.fixes||0)+' vòng</small>'+(item.note?'<p>'+esc(item.note)+'</p>':'')+
       (item.draft?'<details><summary>Xem bản nháp PR</summary><pre>'+esc(item.draft)+'</pre></details>':'')+'</div>').join('')+
     (['running','paused'].includes(p.state)?'<div class="actions">'+(p.state==='running'?btn('hold','Tạm dừng nhóm'):btn('continue','Tiếp tục nhóm'))+btn('cancel','Dừng nhóm')+'</div>':'')+'</article>'
 }
 function status(view,m,esc){
   const alerts=(m.alerts||[]).map(a=>'<div class="flash bad">'+esc(a)+'</div>').join('')
   if(view==='budget')return alerts+'<article><h2>Chi tiêu đã ghi nhận</h2><p>Chi phí thiếu dữ liệu không được tính vào tổng.</p>'+
     (m.spend.map(s=>{
       const fraction=s.limit?s.usd/s.limit:0
       return '<div class="line"><div class="row"><strong>'+esc(s.name)+'</strong><span class="tag '+(fraction>=1?'red':fraction>=.8?'warn':'')+'">'+
         (s.unknown&&!s.usd?'Chưa rõ':'$'+Number(s.usd).toFixed(4))+' / '+(s.limit?'$'+esc(s.limit):'Không giới hạn')+'</span></div>'+
         (s.limit?'<progress aria-label="Chi tiêu" value="'+Math.min(1,fraction)+'"></progress>':'')+
         (s.unknown?'<small>'+esc(s.unknown)+' phiên chưa có chi phí</small>':'')+'</div>'
     }).join('')||'<p>Chưa nhận số liệu từ các phiên.</p>')+'<button data-go="usage">Xem chi phí theo thẻ</button></article>'
   return alerts+'<article><h2>Quy trình tự động</h2><p>Triển khai → flutter analyze → flutter test --coverage → review → bản nháp PR.</p>'+
     '<p>Tự sửa trong giới hạn đã chọn. Không tự push hoặc merge. Dừng nhóm chỉ ngăn lượt mới.</p>'+
     '<div class="actions"><button data-go="agents">Phiên làm việc</button><button data-go="budget">Kiểm tra ngân sách</button></div></article>'+
     (m.plans.map(p=>plan(p,esc)).join('')||'<p class="empty">Chưa có nhóm việc nào.</p>')
 }
 function render(area,data,view,{esc,post,load,show,go}){
   const m=data.mission
   if(!m){area.textContent='Đang chờ dữ liệu điều phối.';return}
   if(!area.querySelector?.('form')){
     area.innerHTML=styles+'<div class="mission"><div class="flash" role="status"></div><div class="split"><article><form>'+form(view,data,esc)+'</form></article><div class="results">'+status(view,m,esc)+'</div></div></div>'
   }
   const f=area.querySelector?.('form')
   if(!f)return
   const box=area.querySelector('.results')
   const prior=[...box.querySelectorAll('details')].map(d=>d.open)
   box.innerHTML=status(view,m,esc)
   box.querySelectorAll('details').forEach((d,i)=>d.open=!!prior[i])
   function flash(msg,bad=false){
     const el=area.querySelector('[role=status]')
     if(!el)return
     el.textContent=msg
     el.classList.toggle('bad',bad)
   }
   async function send(body,confirmText){
     if(state.pending||!confirm(confirmText))return
     state.pending=true
     flash('Đang gửi…')
     try{
       const message=await post(body)
       await load()
       flash(message)
     }catch(e){flash(e.message,true)}
     finally{state.pending=false}
   }
   f.oninput=()=>{
     if(view!=='auto')return
     const preview=f.querySelector('[data-preview]')
     try{
       const ids=parse(f.elements.ids.value,data.cards)
       const ready=ids.filter(id=>data.cards.find(c=>c.id===id)?.ready).length
       preview.textContent=ids.length+' thẻ đã chọn · '+ready+' sẵn sàng'
     }catch(e){preview.textContent=e.message}
   }
   f.onsubmit=e=>{
     e.preventDefault()
     const v=new FormData(f)
     if(view==='budget'){
       const limits={day:+v.get('day'),task:+v.get('task'),tool:+v.get('tool'),strict:v.has('strict')}
       return send({action:'limits',limits},'Lưu giới hạn mới cho các lượt tiếp theo? Giá trị 0 bỏ giới hạn.')
     }
     try{
       const goal=v.get('goal').trim()
       if(!goal)throw Error('Cần nhập mục tiêu.')
       const ids=parse(v.get('ids'),data.cards)
       const scopes=Object.fromEntries(ids.map(id=>[id,data.cards.find(c=>c.id===id).actions.start.scope]))
       const body={action:'launch',goal,ids,runner:v.get('runner'),parallel:+v.get('parallel'),maxFix:+v.get('maxFix'),scopes}
       return send(body,[goal,ids.join(', '),body.runner+' · '+body.parallel+' phiên song song · tối đa '+body.maxFix+' vòng sửa',
         'Cho phép chỉnh sửa, kiểm thử, review và tự sửa trong phạm vi trên. Có thể phát sinh phí. Không tự push hoặc merge.'].join('\n'))
     }catch(error){flash(error.message,true)}
   }
   area.onclick=e=>{
     const button=e.target.closest('button')
     if(!button)return
     const d=button.dataset
     if(d.go)go(d.go)
     if(d.card)show(d.card)
     if(d.add){
       const field=f.elements.ids
       field.value=[field.value.trim(),d.add].filter(Boolean).join(', ')
       f.oninput()
     }
     if(d.command)send({action:d.command,id:d.plan},d.command==='continue'?'Tiếp tục nhóm đã chọn? Các lượt tiếp theo có thể phát sinh phí.':'Ngăn lượt mới của nhóm? Các phiên đang chạy cần dừng riêng.')
   }
 }
 return {render,parse}
})()

