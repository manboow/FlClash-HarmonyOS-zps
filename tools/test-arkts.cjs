// Node 24+. The only production code loaded is the indicated local source.
const { stripTypeScriptTypes } = require('node:module')
const { readFileSync } = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const { test } = require('node:test')
const root = path.join(process.argv[2] || '../FlClash-ohos', 'ohos/entry/src/main/ets')
function load(file, name, env = {}) {
  const code = readFileSync(path.join(root, file + '.ets'), 'utf8')
    .replace(/^import [^']*'[^']+'\r?$/gm, '').replace(/export (default )?/g, '')
  return Function(...Object.keys(env), stripTypeScriptTypes(code, {mode:'transform'}) + '\nreturn ' + name)(...Object.values(env))
}
const quiet = { log(){}, error(){}, warn(){} }
function network() {
  const handlers = {}, delayed = new Map()
  let nets = [], id = 0, fail = false
  const NetBearType = { BEARER_WIFI:1, BEARER_CELLULAR:2, BEARER_VPN:3 }
  const connection = { NetBearType, getDefaultNetSync:()=>nets[0] || {netId:0}, getAllNetsSync:()=>nets,
    getNetCapabilitiesSync:n=>n, getConnectionPropertiesSync:n=>n,
    createNetConnection:()=>({on:(k,f)=>{handlers[k]=f}, register:f=>f(), unregister:f=>f()}) }
  const Network = load('models/Network','Network')
  const Manager = load('managers/NetworkManager','NetworkManager',{ connection, Network, console:quiet,
    setTimeout:(f,ms)=>{delayed.set(++id,[f,ms]); return id}, clearTimeout:i=>delayed.delete(i) })
  const mgr = new Manager(), events=[]
  const emit = (netId,bearer,dns='1.1.1.1') => {
    const net = {netId,bearerTypes:[bearer],dnses:dns?[{address:dns},{address:dns}]:[]}
    nets=[net]; handlers.netAvailable(net)
  }
  return { mgr, handlers, delayed, emit, events, failing:v=>fail=v,
    init: async()=>{ await mgr.subscribe(async (dns,c)=>{ events.push([dns,c]); if(fail)throw Error('offline') }); await mgr.pendingUpdate },
    tick: async ms=>{assert.equal(delayed.size,1); const [i,[fn,delay]]=[...delayed][0]; assert.equal(delay,ms); delayed.delete(i); fn(); await mgr.pendingUpdate} }
}
test('Wi-Fi loss and cellular arrival coalesce, identical DNS still resets once',async()=>{
  const x=network(); await x.init(); x.emit(1,1); await x.tick(500)
  x.handlers.netLost({netId:1}); x.emit(2,2); await x.tick(500)
  x.emit(2,2); await x.tick(500)
  assert.deepEqual(x.events,[[['1.1.1.1:53'],false],[['1.1.1.1:53'],true]])
})
test('VPN ignored, empty DNS still tracks interface, recovery resets once',async()=>{
  const x=network(); await x.init(); x.emit(1,1,''); await x.tick(500)
  x.emit(8,3); await x.tick(500); x.handlers.netLost({netId:1}); await x.tick(500)
  x.emit(2,2,''); await x.tick(500)
  assert.deepEqual(x.events,[[[],false],[[],false],[[],true]])
})
test('DNS only, IPv6, duplicate addresses',async()=>{
  const x=network(); await x.init(); x.emit(1,1); await x.tick(500)
  x.emit(1,1,'2001:db8::1'); await x.tick(500)
  assert.deepEqual(x.events.at(-1),[['[2001:db8::1]:53'],false])
})
test('failed updates back off and stop, new events recover',async()=>{
  const x=network(); await x.init(); x.failing(true); x.emit(1,1)
  for(const delay of [500,1000,3000,10000]) await x.tick(delay)
  assert.equal(x.delayed.size,0); assert.equal(x.events.length,4)
  x.failing(false); x.emit(1,1); await x.tick(500); assert.equal(x.events.length,5)
  x.failing(true); x.emit(2,2); await x.tick(500); await x.mgr.unsubscribe()
  x.emit(4,1); assert.equal(x.delayed.size,0)
})
test('only one network RPC in flight',async()=>{
  const x=network(); let release, calls=0
  const block=new Promise(r=>release=r)
  await x.mgr.subscribe(async()=>{calls++;await block})
  x.emit(1,1); const first=x.mgr.refresh(); await new Promise(setImmediate)
  x.emit(2,2); const second=x.mgr.refresh(); await new Promise(setImmediate)
  assert.equal(calls,1); release(); await Promise.all([first,second]); assert.equal(calls,2)
})
