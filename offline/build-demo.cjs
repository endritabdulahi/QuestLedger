const fs=require('node:fs'),path=require('node:path');
const {execFileSync}=require('node:child_process');
const root=path.resolve(__dirname,'..');
const lua=process.env.LUA_BIN || (process.platform==='win32'?path.join(root,'runtime','lua51.exe'):'lua');
const snapshots=JSON.parse(execFileSync(lua,['offline/scenario.lua','--export'],{cwd:root,maxBuffer:24*1024*1024,encoding:'utf8'}));
if(Object.keys(snapshots).length!==768)throw Error('Incomplete scenarios');
const html=fs.readFileSync(path.join(__dirname,'demo.html'),'utf8').replace('<script>',()=>'<script>\nconst classroomRoutes='+JSON.stringify(snapshots)+';\n');
fs.writeFileSync(path.join(root,'Open-Demo.html'),html);

