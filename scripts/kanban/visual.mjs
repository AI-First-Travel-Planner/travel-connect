import {readdir,readFile,lstat} from 'node:fs/promises'
import {existsSync} from 'node:fs'
import {basename,join,delimiter} from 'node:path'
import {promisify} from 'node:util'
import {execFile} from 'node:child_process'

const screenNames={
  '01':'home','05':'notifications','11':'trips','14':'privacy_sheet','22':'itinerary',
  '31':'trip_info','36':'me','39':'settings','47':'privacy','57':'detail','61':'planning',
  '62':'options','63':'itinerary','70':'intro','71':'auth','72':'forgot_password verify_email',
  '73':'profile','74':'account_delete'
}
const folder=root=>join(root,'specs/afp-design/app')
async function names(dir,recursive=false){
  try{return (await readdir(dir,{recursive})).map(s=>s.replaceAll('\\','/')).sort()}
  catch{return []}
}
const getText=path=>readFile(path,'utf8').catch(()=>'')
const cache=new Map()
async function scan(root){
  const design=folder(root)
  const [pages,images,dart,test,contents]=await Promise.all([
    names(join(design,'pages')),names(join(design,'exports/screens')),
    names(join(root,'lib/features'),true),names(join(root,'test'),true),
    getText(join(design,'pages/README.md'))
  ])
  const files=new Map()
  for(const name of [...pages,...images]){
    const m=name.match(/^rd-(\d{2})-[\w-]+\.(md|png)$/i)
    if(!m)continue
    if(!files.has(m[1]))files.set(m[1],{})
    files.get(m[1])[m[2]]=name
  }
  const testPaths=await Promise.all(test.filter(p=>p.endsWith('_test.dart')).map(async path=>({
    path,text:await getText(join(root,'test',path))
  })))
  return Promise.all([...files.entries()].sort().map(async ([n,{md,png}])=>{
    const id='RD-'+n
    const page=md?await getText(join(design,'pages',md)):''
    const title=page.match(/^#\s+RD-\d+\s*[·—:-]?\s*(.+)$/im)?.[1]?.trim()
      ||contents.split('\n').find(line=>line.includes(id))?.match(/\[([^\]]+)\]/)?.[1]||id
    const api=page.match(/^\|\s*Backend\s*\|\s*([^|\r\n]+)/im)?.[1]?.replaceAll('\x60','').trim()||''
    const stems=(screenNames[n]||'').split(' ').filter(Boolean).map(x=>x.endsWith('_sheet')?x:x+'_screen')
    const code=dart.filter(path=>stems.some(s=>basename(path)===s+'.dart')).map(p=>'lib/features/'+p)
    const tests=testPaths.filter(({path,text})=>new RegExp('\\b'+id+'(?!\\d)','i').test(text)||
      stems.some(s=>basename(path).startsWith(s+'_')||text.includes('/'+s+'.dart'))).map(t=>'test/'+t.path)
    const art=png?'/visual/'+id+'.png':null
    return {id,title,md:md||null,png,art,api,code,tests,partial:['14','22'].includes(n)}
  }))
}
function adbPath(){
  const dirs=[process.env.ANDROID_HOME,process.env.ANDROID_SDK_ROOT,
    process.env.LOCALAPPDATA&&join(process.env.LOCALAPPDATA,'Android/Sdk'),
    process.platform==='win32'&&'C:/Android/Sdk'].filter(Boolean)
  const paths=[...dirs.map(dir=>join(dir,'platform-tools')),...(process.env.PATH||'').split(delimiter).filter(Boolean)]
  return paths.map(dir=>join(dir,process.platform==='win32'?'adb.exe':'adb')).find(p=>existsSync(p))
}
async function screens(root){
  if(!cache.has(root)||Date.now()-cache.get(root).at>120000)
    cache.set(root,{at:Date.now(),value:scan(root)})
  return cache.get(root).value
}
export async function visualData({root,cards=[],files=[]}){
  const docs=new Map(files.map(f=>[f.name,f.text]))
  const rows=(await screens(root)).map(s=>{
    const evidence=new RegExp('\\b'+s.id+'(?!\\d)','i')
    const links=cards.filter(c=>{
      const text=docs.get(c.id+'.md')||''
      return evidence.test(c.title)||evidence.test(text.split('\n').filter(l=>/^# |^\| Task \/ Feature/.test(l)).join(' '))
    })
    return {...s,cards:links.map(c=>c.id),bugs:links.filter(c=>c.id.startsWith('BUG-')&&c.stage!==7).length}
  })
  return {screens:rows,adb:Boolean(adbPath())}
}
export function foreground(text){
  const focused=text.split('\n').filter(l=>l.includes('mCurrentFocus='))
  return focused.length===1&&/\s(vn\.travelconnect\.app(?:\.dev|\.staging)?)\/[\w.]+/.test(focused[0])
}
async function capture(){
  const exe=adbPath()
  if(!exe)throw Error()
  const run=async(...args)=>(await promisify(execFile)(exe,args,{windowsHide:true,encoding:'buffer',timeout:10000,maxBuffer:20*1024*1024})).stdout
  const serial=(await run('get-serialno')).toString().trim()
  if(!/^[\w.:-]+$/.test(serial)||serial==='unknown')throw Error()
  const onTop=async()=>foreground((await run('-s',serial,'shell','dumpsys','window','windows')).toString())
  if(!await onTop())throw Error()
  const image=await run('-s',serial,'exec-out','screencap','-p')
  if(!await onTop()||image.readUInt32BE()!==0x89504e47)throw Error()
  return image
}
export async function visualRoute({root,req,res}){
  const send=(status,body,type='text/plain; charset=utf-8')=>res.writeHead(status,{'Content-Type':type,'Cache-Control':'no-store','X-Content-Type-Options':'nosniff'}).end(body)
  if(req.method==='POST'&&req.url==='/visual/capture'){
    try{return send(200,await capture(),'image/png')}
    catch{return send(409,'Cần một thiết bị Android đã cấp quyền ADB, mở Travel Connect ở màn hình trước. Có thể chọn ảnh từ máy.')}
  }
  const id=req.url.match(/^\/visual\/(RD-\d{2})\.png$/)?.[1]
  if(id&&req.method==='GET'){
    const png=(await screens(root)).find(s=>s.id===id)?.png
    if(png){
      const path=join(folder(root),'exports/screens',png)
      try{if((await lstat(path)).isFile())return send(200,await readFile(path),'image/png')}catch{}
    }
  }
  return send(404,'Không có ảnh')
}
