const $ = id => document.getElementById(id)
const lesson = new URLSearchParams(location.search).get('lesson')
const lessons = {
  '1.5': `-- Пробуждение Асгарда
print("Система активна")
-- print("Дверь открыта")`,
  '2.1': `local name = "Наследник"
local health = 100
print("Имя:", name)
print("Здоровье:", health)`,
  '2.2': `io.write("Имя: ")
local name = io.read()
print(name)`,
  '2.3': 'avatar',
  '2.4': `local name = "Наследник"
print("Привет, " .. name .. "!")`,
  '3.1': `local player = {name = "Наследник", health = 100}
print(player.name, player.health)`,
  '3.2': `local health = 10
if health <= 0 then
    print("Поражение")
else
    print("Бой продолжается")
end`,
  '3.3': `local health = 30
while health > 0 do
    health = health - 10
    print(health)
end`,
  '3.6': 'arena'
}
const preset=Object.hasOwn(lessons,lesson)?lessons[lesson]:null
const fixedPage=preset && (['avatar','arena'].includes(preset)?preset:'terminal')
if(fixedPage){
  document.body.classList.add('lesson')
  document.body.dataset.lesson=lesson
  document.title=`Асгард · Урок ${lesson}`
  $('save').textContent='Сохранить аватара'
}
if(window.self!==window.top)document.body.classList.add('embedded')
const examples = [
`-- Протокол пробуждения
local name = "Наследник"
local health = 100

print("Система активна.")
print("Добро пожаловать, " .. name .. "!")
print("Здоровье: " .. health)`,
`-- Измени имя в поле ввода
local name = io.read()
io.write("Доступ разрешён: ", name)`,
`local health = 30
local damage = 8

while health > 0 do
    health = math.max(0, health - damage)
    print("Здоровье дрона:", health)
end
print("Победа!")`]
function highlight(text) {
  return text.replaceAll('&','&amp;').replaceAll('<','&lt;')
    .replace(/--[^\n]*|"[^"\n]*"|'[^'\n]*'|\b(?:local|while|do|end|if|then|else|break|false|true|and|or|for|in|return|function|print|io|math|\d+)\b/g,
      t=>`<i class="${t.startsWith('--')?'comment':/^["'\d]/.test(t)?'literal':'keyword'}">${t}</i>`)
}
const code=$('code')
function sync() {
  $('paint').scrollTo(code.scrollLeft,code.scrollTop)
  $('numbers').scrollTop=code.scrollTop
}
function paint(){
  $('paint').innerHTML=highlight(code.value)+'\n '
  $('numbers').textContent=code.value.split('\n').map((_,i)=>i+1).join('\n')+'\n '
  sync()
}
code.oninput=paint
code.onscroll=sync
let worker, timer
function finish({text,error}) {
  clearTimeout(timer)
  worker?.terminate()
  worker=null
  $('run').textContent='▶ Запустить'
  $('out').classList.toggle('error',!!error)
  $('out').textContent=error || text || 'Программа завершена без вывода.'
}
function run(){
  if(worker) return finish({text:'Выполнение остановлено.'})
  $('run').textContent='■ Остановить'
  $('out').textContent='Запуск Lua…'
  try {
    worker=new Worker('lua.js')
    worker.onmessage=e=>finish(e.data)
    worker.onerror=e=>finish({error:e.message||'Не удалось загрузить Lua.'})
    timer=setTimeout(()=>finish({error:'Превышено время выполнения. Проверь условие цикла.'}),5000)
    worker.postMessage({code:code.value,input:$('input').value})
  } catch(e){finish({error:e.message})}
}
function loadExample(){
  const i=$('example').selectedIndex
  code.value=fixedPage==='terminal'?preset:examples[i]
  $('input').value=i===1||lesson==='2.2'?'Каэлан':''
  paint()
  finish({text:'> Терминал готов. Запусти программу.'})
}
$('example').onchange=$('reset').onclick=loadExample
$('run').onclick=run
$('clear').onclick=()=>finish({text:'> '})
code.onkeydown=e=>{
  if((e.ctrlKey||e.metaKey)&&e.key==='Enter'){e.preventDefault();run()}
}
loadExample()

