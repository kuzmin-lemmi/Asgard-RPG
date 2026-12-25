importScripts('wasmoon.js')
onmessage = async ({data}) => {
  try {
    const engine = await new wasmoon.LuaFactory(new URL('glue.wasm',location.href).href)
      .createEngine({injectObjects:false, enableProxy:false, traceAllocations:true})
    engine.global.setMemoryMax(16*1024*1024)
    engine.global.set('source',data.code)
    engine.global.set('stdin',data.input)
    const text = await engine.doString(`
      local output, count = {}, 0
      local lines = (stdin .. "\\n"):gmatch("([^\\n]*)\\n")
      local function write(...)
        for i=1,select("#",...) do
          local value=tostring(select(i,...))
          count=count+#value+1
          if count>32000 then error("Слишком много вывода") end
          output[#output+1]=value
        end
      end
      local env={math=math,string=string,table=table,utf8=utf8,
        type=type,tostring=tostring,tonumber=tonumber,pairs=pairs,ipairs=ipairs,
        next=next,select=select,error=error,assert=assert,pcall=pcall,
        io={write=write,read=function(fmt)
          local s=lines()
          if fmt=="*n" or fmt=="n" then return tonumber(s) end
          return s
        end},
        print=function(...)
          for i=1,select("#",...) do
            if i>1 then write("\\t") end
            write((select(i,...)))
          end
          write("\\n")
        end}
      local fn,err=load(source,"@main.lua","t",env)
      if not fn then error(err,0) end
      fn()
      return table.concat(output)
    `)
    postMessage({text})
  } catch(e) { postMessage({error:e.message}) }
}
