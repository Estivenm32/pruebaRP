import http from 'node:http';
import {readFile} from 'node:fs/promises';
import {resolve,extname,sep} from 'node:path';
const root=resolve(import.meta.dirname);const types={'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.pdf':'application/pdf'};
http.createServer(async(req,res)=>{try{const url=new URL(req.url,'http://localhost');const path=resolve(root,'.'+(url.pathname==='/'?'/index.html':decodeURIComponent(url.pathname)));if(!path.startsWith(root+sep)||!types[extname(path)]){res.writeHead(404).end();return;}const body=await readFile(path);res.writeHead(200,{'Content-Type':types[extname(path)]});res.end(body);}catch{if(!res.headersSent)res.writeHead(404);res.end();}}).listen(5173,'127.0.0.1',()=>console.log('Radiopolis: http://localhost:5173'));