const initial={name:'Наследник',strength:1,tech:1,luck:1}
const labels={strength:'Сила',tech:'Техника',luck:'Удача'}
const balance=p=>13-p.strength-p.tech-p.luck
let player={...initial}
try {
  const p=JSON.parse(localStorage.asgardPart1)
  if(typeof p.name==='string' && p.name.trim() && p.name.length<=24 &&
    Object.keys(labels).every(k=>Number.isInteger(p[k])&&p[k]>=1)&&balance(p)>=0)player=p
}catch{}
let draft={...player}
$('name').value=draft.name
for(const [k,label] of Object.entries(labels)){
  const line=document.createElement('div')
  line.className='trait'
  line.innerHTML=`${label}<button aria-label="${label}: уменьшить">−</button><b id="${k}"></b><button aria-label="${label}: увеличить">+</button>`
  line.querySelectorAll('button').forEach((btn,i)=>btn.onclick=()=>{
    draft[k]+=i?1:-1
    render()
  })
  $('traits').append(line)
}
function render(){
  if(fixedPage==='avatar')$('save').textContent='Сохранить аватара'
  const left=balance(draft)
  for(const k in labels){
    $(k).textContent=draft[k]
    $(k).previousElementSibling.disabled=draft[k]<=1
    $(k).nextElementSibling.disabled=draft[k]>=11
  }
  $('badge').textContent=`Урон: ${draft.strength+draft.luck} · Сила + Удача`
  $('balance').classList.toggle('error',left<0)
  $('balance').textContent=left<0?`Резерв: ${left}. Верни лишние очки.`:`Свободно очков: ${left} из 10`
  $('save').disabled=left<0||!draft.name
  $('dossier').innerHTML=highlight(`local name = ${JSON.stringify(draft.name)}
local strength = ${draft.strength}
local tech = ${draft.tech}
local luck = ${draft.luck}
local skillPoints = ${left}`)
}
$('name').oninput=e=>{draft.name=e.target.value.trim();render()}
$('base').onclick=()=>{draft={...initial};$('name').value=draft.name;render()}
$('save').onclick=()=>{
  player={...draft}
  resetFight()
  try{
    localStorage.asgardPart1=JSON.stringify(player)
    if(fixedPage==='avatar')$('save').textContent='Аватар сохранён ✓'
  }catch{
    const message='Сохранено только до перезагрузки страницы.'
    log(message)
    if(fixedPage==='avatar')$('save').textContent=message
  }
  if(fixedPage)return
  location.hash='arena'
}
render()

let hp,bot,ap,turn,queue,historyLines
function log(message){
  const item=document.createElement('div')
  item.textContent=`Ход ${turn}  ›  ${message}`
  $('log').prepend(item)
}
function draw(){
  $('hero').textContent=player.name
  $('hp').value=hp
  $('bot').value=bot
  $('life').textContent=`${hp} / 100 HP`
  $('enemy').textContent=`${bot} / 30 HP`
  $('ap').textContent=!hp?'Поражение':!bot?'Победа!':`Ход ${turn}   ·   ${'◆ '.repeat(ap)}${'◇ '.repeat(4-ap)} ОД`
  $('attack').disabled=$('pass').disabled=!hp||!bot||!!queue.length
  $('step').disabled=!queue.length
}
function resetFight(){
  hp=100;bot=30;ap=4;turn=1;queue=[]
  $('trace').textContent='-- Выбери действие.\n-- «Шаг» выполняет следующую строку.'
  $('log').textContent=$('hit').textContent=''
  log(`${player.name} выходит на арену. Урон за удар: ${player.strength+player.luck}.`)
  draw()
}
function hit(damage,target){
  $('hit').textContent='−'+damage
  $('hit').style.left=target
  $('hit').animate([{opacity:1,transform:'translateY(0)'},{opacity:0,transform:'translateY(-56px)'}],{duration:900})
}
function advance(){
  const [line,apply]=queue.shift()
  apply?.()
  $('trace').innerHTML=historyLines.map(s=>highlight(s)+'\n').join('')+
    `<mark>${highlight(line)}</mark>\n`+queue.map(([s])=>highlight(s)).join('\n')+
    `\n\n<span class="comment">-- Сила ${player.strength} + Удача ${player.luck} = ${player.strength+player.luck}\n-- HP: герой ${hp}, дрон ${bot} · ОД: ${ap}</span>`
  historyLines.push(line)
  draw()
}
function action(attack){
  historyLines=[]
  const damage=player.strength+player.luck
  if(attack){
    queue.push(['player.actionPoints = player.actionPoints - 2',()=>ap-=2],
      ['local damage = player.strength + player.luck'],
      ['enemy.health = math.max(0, enemy.health - damage)',()=>{
        bot=Math.max(0,bot-damage);hit(damage,'74%');log(`Удар по дрону: −${damage} HP.`)
      }])
    if(bot<=damage) queue.push(['enemy.isAlive = false',()=>log('Дрон повержен. Победа!')])
  } else queue.push(['break  -- завершить ход',()=>{log('Ход завершён.');ap=0}])
  if(!attack||(ap===2&&bot>damage)){
    queue.push(['local damage = enemy.damage'],
      ['player.health = math.max(0, player.health - damage)',()=>{
        hp=Math.max(0,hp-8);hit(8,'20%');log('Ответный удар: −8 HP.')
      }])
    if(hp<=8)queue.push(['player.isAlive = false',()=>log('Поражение. Попробуй перераспределить очки.')])
    else queue.push(['player.actionPoints = player.maxActionPoints',()=>{ap=4;turn++;log('Очки действий восстановлены.')}])
  }
  do{advance()}while(!$('dev').checked&&queue.length)
}
$('attack').onclick=()=>action(true)
$('pass').onclick=()=>action(false)
$('step').onclick=advance
$('restart').onclick=resetFight
$('dev').onchange=()=>{
  $('debug').hidden=!$('dev').checked
  $('field').classList.toggle('solo',$('debug').hidden)
  if($('debug').hidden)while(queue.length)advance()
}
resetFight()
let started=false
function navigate(){
  const page=fixedPage||(['avatar','arena'].includes(location.hash.slice(1))?location.hash.slice(1):'terminal')
  document.querySelectorAll('section').forEach(s=>s.hidden=s.id!==page)
  document.querySelectorAll('nav a').forEach(a=>a.classList.toggle('active',a.hash==='#'+page))
  if(page==='terminal'&&!started){started=true;if(!fixedPage)run()}
  window.scrollTo(0,0)
}
window.onhashchange=navigate
navigate()
