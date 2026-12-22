#!/usr/bin/env node
import { createInterface } from "node:readline";
import * as mm from "../npm/moonmark.mjs";
const tools=[
 {name:"render_chat",description:"Safely render untrusted Markdown (GFM, raw HTML escaped, dangerous links dropped)",inputSchema:{type:"object",properties:{markdown:{type:"string"}},required:["markdown"]}},
 {name:"html_to_markdown",description:"Convert HTML to Markdown",inputSchema:{type:"object",properties:{html:{type:"string"}},required:["html"]}},
 {name:"lint",description:"Lint Markdown (7 rules)",inputSchema:{type:"object",properties:{markdown:{type:"string"}},required:["markdown"]}},
 {name:"toc",description:"Table of contents from Markdown headings",inputSchema:{type:"object",properties:{markdown:{type:"string"}},required:["markdown"]}},
 {name:"config_convert",description:"Convert YAML/TOML/JSON config",inputSchema:{type:"object",properties:{input:{type:"string"},from:{type:"string",enum:["yaml","toml","json"]},to:{type:"string",enum:["yaml","toml","json"]}},required:["input","from","to"]}}];
function call(name,a={}){ switch(name){
 case "render_chat": return mm.renderChat(a.markdown||"");
 case "html_to_markdown": return mm.htmlToMarkdown(a.html||"");
 case "lint": return mm.lint(a.markdown||"");
 case "toc": return mm.toc(a.markdown||"");
 case "config_convert": return mm.configConvert(a.input||"",a.from,a.to);
 default: throw new Error("unknown tool "+name); } }
const rl=createInterface({input:process.stdin});
rl.on("line",line=>{ if(!line.trim())return; let req; try{req=JSON.parse(line)}catch{return}
 const send=o=>process.stdout.write(JSON.stringify(o)+"\n");
 if(req.method==="initialize") send({jsonrpc:"2.0",id:req.id,result:{protocolVersion:req.params?.protocolVersion||"2024-11-05",capabilities:{tools:{}},serverInfo:{name:"moonmark",version:"0.36.0"}}});
 else if(req.method==="tools/list") send({jsonrpc:"2.0",id:req.id,result:{tools}});
 else if(req.method==="tools/call"){ try{ const text=call(req.params.name,req.params.arguments);
   send({jsonrpc:"2.0",id:req.id,result:{content:[{type:"text",text}]}}); }
  catch(e){ send({jsonrpc:"2.0",id:req.id,result:{content:[{type:"text",text:String(e)}],isError:true}}); } }
 else if(req.id!==undefined) send({jsonrpc:"2.0",id:req.id,error:{code:-32601,message:"method not found"}});
});
