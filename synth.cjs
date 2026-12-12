const fs=require('fs')
fs.mkdirSync('game/audio',{recursive:true})
const rate=32000, tau=2*Math.PI, {sin,exp,pow,tanh}=Math
let seed=3563
const random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/2147483648)-1
function track(name,duration,fn){
 let count=Math.floor(rate*duration),out=Buffer.alloc(44+count*2),peak=0,total=0
 out.write('RIFF');out.writeUInt32LE(out.length-8,4);out.write('WAVEfmt ',8);out.writeUInt32LE(16,16)
 out.writeUInt16LE(1,20);out.writeUInt16LE(1,22);out.writeUInt32LE(rate,24);out.writeUInt32LE(rate*2,28);out.writeUInt16LE(2,32);out.writeUInt16LE(16,34);out.write('data',36);out.writeUInt32LE(count*2,40)
 let lo=0,bass=0,last=0
 for(let i=0;i<count;i++){
  const t=i/rate,x=random()
  lo+=(x-lo)*.36;bass+=(x-bass)*.056
  let v=fn(t,x,lo,bass,x-last)
  last=x
  v=tanh(v)*Math.min(1,i/32,(count-i)/300)
  total+=v*v;peak=Math.max(peak,Math.abs(v))
  out.writeInt16LE(Math.round(v*30500),44+2*i)
 }
 fs.writeFileSync('game/audio/'+name+'.wav',out)
 console.log(name,peak.toFixed(2),Math.sqrt(total/count).toFixed(3))
}
const osc=(f,t)=>sin(tau*f*t)
const down=(t,f,k,n)=>sin(tau*f*t+k*(1-exp(-t*n)))
track('pulse',.39,(t,x,l,b)=>1.4*down(t,86,46,74)*exp(-t*27)+2.4*l*exp(-t*32)+.49*down(t,312,166,45)*exp(-t*29)+b*2*exp(-t*10)+x*exp(-t*197))
track('burst',.73,(t,x,l,b)=>2.45*down(t,54,24,70)*exp(-t*13)+3.6*l*exp(-t*16)+.4*down(t,123,340,36)*exp(-t*21)+2.7*b*exp(-t*6)+x*exp(-t*100))
track('enemy',.35,(t,x,l)=>.72*down(t,187,86,32)*exp(-t*16)+l*.44*exp(-t*13))
track('warn',.34,t=>(osc(682,t)+osc(690,t))*.23*exp(-t*7))
track('hurt',.42,(t,x,l,b)=>(b*2.7+down(t,55,18,57)*1.15+l*.7)*exp(-t*9)+.25*osc(990,t)*exp(-t*16))
track('kill',.6,(t,x,l,b)=>1.5*down(t,64,41,21)*exp(-t*10)+b*4*exp(-t*8)+l*1.6*exp(-t*12)+.4*osc(940,t)*exp(-t*17)+.26*osc(1410,t)*exp(-t*9))
track('hit',.16,(t,x,l)=>.56*(osc(1710,t)+osc(1460,t)+x)*exp(-t*46)+.41*l*exp(-t*24))
track('dash',.54,(t,x,l,b)=>(b*3.4+l*.74+.7*down(t,62,18,25))*exp(-t*6)*Math.min(1,t*28))
track('jump',.37,(t,x,l,b)=>(b*3+l*.7+down(t,67,13,35))*exp(-t*15))
track('reload',1.22,(t,x,l,b)=>[0,.13,.54,.73,1.02].reduce((s,a)=>s+(t<a?0:(l*2+b+osc(410-230*a,t)*.43)*exp((a-t)*42)),0))
track('swap',.3,(t,x,l,b)=>(.6*down(t,267,32,55)+1.4*l)*exp(-t*34)+b*exp(-t*11))
track('click',.22,t=>(osc(662,t)+osc(993,t))*.38*exp(-t*22))
track('tick',.09,t=>osc(735,t)*.32*exp(-t*51))
for(const [name,notes] of Object.entries({wave:[220,330,440],win:[220,330,440,523,659,880],dead:[165,147,110,82]})){
 track(name,2.1,t=>notes.reduce((s,f,i)=>{
 let u=t-i*.179;return s+(u<0?0:((osc(f,u)+osc(f*1.005,u)+.33*osc(f*2,u))*.26*exp(-u*3.5)*Math.min(1,u*130)))},0))
}
for(const combat of [false,true]){
const beat=combat?.46875:.625
const sequence=[0,0,-4,-4,-2,-2,-5,-5,0,0,-4,-4,3,3,-2,-2]
track(combat?'rush':'drift',beat*64,(t,x,l,b,h)=>{
 let k=t/beat,bar=k/4|0,u=k%1*beat,v=k%.25*beat,a=k%.5*beat
 let base=55*pow(2,sequence[bar]/12),fade=Math.min(1,k%4*3,(4-k%4)*4)
 let pad=0
 for(const ratio of [1,1.5,2,2.3784,3]){
  pad+=(osc(base*ratio,t)+osc(base*ratio*1.004,t))*.044*fade
 }
 let arp=base*[2,3,4,6,4,3,4,4.7568,2,3,4,6,8,6,4,3][Math.floor(k*2)%16]
 let synth=(osc(arp,a)+osc(arp*2.003,a)*.3)*exp(-a*12)*.15*Math.min(1,a*200)
 let bass=tanh(osc(base,t)*2+osc(2*base,t)*.74)*.27*fade*(.34+.66*exp(-v*19))
 if(!combat)return pad*1.34+synth*.59+bass*.49+b*.16
 let kick=down(u,49,21,49)*exp(-u*14)*.82
 let snare=(Math.floor(k)%2)?(l*.84+.22*osc(192,u))*exp(-u*19):0
 let cym=h*exp(-v*90)*(Math.floor(k*4)%4===2?.18:.051)
 return kick+snare+cym+(pad+synth+bass)*(.32+.68*Math.min(1,u*7))
})
}
