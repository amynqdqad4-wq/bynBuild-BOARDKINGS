let C=null,D=null;
const vsAI=()=>$('mode').value=='ai', hard=()=>$('level').value=='1';
function reward(won){if(won){S.wins++;S.coins+=50;S.xp+=40}else{S.losses++;S.xp+=10}save()}
function open_(id){$('home').hidden=true;$(id).hidden=false}
const ludoBack=back;
back=function(){for(const id of['chess','domino'])if(!$(id).hidden){timers.forEach(clearTimeout);$(id).hidden=true;$('home').hidden=false;show();return true}return ludoBack()};
/* chess */
function chess(){timers.forEach(clearTimeout);C={g:CH.start(),sel:-1,ai:vsAI(),over:false,seen:{}};open_('chess');cdraw()}
function val(b){return b.reduce((n,p)=>n+({p:1,n:3,b:3,r:5,q:9}[p.toLowerCase()]||0)*(p==p.toUpperCase()?1:-1),0)}
function nega(g,d){if(!d)return val(g.b)*(g.w?1:-1);const m=CH.legal(g);if(!m.length)return CH.check(g,g.w)?-999-d:0;return Math.max(...m.map(x=>-nega(CH.apply(g,x),d-1)))}
function cmove(m){C.g=CH.apply(C.g,m);C.sel=-1;beep(500);cdraw();
 if(!C.over&&C.ai&&!C.g.w)later(()=>{let l=CH.legal(C.g).sort(()=>Math.random()-.5);if(hard())l=l.map(x=>[-nega(CH.apply(C.g,x),1),x]).sort((a,b)=>b[0]-a[0]).map(a=>a[1]);cmove(l[0])},250)}
function cdraw(){const g=C.g,l=CH.legal(g),key=g.b.join('')+g.w+g.c+g.ep,chk=CH.check(g,g.w);
 C.seen[key]=(C.seen[key]||0)+1-(C.last==g?1:0);C.last=g;
 const rest=g.b.filter(p=>!'.Kk'.includes(p)),draw_=g.half>=100||C.seen[key]>=3||(rest.length<2&&!/[pqr]/i.test(rest.join('')));
 let t='دور '+(g.w?'الأبيض':'الأسود')+(chk?' — كش!':'');
 if(!l.length||draw_){t=!l.length&&chk?'كش مات! الفائز: '+(g.w?'الأسود':'الأبيض'):'تعادل';if(!C.over&&C.ai&&!l.length&&chk)reward(!g.w);C.over=true}
 $('cmsg').textContent=t;
 $('cboard').replaceChildren(...g.b.map((p,s)=>{const e=document.createElement('div'),to=l.filter(m=>m.f==C.sel&&m.t==s);
  e.className=((s%8+(s>>3))%2?'d':'')+(s==C.sel?' sel':'')+(to.length?' to':'');
  if(p!='.'){e.textContent={k:'♚',q:'♛',r:'♜',b:'♝',n:'♞',p:'♟'}[p.toLowerCase()]+'\uFE0E';e.style.color=p==p.toUpperCase()?'#fff':'#000'}
  e.onclick=()=>{if(C.over||(C.ai&&!g.w))return;if(to.length)cmove(to.find(m=>!m.pr||m.pr==$('promo').value));else{C.sel=CH.mine(p,g.w)?s:-1;cdraw()}};return e}))}
/* domino */
const pips=h=>h.reduce((n,t)=>n+t[0]+t[1],0), fits=t=>!D.line.length||t.some(v=>v==D.line[0][0]||v==D.line.at(-1)[1]);
function domino(){D={score:[0,0],ai:vsAI()};open_('domino');deal()}
function deal(){timers.forEach(clearTimeout);const all=[];for(let a=0;a<7;a++)for(let b=a;b<7;b++)all.push([a,b]);all.sort(()=>Math.random()-.5);
 Object.assign(D,{h:[all.slice(0,7),all.slice(7,14)],pile:all.slice(14),line:[],passes:0,over:false});
 const w=t=>(t[0]==t[1]?100:0)+t[0]+t[1],best=h=>Math.max(...h.map(w));D.t=best(D.h[0])>=best(D.h[1])?0:1;
 const i=D.h[D.t].findIndex(t=>w(t)==best(D.h[D.t]));play(i)}
