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
