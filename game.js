import {stage} from './stage.js'

const $=id=>document.getElementById(id)
const mode=new URLSearchParams(location.search).get('mode')
if(self!==top)document.body.classList.add('embedded')
const traits=['Сила','Техника','Удача']
const fields=['Имя Наследника','Вложить в СИЛУ','Вложить в ТЕХНИКУ','Вложить в УДАЧУ']
const colors=['#ffac80','#71ded9','#ffcf80']
let name='Наследник', points=[0,0,0], phase='create', cli=false, field=0
let hp,bot,ap,turn,events,busy=false
const reserve=()=>10-points.reduce((a,b)=>a+b,0)
const damage=()=>points[0]+points[2]+2
const stats=[]
for(const [i,title] of traits.entries()){
  const line=document.createElement('div')
  line.className='stat'
  line.style.setProperty('--accent',colors[i])
  line.innerHTML=`<div>${title}<div class="pips" aria-hidden="true">${'<i></i>'.repeat(11)}</div></div>
    <button aria-label="${title}: уменьшить">−</button><b></b><button aria-label="${title}: увеличить">+</button>`
  const buttons=line.querySelectorAll('button')
  buttons.forEach((b,j)=>b.onclick=()=>{
    points[i]+=j?1:-1
    render()
  })
  $('stats').append(line)
  stats.push({line,buttons})
}
function avatar(){
  const editing=phase==='create'
  $('heroName').disabled=!editing
  $('heroName').value=name
  document.querySelector('.tag').textContent=name.trim()||'Наследник'
  $('protocol').textContent=editing?'Протокол «Аватар»':'Аватар создан'
  $('heading').textContent=editing?'Создание аватара':'Досье Наследника'
  $('points').textContent=`${reserve()} из 10`
  $('avatar').classList.toggle('over',reserve()<0)
  stats.forEach(({line,buttons},i)=>{
    line.querySelector('b').textContent=points[i]+1
    line.querySelectorAll('i').forEach((el,n)=>el.classList.toggle('lit',n<=points[i]))
    buttons.forEach(b=>b.style.visibility=editing?'visible':'hidden')
    buttons[0].disabled=points[i]===0
    buttons[1].disabled=points[i]===10
  })
  $('hint').textContent=hint()
}
function hint(){
  if(!name.trim())return 'Введи имя героя.'
  if(reserve()<0)return `Резерв: ${reserve()}. Ты потратил больше 10 очков. Верни лишние очки, чтобы создать аватара.`
  if(mode==='avatar')return phase==='create'?'У каждой характеристики уже есть 1 очко. Распредели ещё 10.':'Досье готово. Переключись в терминал, чтобы увидеть его в текстовом виде.'
  if(phase==='create'&&reserve()===10)return 'Распредели 10 очков. Сила и Удача увеличивают урон, а Техника в этом бою не используется.'
  return `Урон за удар: ${damage()} HP. Сила (${points[0]+1}) + Удача (${points[2]+1}). Техника в этом бою не используется.`
}
function battle(){
  $('heroLabel').textContent=name
  $('hp').textContent=`${hp} / 100 HP`
  $('botHp').textContent=`${bot} / 30 HP`
  $('heroBar').style.width=hp+'%'
  $('botBar').style.width=bot/30*100+'%'
  $('turn').textContent=`Раунд ${turn}`
  $('crystals').textContent='◆'.repeat(ap)+'◇'.repeat(4-ap)
  $('ap').textContent=`${ap} / 4 ОД`
  $('moves').hidden=phase==='result'
  $('attack').disabled=busy||ap<2
  $('end').disabled=busy
  $('outcome').hidden=phase!=='result'
  $('outcome').className=hp?'win':'loss'
  $('outcome').textContent=hp?'Победа!':'Поражение'
  const list=$('events')
  while(list.childElementCount<events.length){
    const item=document.createElement('div')
    item.textContent=events[list.childElementCount]
    list.append(item)
  }
  list.scrollTop=list.scrollHeight
}
function terminal(){
  const create=phase==='create'
  const out=$('output')
  const lines=['=== ПРОТОКОЛ «АВАТАР» ===']
  if(create){
    lines.push('Начальные значения: 1 / 1 / 1','Свободно очков: 10','')
    for(let i=0;i<field;i++){
      lines.push(`${fields[i]}: ${i?points[i-1]:name}`)
      if(i)lines.push(`Осталось очков: ${10-points.slice(0,i).reduce((a,b)=>a+b,0)}`)
    }
    lines.push('',`Сейчас: ${name}`,traits.map((t,i)=>`${t}: ${points[i]+1}`).join(' | '),`Резерв: ${reserve()}`)
    if(reserve()<0)lines.push(hint())
    $('prompt').textContent=fields[field]+(field?' (0–10):':':')
    $('answer').value=field?points[field-1]:name
    $('answer').maxLength=field?2:24
  }else if(phase==='dossier'){
    lines.push('ДОСЬЕ НАСЛЕДНИКА','Имя: '+name,'Здоровье: 100','Очки действий: 4',
      ...traits.map((t,i)=>`${t}: ${points[i]+1}`),`Осталось очков: ${reserve()}`)
  }else{
    lines.length=0
    lines.push('=== АРЕНА ===',...events,'',`ГЕРОЙ: ${hp} HP | ОД: ${ap}`,`ВРАГ: ${bot} HP`)
    if(phase==='fight'&&!busy)lines.push('','[1] Атака (2 ОД)','[2] Закончить ход')
    $('prompt').textContent='Введите номер действия:'
    $('answer').value=''
    $('answer').maxLength=8
  }
  out.textContent=lines.join('\n')
  out.scrollTop=out.scrollHeight
  $('answer').inputMode=create&&!field?'text':'numeric'
  $('command').hidden=!create&&phase!=='fight'||busy
}
function render(){
  const build=['create','dossier'].includes(phase)
  $('game').hidden=cli
  $('terminal').hidden=!cli
  $('avatar').hidden=!build
  $('arena').hidden=build
  stage.visible=!build&&!cli
  $('graphic').setAttribute('aria-pressed',!cli)
  $('console').setAttribute('aria-pressed',cli)
  $('error').textContent=''
  if(cli)terminal()
  else if(build)avatar()
  else battle()
  $('footer').hidden=phase==='fight'
  $('back').hidden=phase==='result'&&mode==='arena'
  $('back').textContent=phase==='create'?'Сбросить':'Изменить героя'
  $('next').hidden=phase==='dossier'&&mode==='avatar'||phase==='create'&&cli
  $('next').disabled=phase==='create'&&(!name.trim()||reserve()<0)
  $('next').textContent=phase==='create'?'Создать аватара':phase==='dossier'?'Выйти на арену →':'Повторить бой'
}
function start(){
  hp=100;bot=30;ap=4;turn=1
  events=[`${name} выходит на арену. Противник: Ржавый Дрон-Санитар.`,`Раунд 1. Урон героя: ${damage()} HP. Урон дрона: 8 HP.`]
  $('events').replaceChildren()
  stage.result=''
  phase='fight'
  render()
}
function finish(){
  phase='result'
  events.push(hp?'ПОБЕДА! Дрон повержен.':'ПОРАЖЕНИЕ. Аватар деактивирован.')
  stage.result=hp?'win':'loss'
}
async function move(choice){
  if(busy||phase!=='fight')return
  busy=true
  if(choice==='1'&&ap>=2){
    ap-=2
    render()
    await stage.strike('hero',damage())
    bot=Math.max(0,bot-damage())
    events.push(`Атака! −${damage()} HP у дрона. Потрачено 2 ОД. Осталось ${bot} HP.`)
  }else if(choice==='2'){
    ap=0
    events.push('Ход завершён.')
  }else if(choice==='1')events.push('Недостаточно ОД для атаки.')
  else{
    ap--
    events.push('Неизвестная команда. Потеряно 1 ОД.')
  }
  if(!bot)finish()
  else if(ap===0){
    render()
    await stage.strike('drone',8)
    hp=Math.max(0,hp-8)
    events.push(`Дрон атакует! −8 HP у героя. Осталось ${hp} HP.`)
    if(!hp)finish()
    else {turn++;ap=4;events.push(`Раунд ${turn}. Твой ход. Восстановлено 4 ОД.`)}
  }
  busy=false
  render()
  if(cli&&phase==='fight')$('answer').focus({preventScroll:true})
}
function confirm(){
  name=name.trim()
  phase='dossier'
  render()
}
$('heroName').oninput=e=>{name=e.target.value;render()}
$('graphic').onclick=()=>{if(cli){cli=false;render()}}
$('console').onclick=()=>{if(!cli){cli=true;render()}}
$('answer').oninput=e=>{
  if(phase!=='create')return
  const value=e.target.value
  if(field===0)name=value
  else if(/^(?:\d|10)$/.test(value))points[field-1]=Number(value)
}
$('attack').onclick=()=>move('1')
$('end').onclick=()=>move('2')
$('back').onclick=()=>{
  if(phase==='create'){name='Наследник';points=[0,0,0]}
  phase='create';field=0;render()
}
$('next').onclick=()=>phase==='create'?confirm():start()
$('answer').onfocus=e=>e.target.select()
$('command').onsubmit=e=>{
  e.preventDefault()
  const value=$('answer').value.trim()
  if(phase==='fight')return move(value)
  if(phase!=='create')return
  if(field===0){
    if(!value){$('error').textContent='Введи имя.';return}
    name=value
  }else{
    if(!/^(?:\d|10)$/.test(value)){$('error').textContent='Введи целое число от 0 до 10.';return}
    points[field-1]=Number(value)
  }
  field++
  if(field===4){
    if(reserve()>=0)return confirm()
    field=1
  }
  render()
  $('answer').focus()
  $('answer').select()
}
if(mode==='arena'){
  points=[4,4,2]
  start()
}else render()
