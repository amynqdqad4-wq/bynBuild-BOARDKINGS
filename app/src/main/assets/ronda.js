const RD={
 ranks:[1,2,3,4,5,6,7,10,11,12],
 newDeck(){const d=[];for(let s=0;s<4;s++)for(let r=0;r<10;r++)d.push({r,s});return d.sort(()=>Math.random()-.5)},
 create(score=[0,0],starter=0){const deck=this.newDeck(),table=[];
  for(let i=0;table.length<4;i++)if(!table.some(c=>c.r==deck[i].r))table.push(...deck.splice(i--,1));
  const g={deck,table,hands:[[],[]],won:[0,0],score,t:starter,starter,last:null,taker:starter,over:false,note:''};this.deal(g);return g},
 deal(g){g.note='';g.hands.forEach((h,p)=>{h.push(...g.deck.splice(0,3));const n=Math.max(...h.map(c=>h.filter(x=>x.r==c.r).length));
  if(n>1){g.score[p]+=n==3?5:1;g.note+=(n==3?' ترينڨا':' روندا')+' للاعب '+(p+1)}});g.last=null},
 takes(table,r){const out=[];for(let v=r;v<10;v++){const c=table.find(x=>x.r==v);if(!c)break;out.push(c)}return out},
 play(g,i){const p=g.t,c=g.hands[p].splice(i,1)[0],got=this.takes(g.table,c.r);g.note='';
  const final=!g.deck.length&&!g.hands[0].length&&!g.hands[1].length;
  if(got.length){if(g.last===c.r){g.score[p]++;g.note+=' ضربة +1'}
   g.table=g.table.filter(x=>!got.includes(x));g.won[p]+=got.length+1;g.taker=p;g.last=null;
   if(!g.table.length&&!final){g.score[p]++;g.note+=' ميسة +1'}}
  else{g.table.push(c);g.last=c.r}
  g.t=1-p;
  if(!g.hands[0].length&&!g.hands[1].length){if(g.deck.length)this.deal(g);else{g.won[g.taker]+=g.table.length;g.table=[];
    g.won.forEach((n,q)=>g.score[q]+=Math.max(0,n-20));g.over=true}}}
};
