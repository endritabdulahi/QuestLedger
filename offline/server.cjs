const http=require('node:http');
const path=require('node:path');
const fs=require('node:fs');
const {execFile,spawn}=require('node:child_process');
const root=path.resolve(__dirname,'..');
const lua=process.env.LUA_BIN || (process.platform==='win32'?path.join(root,'runtime','lua51.exe'):'lua');
const places=['Gate','Abbey','Eagan','Clearing','Camp','Mine'];
const server=http.createServer((req,res)=>{
  const url=new URL(req.url,'http://localhost');
  if(url.pathname==='/'){res.setHeader('Content-Type','text/html; charset=utf-8');return res.end(fs.readFileSync(path.join(__dirname,'demo.html')));}
  if(url.pathname!=='/route'){res.writeHead(404);return res.end();}
  const place=url.searchParams.get('from')||'Gate',stages=(url.searchParams.get('stages')||'111').split('');
  const method=url.searchParams.get('method')||'atlas';
  if(!places.includes(place)||stages.length!==3||!stages.every(v=>/^[1-4]$/.test(v))||!['atlas','exact'].includes(method)){res.writeHead(400);return res.end('Unknown scenario');}
  execFile(lua,['offline/scenario.lua',place,...stages,method],{cwd:root,timeout:5000,windowsHide:true},(err,stdout)=>{
    if(err){res.writeHead(500);return res.end('Lua runtime unavailable. See README.md.');}
    res.setHeader('Content-Type','application/json');res.end(stdout);
  });
});
server.listen(Number(process.env.PORT||0),'127.0.0.1',()=>{
  const url='http://127.0.0.1:'+server.address().port;
  console.log('QuestLedger demo: '+url+'  (Ctrl+C to stop)');
  if(process.argv.includes('--open')&&process.platform==='win32')spawn('explorer.exe',[url],{windowsHide:true});
});
