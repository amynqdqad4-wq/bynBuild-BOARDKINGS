let R=null;
const prevBack=back;
back=function(){if(!$('ronda').hidden){timers.forEach(clearTimeout);$('ronda').hidden=true;$('home').hidden=false;show();return true}return prevBack()};
const rEnd=()=>Math.max(...R.score)>=41&&R.score[0]!=R.score[1];
function ronda(){R=null;open_('ronda');rdeal()}
function rdeal(){timers.forEach(clearTimeout);const ai=R?R.ai:vsAI(),fresh=!R||rEnd();
 R=Object.assign(RD.create(fresh?[0,0]:R.score,fresh?0:1-R.starter),{ai});R.hide=!ai;rdraw();if(ai&&R.t==1)later(rbot,800)}
function rplay(i){RD.play(R,i);beep(450);R.hide=!R.ai&&!R.over;if(R.over&&R.ai&&rEnd())reward(R.score[0]>R.score[1]);rdraw();if(R.ai&&!R.over&&R.t==1)later(rbot,900)}
function rbot(){const h=R.hands[1],gain=c=>{const n=RD.takes(R.table,c.r).length;return n?10+n+(R.last===c.r?5:0):-h.filter(x=>x.r==c.r).length};
 rplay(hard()?h.indexOf(h.reduce((a,b)=>gain(b)>gain(a)?b:a)):Math.floor(Math.random()*h.length))}
function rdraw(){const names=R.ai?['أنت','الكمبيوتر']:['اللاعب 1','اللاعب 2'],me=R.ai?0:R.t;
 const card=(c,f)=>{const b=document.createElement('button');b.className='card';b.textContent=RD.ranks[c.r]+' '+['🪙','🏆','⚔️','🪵'][c.s];if(f)b.onclick=f;else b.disabled=true;return b};
 $('rscore').textContent=`${names[0]} ${R.score[0]} — ${names[1]} ${R.score[1]} (إلى 41)`;
 $('rmsg').textContent=(R.over?(rEnd()?'👑 الفائز: '+names[R.score[0]>R.score[1]?0:1]:'انتهت الجولة'):R.ai?(R.t?'دور الكمبيوتر':'دورك'):'دور '+names[R.t])+(R.note?'\n'+R.note.trim().replace(/ ?للاعب (\d)/g,(m,n)=>': '+names[n-1]):'');
 $('rtable').replaceChildren(...R.table.map(c=>card(c)));
 const box=$('rhand');box.replaceChildren();
 const act=(t,f)=>{const b=document.createElement('button');b.textContent=t;b.onclick=f;box.appendChild(b)};
 if(R.over)act(rEnd()?'مباراة جديدة':'الجولة التالية',rdeal);
 else if(R.hide)act('مرّر الهاتف إلى '+names[R.t]+' ثم اضغط',()=>{R.hide=false;rdraw()});
 else box.append(...R.hands[me].map((c,i)=>card(c,R.t==me?()=>rplay(i):null)))}
