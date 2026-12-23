const CH={
 start:()=>({b:[...'rnbqkbnr'+'p'.repeat(8)+'.'.repeat(32)+'P'.repeat(8)+'RNBQKBNR'],w:true,c:'KQkq',ep:-1,half:0}),
 mine:(p,w)=>p!='.'&&(p==p.toUpperCase())==w,
 N:[[1,2],[2,1],[-1,2],[-2,1],[1,-2],[2,-1],[-1,-2],[-2,-1]], R:[[1,0],[-1,0],[0,1],[0,-1]], B:[[1,1],[1,-1],[-1,1],[-1,-1]],
 at(s,dx,dy){const x=s%8+dx,y=(s>>3)+dy;return x<0||x>7||y<0||y>7?-1:y*8+x},
 attacked(b,s,w){const is=(t,set)=>t>=0&&this.mine(b[t],w)&&set.includes(b[t].toLowerCase());
  if([-1,1].some(dx=>is(this.at(s,dx,w?1:-1),'p'))||this.N.some(d=>is(this.at(s,...d),'n'))||[...this.R,...this.B].some(d=>is(this.at(s,...d),'k')))return true;
  return [[this.R,'rq'],[this.B,'bq']].some(([ds,set])=>ds.some(([dx,dy])=>{let t=s;while((t=this.at(t,dx,dy))>=0){if(b[t]!='.')return is(t,set)}return false}))},
 check(g,w){return this.attacked(g.b,g.b.indexOf(w?'K':'k'),!w)},
 pseudo(g){const{b,w}=g,out=[],add=(f,t,x={})=>out.push({f,t,...x});
  b.forEach((p,f)=>{if(!this.mine(p,w))return;const k=p.toLowerCase();
   if(k=='p'){const d=w?-1:1,one=this.at(f,0,d),pawn=(t,x={})=>{if(t<8||t>55)for(const pr of'qrbn')add(f,t,{pr});else add(f,t,x)};
    if(b[one]=='.'){pawn(one);const two=this.at(f,0,2*d);if((f>>3)==(w?6:1)&&b[two]=='.')add(f,two,{dbl:one})}
    for(const dx of[-1,1]){const t=this.at(f,dx,d);if(t<0)continue;if(this.mine(b[t],!w))pawn(t);else if(t==g.ep)add(f,t,{cap:t-8*d})}return}
   const slide='rbq'.includes(k),ds=k=='n'?this.N:k=='r'?this.R:k=='b'?this.B:[...this.R,...this.B];
   for(const[dx,dy]of ds){let t=f;while((t=this.at(t,dx,dy))>=0){if(this.mine(b[t],w))break;add(f,t);if(b[t]!='.'||!slide)break}}
   if(k=='k'&&f==(w?60:4)&&!this.check(g,w)){
    if(g.c.includes(w?'K':'k')&&b[f+1]=='.'&&b[f+2]=='.'&&!this.attacked(b,f+1,!w))add(f,f+2,{rook:[f+3,f+1]});
    if(g.c.includes(w?'Q':'q')&&b[f-1]=='.'&&b[f-2]=='.'&&b[f-3]=='.'&&!this.attacked(b,f-1,!w))add(f,f-2,{rook:[f-4,f-1]})}});
  return out},
 apply(g,m){const b=g.b.slice(),p=b[m.f],half=p.toLowerCase()=='p'||b[m.t]!='.'?0:g.half+1;
  b[m.t]=m.pr?(g.w?m.pr.toUpperCase():m.pr):p;b[m.f]='.';if(m.cap!=null)b[m.cap]='.';
  if(m.rook){b[m.rook[1]]=b[m.rook[0]];b[m.rook[0]]='.'}
  let c=g.c;for(const[s,l]of[[60,'KQ'],[4,'kq'],[63,'K'],[56,'Q'],[7,'k'],[0,'q']])if(m.f==s||m.t==s)for(const x of l)c=c.replace(x,'');
  return{b,w:!g.w,c,ep:m.dbl??-1,half}},
 legal(g){return this.pseudo(g).filter(m=>!this.check(this.apply(g,m),g.w))}
};
