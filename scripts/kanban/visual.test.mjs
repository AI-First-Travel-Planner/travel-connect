import test from 'node:test'
import assert from 'node:assert/strict'
import {visualData,visualRoute,foreground} from './visual.mjs'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {resolve} from 'node:path'
const root=resolve(import.meta.dirname,'../..')
test('real RD data, task and test evidence',async()=>{
  const data=await visualData({root,cards:[{id:'BUG-001',title:'RD-71b đăng nhập'}],files:[]})
  if(!data.screens.length)return
  const a=data.screens.find(x=>x.id==='RD-71')
  assert.equal(a.art,'/visual/RD-71.png')
  assert.ok(a.code.some(x=>x.endsWith('auth_screen.dart')))
  assert.ok(a.tests.length&&a.api.includes('GET'))
  assert.deepEqual(a.cards,['BUG-001'])
})
test('only allow foreground Travel Connect activity',()=>{
  assert.ok(foreground(' mCurrentFocus=Window{123 u0 vn.travelconnect.app.staging/.MainActivity}'))
  assert.ok(!foreground('mCurrentFocus=Window{123 u0 vn.travelconnect.app.evil/.MainActivity}'))
  assert.ok(!foreground('mCurrentFocus=Window{123 u0 com.other/.MainActivity}\nmFocusedApp=vn.travelconnect.app/.MainActivity'))
})
test('reject arbitrary image path',async()=>{
  const res={writeHead(status){this.status=status;return this},end(){}}
  await visualRoute({root,res,req:{method:'GET',url:'/visual/../secret.png'}})
  assert.equal(res.status,404)
})
test('diff marks divergent pixels only',()=>{
  const window={}
  runInNewContext(readFileSync(new URL('./visual.js',import.meta.url),'utf8'),{window})
  const a=[0,0,0,255,0,0,0,255],b=[4,5,6,255,128,0,0,255]
  const result=window.visualView.diff(a,b,10)
  assert.equal(result,1)
  assert.deepEqual(b.slice(0,4),[4,5,6,255])
  assert.ok(b[4]>128)
})