function play(i,left){const t=D.h[D.t][i];if(D.over||!fits(t))return;D.h[D.t].splice(i,1);D.pick=null;D.passes=0;beep(400);
 const L=D.line;if(!L.length)L.push(t);else{const a=L[0][0],z=L.at(-1)[1],canL=t.includes(a),canR=t.includes(z);
  if(canL&&(left||!canR))L.unshift(t[1]==a?t:[t[1],t[0]]);else L.push(t[0]==z?t:[t[1],t[0]])}
 D.h[D.t].length?pass():end(D.t)}
function pass(){D.t=1-D.t;D.hide=!D.ai;ddraw();if(D.ai&&D.t==1)later(bot_,700)}
function draw1(){if(D.h[D.t].some(fits))return;if(D.pile.length){D.h[D.t].push(D.pile.pop());ddraw()}else if(++D.passes>=2){const a=pips(D.h[0]),b=pips(D.h[1]);end(a==b?-1:a<b?0:1)}else pass()}
function bot_(){const h=D.h[1];const ok=h.map((t,i)=>i).filter(i=>fits(h[i]));
 if(ok.length){if(hard())ok.sort((a,b)=>h[b][0]+h[b][1]-h[a][0]-h[a][1]);play(ok[0])}else{draw1();if(!D.over&&D.t==1&&D.h[1]===h&&(h.some(fits)||D.pile.length||D.passes))later(bot_,500)}}
function end(w){D.over=true;if(w>=0)D.score[w]+=Math.max(0,pips(D.h[1-w])-(D.h[w].length?pips(D.h[w]):0));
 if(D.ai&&Math.max(...D.score)>=100)reward(D.score[0]>=100);D.winner=w;ddraw()}
function ddraw(){const done=Math.max(...D.score)>=100,tile=t=>`[${t[0]}|${t[1]}]`,me=D.ai?0:D.t,names=D.ai?['أنت','الكمبيوتر']:['اللاعب 1','اللاعب 2'];
 $('dscore').textContent=`${names[0]} ${D.score[0]} — ${names[1]} ${D.score[1]} (إلى 100)`;
 $('dmsg').textContent=D.over?(D.winner<0?'جولة متعادلة':(done?'👑 فاز بالمباراة: ':'فاز بالجولة: ')+names[D.winner]):D.ai?(D.t?'دور الكمبيوتر':'دورك'):'دور '+names[D.t];
 $('line').textContent=D.line.map(tile).join(' ');$('hand').replaceChildren();
 const btn=(txt,f)=>{const b=document.createElement('button');b.textContent=txt;b.onclick=f;$('hand').appendChild(b);return b};
 if(D.over)return btn(done?'مباراة جديدة':'الجولة التالية',done?domino:deal);
 if(D.hide)return btn('مرّر الهاتف إلى '+names[D.t]+' ثم اضغط',()=>{D.hide=false;ddraw()});
 if(D.ai&&D.t==1)return;
 D.h[me].forEach((t,i)=>{const L=D.line,both=L.length&&L[0][0]!=L.at(-1)[1]&&t.includes(L[0][0])&&t.includes(L.at(-1)[1]);
  if(both&&D.pick!==i){btn(tile(t),()=>{D.pick=i;ddraw()})}else if(both){btn(tile(t)+' يسار',()=>play(i,true));btn(tile(t)+' يمين',()=>play(i))}else btn(tile(t),()=>play(i)).disabled=!fits(t)});
 if(!D.h[me].some(fits))btn(D.pile.length?'اسحب ('+D.pile.length+')':'تمرير',draw1)}
