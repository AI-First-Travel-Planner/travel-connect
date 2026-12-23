import test from 'node:test'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {board} from './board.mjs'

test('tìm bỏ dấu, lọc, xem thẻ và thoát ký tự HTML trong tín hiệu', async()=>{
  const code=readFileSync(new URL('index.html',import.meta.url),'utf8').split('<script>')[1].split('</script>')[0]
  const els={}
  const document={querySelector:key=>els[key]??={value:'',children:Array.from({length:8},()=>({offsetLeft:0})),showModal(){this.open=true}}}
  const cards=board({files:[{name:'TASK-032.md',text:'# TASK-032: Địa điểm'},{name:'TASK-033.md',text:'# TASK-033: Ghim'}],
    signals:[{id:'TASK-032',stage:4,tool:'<img>',model:'Model',at:Date.now()}]})
  runInNewContext(code,{document,fetch:async()=>({ok:true,json:async()=>({cards,at:1,warnings:[]})}),setInterval(){}})
  await new Promise(resolve=>setImmediate(resolve))
  assert.equal(els['#total'].textContent,'2 / 2 thẻ')
  els.input.value='dia diem'
  els.input.oninput()
  assert.equal(els['#total'].textContent,'1 / 2 thẻ')
  els['#lanes'].onclick({target:{closest:()=>({dataset:{id:'TASK-032'}})}})
  assert.match(els['#detail'].innerHTML,/&lt;img&gt;/)
  assert.doesNotMatch(els['#detail'].innerHTML,/<img>/)
  els['#filters'].onclick({target:{dataset:{filter:'Cần xử lý'}}})
  assert.equal(els['#total'].textContent,'0 / 2 thẻ')
  assert.match(els['#lanes'].innerHTML,/Không tìm thấy thẻ/)
  assert.equal((els['#lanes'].innerHTML.match(/<section/g)||[]).length,0)
})

test('điều phối hiển thị quan hệ, chi phí, xác nhận trước khi gửi lệnh',async()=>{
  const code=readFileSync(new URL('index.html',import.meta.url),'utf8').split('<script>')[1].split('</script>')[0]
  const els={}
  const document={querySelector:key=>els[key]??={value:'',children:[],showModal(){this.open=true}}}
  const cards=board({files:[{name:'TASK-033.md',text:'# TASK-033: Ghim'}]})
  const c=cards[0]
  Object.assign(c,{questions:['Chốt <script>?'],deps:['TASK-032'],answers:[],actions:{start:{runner:'Claude',model:'Astra',path:'abc'}},
    conflicts:[{id:'TASK-021',files:['x.dart'],active:true}],timeline:[{at:1,text:'Bắt đầu'}],
    sessions:[{tool:'Claude',key:'one',stuck:true,tokens:300,usd:0.02}]})
  let confirmed=false
  const sent=[]
  const ctx={document,fetch:async(url,opts)=>{
    if(url==='/action')sent.push(opts)
    return {ok:true,json:async()=>({cards,at:1,warnings:[],csrf:'a',runners:['Claude'],message:'OK'})}
  },setInterval(){},confirm:()=>confirmed,prompt:()=>'Đồng ý'}
  runInNewContext(code,ctx)
  await new Promise(resolve=>setImmediate(resolve))
  ctx.show(c.id)
  for(const label of ['TASK-032','x.dart','300 token','0.02','Bắt đầu','Chốt &lt;script&gt;?','Astra'])assert.ok(els['#detail'].innerHTML.includes(label),label)
  await ctx.act({action:'approve',question:c.questions[0]})
  assert.equal(sent.length,0)
  confirmed=true
  await ctx.act({action:'approve',question:c.questions[0]})
  assert.equal(sent[0].headers['x-kanban-token'],'a')
  assert.deepEqual(JSON.parse(sent[0].body),{id:c.id,action:'approve',question:c.questions[0],note:'Đồng ý'})
  els['#freeze'].onclick()
  assert.equal(els['#freeze'].textContent,'Bật cập nhật')
  for(const view of ['decide','next','agents','usage','risk','graph','board']){
    els['#views'].onclick({target:{closest:()=>({dataset:{view}})}})
    assert.equal(els['#lanes'].hidden,view!=='board')
  }
})

test('mở chế độ điều phối, giữ giới hạn và chỉ nhận dải mã có thực',async()=>{
  const html=readFileSync(new URL('index.html',import.meta.url),'utf8')
  assert.match(html,/src="\/mission.js"/)
  const els={}
  const document={querySelector:key=>els[key]??={value:'',children:[],showModal(){this.open=true}}}
  const cards=['TASK-028','TASK-029'].map(id=>({id,title:'Hành trình',sessions:[],stage:1,trees:[],prs:[],blocks:[],actions:{start:{scope:'abc'}}}))
  const calls=[]
  const window={visualView:{render:(area,data,v)=>calls.push(v)},projectView:{render:(area,data,v)=>calls.push(v)}}
  const ctx={document,window,fetch:async()=>({ok:true,json:async()=>({cards,at:1,warnings:[],runners:['Codex'],mission:{plans:[],limits:{day:5,task:1,tool:2,strict:true},spend:[],alerts:[]}})}),setInterval(){}}
  runInNewContext(readFileSync(new URL('mission.js',import.meta.url),'utf8'),ctx)
  runInNewContext(html.split('<script>')[1].split('</script>')[0],ctx)
  await new Promise(resolve=>setImmediate(resolve))
  for(const v of ['features','qa','health','brief','chat','history','auto'])ctx.go(v)
  assert.deepEqual(calls,['features','qa','health','brief','chat','history'])
  assert.match(els['#panel'].innerHTML,/TASK-028/)
  ctx.go('budget')
  assert.match(els['#panel'].innerHTML,/value="5"/)
  assert.deepEqual([...window.missionView.parse('TASK-028..029',cards)],cards.map(c=>c.id))
  assert.throws(()=>window.missionView.parse('TASK-028..030',cards))
  assert.throws(()=>window.missionView.parse('TASK-029..028',cards))
})
