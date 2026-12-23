;(function(){
  let selected='',threshold=32,mode='all',latest=null,version=0
  const session=new Map()
  const css='<style>.rd-map{display:grid;gap:12px;grid-template-columns:repeat(auto-fill,minmax(min(100%,340px),1fr))}.rd-map article{padding:16px}.rd-map p,.rd-qa p{font-size:13px}.rd-map strong{font-size:16px}.rd-map .rd-summary{display:grid;grid-template-columns:76px 1fr;gap:16px;align-items:start}.rd-map img{display:block;width:76px;border:1px solid var(--line);border-radius:6px}.rd-map button,.rd-qa button{font-size:13px}.rd-head,.rd-links{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:12px 0}.rd-head select,.rd-head input{width:auto;max-width:100%;padding:8px}.rd-links button{padding:4px 8px;color:var(--leaf)}.rd-qa .rd-panes{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}.rd-panes figure{margin:0;padding:12px;background:white;border-radius:8px}.rd-panes canvas{display:block;max-width:100%;max-height:63vh;margin:auto}.rd-panes figcaption{font-weight:600;margin-bottom:12px}.rd-qa output{display:block;padding:12px 0;color:var(--deep)}@media(max-width:720px){.rd-qa .rd-panes{grid-template-columns:1fr}} </style>'
  function diff(a,b,limit){
    let changed=0
    for(let i=0;i<a.length;i+=4){
      if(Math.max(Math.abs(a[i]-b[i]),Math.abs(a[i+1]-b[i+1]),Math.abs(a[i+2]-b[i+2]))>limit){
        changed++
        b[i]=255;b[i+1]=Math.round(b[i+1]*.2);b[i+2]=Math.round(b[i+2]*.2)
      }
    }
    return changed
  }
  const norm=s=>s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replaceAll('đ','d')
  function render(area,data,view,{show,go,esc,csrf,query=''}){
    const visual=data.visual||{screens:[]}
    const screens=visual.screens
    const cards=s=>s.cards.map(id=>'<button data-rdlink="'+esc(id)+'">'+esc(id)+'</button>').join('')
    const count=s=>s.code.length?(s.partial?'UI một phần':'Có tệp UI'):'Chưa xác định UI'
    const results=s=>session.get(s.id)
    const report=s=>results(s)?results(s).pct+'% điểm ảnh khác · ngưỡng '+results(s).threshold:'Chưa so ảnh trong phiên'
    function link(e){
      const b=e.target.closest('[data-rdlink]')
      if(b)show(b.dataset.rdlink)
    }
    if(view==='features'){
      version++
      const matches=s=>norm([s.id,s.title,s.cards.join(' '),s.code.join(' '),s.api].join(' ')).includes(norm(query.trim()))
      const filters={all:['Tất cả',()=>true],ui:['Có tệp UI',s=>s.code.length],missing:['Chưa rõ UI',s=>!s.code.length],bugs:['Có lỗi mở',s=>s.bugs],qa:['Đã so ảnh',results]}
      const subset=screens.filter(matches)
      const rows=subset.filter(filters[mode][1])
      const choices=Object.entries(filters).map(([k,[label,f]])=>'<button data-filter-rd="'+k+'" class="'+(k===mode?'primary':'')+'">'+label+' '+subset.filter(f).length+'</button>').join('')
      const list=rows.map(s=>{
        const evidence=(title,arr)=>arr.length?'<details><summary>'+title+' · '+arr.length+'</summary>'+arr.map(x=>'<p>'+esc(x)+'</p>').join('')+'</details>':''
        return '<article><div class="rd-summary">'+(s.art?'<img loading="lazy" alt="'+esc(s.id)+'" src="'+esc(s.art)+'">':'<span>Thiếu ảnh</span>')+
          '<div><span class="code">'+esc(s.id)+'</span><br><strong>'+esc(s.title)+'</strong><p>'+count(s)+' · '+(s.tests.length?s.tests.length+' tệp test':'Chưa rõ test')+'</p><p>'+(s.bugs?s.bugs+' lỗi mở · ':'')+report(s)+'</p>'+
          (s.art?'<button data-compare="'+esc(s.id)+'">So ảnh</button>':'')+'</div></div>'+
          '<p>Backend theo thiết kế · '+esc(s.api||'Chưa có thông tin')+'</p>'+
          evidence('Mã giao diện',s.code)+evidence('Kiểm thử liên quan',s.tests)+'<div class="rd-links">'+cards(s)+'</div></article>'
      }).join('')
      const html=css+'<p>Đối chiếu mục lục RD, mã màn hình và tham chiếu trong test. Có tệp chưa xác nhận tính năng hoàn tất, backend đã nối hay test đã đạt.</p><div class="rd-head">'+choices+'</div><div class="rd-map">'+(list||'<p>Không có màn hình phù hợp.</p>')+'</div>'
      if(area.rdHtml!==html||!area.querySelector('.rd-map'))area.innerHTML=html
      area.rdHtml=html
      area.onclick=e=>{
        const b=e.target.closest('button')
        if(!b)return
        if(b.dataset.compare){selected=b.dataset.compare;go('qa')}
        else if(b.dataset.filterRd){mode=b.dataset.filterRd;render(area,data,view,{show,go,esc,csrf,query})}
        else link(e)
      }
      return
    }
    const options=screens.filter(s=>s.art)
    if(!options.length){area.textContent='Chưa có ảnh mẫu trong specs/afp-design/app/exports/screens.';return}
    const row=options.find(s=>s.id===selected)||options[0]
    selected=row.id
    const signature=JSON.stringify([selected,visual.adb,csrf,row.cards,options.map(s=>s.id)])
    if(area.rdSignature===signature&&area.querySelector('.rd-qa'))return
    area.rdSignature=signature
    const serial=++version
    area.innerHTML=css+'<div class="rd-qa"><div class="rd-head"><select aria-label="Màn hình RD">'+options.map(s=>'<option value="'+esc(s.id)+'" '+(s===row?'selected':'')+'>'+esc(s.id+' · '+s.title)+'</option>').join('')+'</select>'+
      '<label>Ảnh ứng dụng <input type="file" accept="image/png,image/jpeg,image/webp"></label><button data-adb '+(visual.adb?'':'disabled')+'>Chụp Android</button></div>'+
      '<p>'+(visual.adb?'':'Chưa tìm thấy ADB. ')+'Ảnh so sánh chỉ nằm trong bộ nhớ tab. Chọn ảnh không có dữ liệu nhạy cảm. Ảnh thực tế được co về kích thước mẫu.</p>'+
      '<div class="rd-head"><label>Ngưỡng lệch RGB <input type="range" min="0" max="255" value="'+threshold+'"> <b>'+threshold+'</b></label><button data-clear>Xóa ảnh thực tế</button></div>'+
      '<output role="status">Đang đọc mẫu…</output><div class="rd-panes">'+['Thiết kế','Ứng dụng','Vùng khác biệt'].map(label=>'<figure><figcaption>'+label+'</figcaption><canvas hidden></canvas></figure>').join('')+'</div><div class="rd-links">'+cards(row)+'</div></div>'
    const get=q=>area.querySelector('.rd-qa '+q)
    const out=get('output'),pane=Array.from(area.querySelectorAll('.rd-panes canvas'))
    const ready=()=>serial===version&&area.contains(out)
    let reference,request=0
    function draw(canvas,img){
      canvas.width=reference.width;canvas.height=reference.height;canvas.hidden=false
      const ctx=canvas.getContext('2d',{willReadFrequently:true})
      ctx.fillStyle='white';ctx.fillRect(0,0,canvas.width,canvas.height)
      ctx.drawImage(img,0,0,canvas.width,canvas.height)
      return ctx
    }
    function compare(){
      if(!ready()||!reference)return
      if(!latest||latest.id!==row.id){
        out.textContent='Chọn ảnh ứng dụng cùng màn hình để so sánh.'
        pane.slice(1).forEach(c=>{c.width=0;c.hidden=true})
        return
      }
      const img=latest.image,w=reference.width,h=reference.height
      const sample=pane[0].getContext('2d').getImageData(0,0,w,h)
      const actual=draw(pane[1],img).getImageData(0,0,w,h)
      const pct=(100*diff(sample.data,actual.data,threshold)/(w*h)).toFixed(2)
      draw(pane[2],img).putImageData(actual,0,0)
      session.set(row.id,{pct,threshold})
      const ratio=Math.abs((img.width/img.height)/(w/h)-1)
      out.textContent=report(row)+' · '+img.width+'×'+img.height+' → '+w+'×'+h+'. Điểm đỏ vượt ngưỡng ở ít nhất một kênh. '+(ratio>.01?'Khác tỷ lệ khung hình, kết quả có thể lệch. ':'')+'Cần kiểm tra trực quan.'
    }
    async function accept(load){
      const nonce=++request
      out.textContent='Đang đọc ảnh…'
      try{
        const blob=await load()
        if(!blob||blob.size>20*1024*1024||!['image/png','image/jpeg','image/webp'].includes(blob.type))throw Error('Chọn PNG, JPEG hoặc WebP dưới 20 MB.')
        const image=await createImageBitmap(blob)
        if(!ready()||nonce!==request){image.close();return}
        if(image.width*image.height>24000000){image.close();throw Error('Ảnh vượt quá 24 megapixel.')}
        latest?.image.close();latest={id:row.id,image}
        compare()
      }catch(e){if(ready()&&nonce===request)out.textContent=e.message}
    }
    get('select').onchange=e=>{selected=e.target.value;render(area,data,view,{show,go,esc,csrf,query})}
    get('[type=file]').onchange=e=>{const f=e.target.files[0];if(f)accept(()=>f)}
    get('[type=range]').oninput=e=>{threshold=Number(e.target.value);get('b').textContent=threshold;compare()}
    area.onclick=e=>{
      link(e)
      if(e.target.closest('[data-clear]')){
        request++
        if(latest?.id===row.id){latest.image.close();latest=null}
        session.delete(row.id);get('[type=file]').value='';compare()
      }
      if(e.target.closest('[data-adb]')&&confirm('Chụp toàn bộ màn hình thiết bị Android đang mở Travel Connect? Ẩn thông báo và dữ liệu riêng trước khi chụp.')){
        accept(async()=>{
          const r=await fetch('/visual/capture',{method:'POST',headers:{'Content-Type':'application/json','x-kanban-token':csrf},body:'{}'})
          if(!r.ok)throw Error(await r.text())
          return r.blob()
        })
      }
    }
    fetch(row.art).then(r=>r.blob()).then(b=>createImageBitmap(b)).then(img=>{
      if(!ready()){img.close();return}
      reference=img;draw(pane[0],img);compare()
    }).catch(()=>{if(ready())out.textContent='Không đọc được ảnh mẫu.'})
  }
  window.visualView={render,diff}
})()
