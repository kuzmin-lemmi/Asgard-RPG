// The stage is drawn at its native pixel resolution. Combat state lives in game.js.
const canvas=document.querySelector('canvas'), c=canvas.getContext('2d')
c.imageSmoothingEnabled=false
const ridge=new Image()
ridge.src='ridge.png'
const reduce=matchMedia('(prefers-reduced-motion: reduce)')
const ink='#06141e', shadow='#102432', steel='#36566a', ice='#83b2c2', light='#d1f6fa'
const copper='#975838', rust='#593b33', gold='#ffc06b', cyan='#4df8ff'
function rect(color,x,y,w,h){
  c.fillStyle=color;c.fillRect(Math.round(x),Math.round(y),w,h)
}
// Integer scanlines keep small armor edges and silhouettes crisp.
function shape(color,...v){
  const ys=v.filter((_,i)=>i%2)
  for(let y=Math.min(...ys);y<Math.max(...ys);y++){
    const xs=[]
    for(let i=0,j=v.length-2;i<v.length;j=i,i+=2){
      if((v[i+1]>y)!==(v[j+1]>y))
        xs.push(Math.round(v[i]+(y-v[i+1])*(v[j]-v[i])/(v[j+1]-v[i+1])))
    }
    xs.sort((a,b)=>a-b)
    for(let i=0;i<xs.length;i+=2)rect(color,xs[i],y,xs[i+1]-xs[i],1)
  }
}
function oval(color,x,y,w,h){
  for(let dy=-h;dy<=h;dy++){
    const r=Math.round(w*Math.sqrt(1-dy*dy/(h*h)))
    rect(color,x-r,y+dy,2*r+1,1)
  }
}
function shine(x,y,r,color){
  const g=c.createRadialGradient(x,y,0,x,y,r)
  g.addColorStop(0,color);g.addColorStop(1,color+'00')
  rect(g,x-r,y-r,r*2,r*2)
}
function hero(t,punch){
  const breath=Math.round(Math.sin(t*3))
  // Boots, wrapped greaves and coat tails
  shape(ink,23,43,44,43,56,59,53,75,63,80,62,84,42,84,41,79,43,63,34,57,25,66,17,79,25,81,25,85,3,85,3,80,13,64)
  shape(steel,36,49,44,49,54,60,46,61,40,56)
  shape(shadow,21,49,36,52,22,65,17,64)
  shape(steel,19,62,25,62,15,77,11,76)
  shape(rust,13,70,21,71,18,74,12,73)
  rect(rust,45,65,8,3);rect(steel,44,69,7,6)
  rect(copper,44,65,5,1);rect(ice,46,60,7,1)
  shape(steel,46,78,52,77,60,81,51,80)
  rect('#627886',8,80,8,1)
  c.save();c.translate(0,breath)
  shape(ink,24,17,36,19,25,48,13,60,15,51,-3,63,3,53,-9,55,7,44,14,28)
  shape('#164151',23,20,20,34,9,47,-5,53,9,42)
  shape(steel,18,32,14,45,4,50)
  if(punch){
    shape(ink,39,20,75,22,82,18,91,22,92,32,78,35,42,34)
    rect(copper,45,24,36,7);rect('#efa760',52,24,26,2)
    rect(steel,68,22,10,11);rect(ice,70,23,2,9);rect(copper,80,22,9,10)
  }else{
  shape(ink,39,20,49,25,54,39,59,31,66,32,67,39,55,49,49,48,40,35)
  shape(copper,46,29,52,38,57,40,53,45,48,41)
  rect(rust,59,32,6,6);rect('#efa760',60,32,5,2)
  }
  shape(ink,21,19,33,12,46,21,49,30,42,45,46,51,27,54,18,49,22,37,15,30)
  shape('#243847',26,19,40,21,46,26,41,39,31,42,29,29)
  shape('#624232',26,39,45,24,46,28,30,42)
  shape(rust,22,42,42,43,42,47,21,46)
  rect(copper,34,43,6,4);rect(gold,36,43,2,2)
  // Head, hair, scarf
  shape(ink,27,15,27,4,34,1,44,3,49,7,45,9,47,14,45,15,44,21,35,19)
  shape('#b26940',34,10,43,7,46,14,44,15,43,19,39,19,34,16)
  shape('#e39a60',39,9,43,9,45,14,41,13,39,16)
  rect(ink,40,11,5,2);rect(gold,42,12,2,1);rect(rust,41,16,3,1)
  shape(ink,25,6,29,6,25,2,32,3,33,0,39,2,45,1,44,4,51,6,42,8,37,9,33,15,27,14)
  shape('#34505c',28,5,35,2,43,4,36,4,30,8)
  shape('#102e3a',19,17,31,14,44,21,38,26,25,21)
  shape('#416372',21,17,30,15,40,21,30,18)
  shape(gold,39,24,42,29,39,33,36,29)
  shine(39,29,8,'#ff912a');rect('#fff5b4',38,28,2,3)
  // Near shoulder, fist and lit wrist terminal
  shape(ink,18,24,29,23,29,37,37,40,43,39,47,44,43,49,33,49,17,43,15,34)
  shape('#925033',19,27,27,27,27,38,31,40,28,44,18,40)
  shape('#d58a55',21,29,26,30,25,38,21,36)
  shape(ink,13,28,17,21,25,18,31,20,33,26,26,31,16,32)
  shape(steel,15,28,20,21,27,20,31,25,24,28)
  shape(ice,16,26,20,21,27,20,29,22,22,22)
  shape(rust,16,29,25,28,31,25,29,28,18,31)
  rect(gold,21,28,2,1)
  shape(steel,28,43,32,37,40,40,37,48)
  shape(ice,29,41,32,37,40,40,34,39)
  rect(cyan,32,42,5,2);shine(34,43,6,'#08cdec')
  rect('#da9158',40,41,4,4);rect(rust,39,45,5,2)
  c.restore()
}
function joint(x,y,r){
  oval(ink,x,y,r+2,r+2);oval(steel,x,y,r,r)
  oval(shadow,x,y,r-2,r-2);rect(ice,x-2,y-r,4,1)
}
function drone(t,punch){
  for(const x of [25,57]){
    joint(x,61,9)
    shape(ink,x-6,64,x+8,63,x+11,80,x+6,84,x-18,84,x-17,78,x-8,73)
    rect(steel,x-6,68,12,9);rect(rust,x,68,6,8);rect(ice,x-6,69,2,6)
    rect(steel,x-14,78,13,2);rect(copper,x-11,80,5,1)
  }
  c.save();c.translate(0,Math.round(1.5*Math.sin(t*2.7)))
  joint(18,33,11)
  if(punch){
    rect(ink,-35,26,54,15);rect(steel,-34,28,48,9)
    rect(rust,-25,27,17,12);rect(ice,-24,27,15,2)
    joint(-33,33,9)
  }else{
  shape(ink,11,31,24,37,8,60,-2,67,-5,60)
  shape(steel,10,36,15,40,3,57,0,55)
  rect(rust,2,49,8,6)
  }
  shape(ink,14,24,36,14,63,24,61,46,53,61,30,64,16,51)
  shape('#375163',16,29,38,21,57,27,48,48,34,56,18,47)
  shape('#182e3b',16,32,36,39,53,30,50,48,36,57,18,48)
  shape(rust,16,29,25,29,37,34,47,29,44,34,35,38,20,34)
  joint(31,46,7)
  shine(31,46,12,'#08c9fa');rect(cyan,29,44,4,5);rect(light,30,45,2,2)
  rect(steel,32,57,15,2)
  // Rusted dome, binocular optics
  oval(ink,29,20,19,17);oval('#684437',29,18,17,14)
  oval('#93634a',27,16,15,12);oval('#384e55',25,16,13,12)
  shape(ice,13,12,20,5,30,4,22,7,18,11)
  shape(steel,24,5,33,7,41,17,37,23,35,14)
  oval(ink,23,22,13,10);oval('#152f3e',22,21,11,7)
  for(const x of [16,26]){
    oval(ink,x,20,4,5);shine(x,20,10,'#08d3f4')
    rect(cyan,x-2,18,4,5);rect(light,x-1,18,2,3)
  }
  joint(44,20,5)
  rect(steel,20,28,9,3)
  for(let i=0;i<4;i++)rect(ink,21+i*2,28,1,3)
  // Shoulder cap with faded red medical cross
  joint(59,34,14)
  shape(ink,42,26,48,18,61,15,72,21,78,32,68,40,53,40)
  shape('#87543c',44,26,50,20,61,17,71,23,74,31,66,37,54,36)
  shape('#425861',45,26,52,21,62,18,69,23,67,32,53,35)
  shape(ice,46,26,53,20,63,18,67,21,56,21)
  rect('#a74032',56,22,4,11);rect('#c35740',52,26,12,4)
  joint(70,49,9)
  shape(ink,63,43,77,44,81,58,77,68,63,69,58,57)
  shape(steel,61,48,75,45,79,57,75,62,63,63)
  shape(rust,63,51,73,48,74,60,65,61)
  rect(copper,63,51,9,2);rect(ice,64,47,10,2)
  for(let x=62;x<78;x+=6){
    shape(ink,x,62,x+5,62,x+5,69,x,76,x-2,74,x,68)
    rect(steel,x+1,65,2,6)
  }
  c.restore()
}
let seed=17
function rand(){seed=(seed*16807)%2147483647;return seed/2147483647}
const flakes=Array.from({length:115},()=>[rand()*384,rand()*144,8+rand()*22])
function scenery(t){
  rect('#1a3b4b',0,0,384,144)
  if(ridge.naturalWidth)c.drawImage(ridge,0,0)
  seed=271
  shine(168,101,108,'#72b6c6')
  for(let x=0;x<384;x+=7){
    const y=76+Math.floor(rand()*11+22*Math.sin(x/118))
    rect('#163140',x,y,7,120-y)
    rect('#345464',x,y,2,120-y)
    rect('#5c8798',x,y,7,1)
    if(rand()>.74)rect('#45a5b1',x+3,y+4,1,5)
  }
  shape('#527888',0,87,46,105,116,112,171,105,254,111,348,99,384,90,384,144,0,144)
  shape('#86aab6',0,117,129,111,198,112,294,109,384,117,384,144,0,144)
  for(let i=0;i<340;i++){
    const x=Math.floor(rand()*384),y=Math.floor(114+rand()*31)
    rect([ice,'#b3d5de','#577888','#668d9a'][i%4],x,y,Math.ceil(rand()*12),1)
  }
  for(let x=0;x<384;x+=4){
    const h=Math.round(rand()*6+9*Math.abs(x-192)/192)
    rect('#183444',x,144-h,4,h);rect('#375364',x,144-h,4,2)
  }
  for(const [x,y,s] of flakes)rect('#d6faff9e',(x+384-t*s*.6%384)%384,(y+t*s)%144,1,s>24?2:1)
}
let hit=null,frame=0,visible=false,lastDraw=0
function draw(time){
  frame=0
  if(!visible)return
  if(!reduce.matches&&time-lastDraw<(hit?30:60)){refresh();return}
  lastDraw=time
  const t=reduce.matches?0:time/1000
  scenery(t)
  const p=hit?Math.min(1,(time-hit.start)/hit.ms):1
  const left=hit?.actor==='hero'
  const dash=reduce.matches?0:Math.round(126*Math.sin(p*Math.PI)**3)
  const impact=p>.42&&p<.72&&!reduce.matches
  function actor(fn,x,attacking,dead){
    c.save()
    c.translate(x+(attacking?dash:impact&&!reduce.matches?6:0)*(fn===hero?1:-1),40)
    oval('#244252a8',34,83,44,5)
    if(dead){c.translate(0,62);c.scale(1,.26);c.globalAlpha=.6}
    if(!attacking&&impact)c.filter='brightness(1.8)'
    fn(t,attacking&&p>.31&&p<.65&&!reduce.matches)
    c.restore()
  }
  actor(hero,51,left,stage.result==='loss')
  actor(drone,253,!left,stage.result==='win')
  if(hit&&(p>.42||reduce.matches)){
    const x=left?270:104
    c.save();c.translate(x,79);c.scale(left?1:-1,1)
    if(impact){
      shine(0,0,33,left?'#31ecff':'#fe7431')
      shape(light,-44,23,-8,2,-14,-13,-3,-5,17,-29,5,-4,25,-7,4,1,10,17,-2,5)
      for(let i=0;i<15;i++)rect(i%2?gold:light,rand()*55-25,rand()*52-23,2,2)
    }
    c.restore()
    c.font='bold 15px monospace';c.textAlign='center'
    c.lineWidth=3;c.strokeStyle=ink;c.fillStyle=left?'#ffe9a7':'#ff9b88'
    const y=reduce.matches?33:Math.round(68-p*42)
    c.strokeText('−'+hit.damage,x,y);c.fillText('−'+hit.damage,x,y)
  }
  if(!reduce.matches)frame=requestAnimationFrame(draw)
}
function refresh(){
  if(visible&&!frame)frame=requestAnimationFrame(draw)
}
ridge.onload=refresh
export const stage={
  result:'',
  set visible(v){visible=v;refresh()},
  async strike(actor,damage){
    const ms=reduce.matches?180:760
    hit={actor,damage,ms,start:performance.now()}
    refresh()
    await new Promise(resolve=>setTimeout(resolve,ms))
    hit=null
    refresh()
  }
}
