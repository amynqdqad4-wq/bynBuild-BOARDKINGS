const DOTS=[[],[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]];
const mk=(cls,html)=>{const e=document.createElement('span');e.className=cls;e.innerHTML=html||'';return e};
const half=n=>`<span class="half">${[...Array(9).keys()].map(k=>DOTS[n].includes(k)?'<u></u>':'<s></s>').join('')}</span>`;
const tileEl=(a,b,flat)=>mk('tile'+(flat&&a!=b?' flat':''),half(a)+half(b));
const oldD=ddraw;
ddraw=function(){oldD();$('line').replaceChildren(...D.line.map(t=>tileEl(t[0],t[1],true)));
 for(const b of $('hand').children){const m=b.textContent.match(/^\[(\d)\|(\d)\](.*)$/);if(m){b.className='dbtn';b.replaceChildren(tileEl(+m[1],+m[2]),mk('side',m[3]))}}};
const oldR=rdraw;
rdraw=function(){oldR();for(const c of document.querySelectorAll('#ronda .card')){const[n,s]=c.textContent.split(' ');c.innerHTML=`<b>${n}</b><em>${s}</em><b class="low">${n}</b>`}};
let cheered='';
new MutationObserver(()=>{const m=['msg','cmsg','dmsg','rmsg'].map($).find(e=>!e.closest('section').hidden&&/👑|كش مات/.test(e.textContent));
 if(!m){cheered='';return}if(m.textContent==cheered)return;cheered=m.textContent;
 const o=mk('win','<div><big>👑</big><p></p><button class="gold">متابعة</button></div>');o.querySelector('p').textContent=cheered;
 for(let k=0;k<60;k++){const c=mk('conf');c.style.cssText=`left:${Math.random()*100}%;background:${COL[k%4]};animation-delay:${Math.random()}s`;o.appendChild(c)}
 o.querySelector('button').onclick=()=>o.remove();document.body.appendChild(o);[523,659,784,1047].forEach((f,k)=>setTimeout(()=>beep(f),k*130))
}).observe(document.body,{subtree:true,childList:true,characterData:true});
const sv=b=>`<svg viewBox="0 0 40 40" width="34" height="34">${b}</svg>`;
const SUITS={
'🪙':sv('<circle cx="20" cy="20" r="16" fill="#e2a81f" stroke="#8a6200" stroke-width="3"/><circle cx="20" cy="20" r="7" fill="#b3261e"/>'),
'🏆':sv('<path d="M8 5h24q0 18-12 19Q8 23 8 5zM17 23h6v9h8v4H9v-4h8z" fill="#b3261e"/>'),
'⚔️':sv('<path d="M20 2l5 8v17h-10V10z" fill="#3b6ea8"/><path d="M8 27h24v4H8zM17 31h6v8h-6z" fill="#8a6a2c"/>'),
'🪵':sv('<path d="M16 38L13 9q7-12 14 0l-3 29z" fill="#2e6b2e"/><path d="M14 16l-7-4M26 22l7-4" stroke="#2e6b2e" stroke-width="4"/>')};
const prevR=rdraw;
rdraw=function(){prevR();for(const e of document.querySelectorAll('#ronda .card em'))e.innerHTML=SUITS[e.textContent]||e.innerHTML};
const oldDraw=draw;
draw=function(){oldDraw();const c=$('board').children,at=(r,k)=>c[r*15+k];
 BASE.forEach(([r,k],p)=>{for(let y=-2;y<4;y++)for(let x=-2;x<4;x++){const e=at(r+y,k+x),inner=y>-2&&y<3&&x>-2&&x<3;e.style.background=inner?'#fffaf0':COL[p];e.style.borderColor='transparent'}});
 [0,13,26,39].forEach((i,p)=>{const[r,k]=TRACK[i].split(',');at(+r,+k).style.background=COL[p]+'99'});
 const tri=(a,x,y)=>`linear-gradient(${a},${x} 50%,${y} 50%)`,[R_,G_,Y_,B_]=COL;
 [[6,6,tri('45deg',R_,G_)],[6,7,G_],[6,8,tri('135deg',G_,Y_)],[7,6,R_],[7,7,'#d9b45b'],[7,8,Y_],[8,6,tri('135deg',R_,B_)],[8,7,B_],[8,8,tri('45deg',B_,Y_)]].forEach(([r,k,v])=>{at(r,k).style.background=v;at(r,k).style.borderColor='transparent'})};
const cube=mk('cube',[1,6,3,4,5,2].map((n,i)=>`<span class="face f${i}">${half(n)}</span>`).join(''));
const ROT={1:[0,0],6:[0,180],3:[0,-90],4:[0,90],5:[-90,0],2:[90,0]};let spins=0;
function die3d(){const d=$('dice'),t=d.textContent;if(!t)return;const n='⚀⚁⚂⚃⚄⚅'.indexOf(t)+1,[x,y]=n?ROT[n]:[-25,35];if(n)spins++;
 d.replaceChildren(cube);cube.style.transform=`rotateX(${x}deg) rotateY(${y+spins*360}deg)`}
new MutationObserver(die3d).observe($('dice'),{childList:true});die3d();
const prevC=cdraw;
cdraw=function(){prevC();for(const e of $('cboard').children){const t=e.textContent;if(t){const p=mk('pc');p.textContent=t;e.replaceChildren(p)}}};
