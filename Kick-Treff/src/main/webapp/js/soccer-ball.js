/* ════════════════════════════════════════════════════════════════
   Kick-Treff · 메인 히어로 회전 축구공
   사용처: WEB-INF/views/main/main.jsp (.mp-hero-right 내부 배경)
   ════════════════════════════════════════════════════════════════ */
(function () {
  var CONFIG = {
    canvasId  : 'ktBall',
    size      : 1200,
    speed     : 0.30,
    tilt      : -0.36,
    curve     : 7,
    hexColor  : [34, 34, 34],
    pentColor : [64, 64, 64],     // 라임으로 바꾸려면: [201, 255, 0]
    seamColor : [78, 78, 78],
    baseColor : 'rgb(18,18,18)'
  };

  var cv = document.getElementById(CONFIG.canvasId);
  if (!cv) return;
  var ctx = cv.getContext('2d');
  var dpr = Math.min(window.devicePixelRatio || 1, 2);
  var SZ  = CONFIG.size;
  cv.width = SZ * dpr; cv.height = SZ * dpr;
  cv.style.width = SZ + 'px'; cv.style.height = SZ + 'px';
  ctx.scale(dpr, dpr);

  var PHI = 1.6180339887;
  var IV = [[0,1,PHI],[0,1,-PHI],[0,-1,PHI],[0,-1,-PHI],
            [1,PHI,0],[1,-PHI,0],[-1,PHI,0],[-1,-PHI,0],
            [PHI,0,1],[PHI,0,-1],[-PHI,0,1],[-PHI,0,-1]];

  function d2(a,b){var x=a[0]-b[0],y=a[1]-b[1],z=a[2]-b[2];return x*x+y*y+z*z;}
  function nrm(p){var l=Math.sqrt(p[0]*p[0]+p[1]*p[1]+p[2]*p[2]);return[p[0]/l,p[1]/l,p[2]/l];}
  function tp(a,b,t){return[IV[a][0]+(IV[b][0]-IV[a][0])*t,
                            IV[a][1]+(IV[b][1]-IV[a][1])*t,
                            IV[a][2]+(IV[b][2]-IV[a][2])*t];}
  function slerp(a,b,t){
    var dot=a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
    dot=Math.max(-1,Math.min(1,dot));
    var om=Math.acos(dot); if(om<1e-4) return a.slice();
    var s=Math.sin(om), w1=Math.sin((1-t)*om)/s, w2=Math.sin(t*om)/s;
    return[a[0]*w1+b[0]*w2,a[1]*w1+b[1]*w2,a[2]*w1+b[2]*w2];
  }

  var edges=[], eset={};
  for(var i=0;i<12;i++)for(var j=i+1;j<12;j++)
    if(Math.abs(d2(IV[i],IV[j])-4)<0.01){edges.push([i,j]);eset[i+'_'+j]=1;}
  function isE(a,b){return eset[Math.min(a,b)+'_'+Math.max(a,b)];}

  var tris=[];
  for(i=0;i<12;i++)for(j=i+1;j<12;j++)for(var k=j+1;k<12;k++)
    if(isE(i,j)&&isE(j,k)&&isE(i,k)) tris.push([i,j,k]);

  function order(pts){
    var c=[0,0,0],n;
    for(n=0;n<pts.length;n++){c[0]+=pts[n][0];c[1]+=pts[n][1];c[2]+=pts[n][2];}
    c=[c[0]/pts.length,c[1]/pts.length,c[2]/pts.length];
    var nn=nrm(c), u=nrm([pts[0][0]-c[0],pts[0][1]-c[1],pts[0][2]-c[2]]);
    var w=[nn[1]*u[2]-nn[2]*u[1],nn[2]*u[0]-nn[0]*u[2],nn[0]*u[1]-nn[1]*u[0]];
    return pts.slice().sort(function(a,b){
      function ang(p){var dx=p[0]-c[0],dy=p[1]-c[1],dz=p[2]-c[2];
        return Math.atan2(dx*w[0]+dy*w[1]+dz*w[2], dx*u[0]+dy*u[1]+dz*u[2]);}
      return ang(a)-ang(b);
    });
  }

  var corners=[];
  for(var v=0;v<12;v++){
    var pp=[];
    for(var e=0;e<edges.length;e++){var a=edges[e][0],b=edges[e][1];
      if(a===v) pp.push(tp(a,b,1/3));
      else if(b===v) pp.push(tp(b,a,1/3));}
    corners.push({pts:order(pp).map(nrm),type:'pent'});
  }
  for(var f=0;f<tris.length;f++){
    var T=tris[f], pp2=[], pr=[[T[0],T[1]],[T[1],T[2]],[T[0],T[2]]];
    for(var q=0;q<3;q++){
      pp2.push(tp(pr[q][0],pr[q][1],1/3));
      pp2.push(tp(pr[q][0],pr[q][1],2/3));
    }
    corners.push({pts:order(pp2).map(nrm),type:'hex'});
  }

  var SEG=CONFIG.curve;
  var faces=corners.map(function(fc){
    var ring=[],cn=fc.pts.length,n,s;
    for(n=0;n<cn;n++){var a=fc.pts[n],b=fc.pts[(n+1)%cn];
      for(s=0;s<SEG;s++) ring.push(slerp(a,b,s/SEG));}
    var c=[0,0,0];
    for(n=0;n<fc.pts.length;n++){c[0]+=fc.pts[n][0];c[1]+=fc.pts[n][1];c[2]+=fc.pts[n][2];}
    return {ring:ring, c:nrm([c[0],c[1],c[2]]), type:fc.type};
  });

  var R=SZ*0.395, CX=SZ/2, CY=SZ/2;
  var ax=CONFIG.tilt, cosx=Math.cos(ax), sinx=Math.sin(ax);
  function shade(base,s){
    return 'rgb('+Math.round(base[0]*s)+','+Math.round(base[1]*s)+','+Math.round(base[2]*s)+')';
  }

  var ay=0, last=null;
  function frame(ts){
    if(last==null) last=ts;
    var dt=(ts-last)/1000; last=ts;
    ay += dt*CONFIG.speed;
    var cy=Math.cos(ay), sy=Math.sin(ay);

    ctx.clearRect(0,0,SZ,SZ);
    ctx.beginPath(); ctx.arc(CX,CY,R+0.5,0,Math.PI*2);
    ctx.fillStyle=CONFIG.baseColor; ctx.fill();

    var draw=[];
    for(var fi=0;fi<faces.length;fi++){
      var fc=faces[fi];
      var cx3=fc.c[0]*cy+fc.c[2]*sy, cz3=-fc.c[0]*sy+fc.c[2]*cy, cyy=fc.c[1];
      var ccz=cyy*sinx+cz3*cosx;
      if(ccz<=0.02) continue;
      var sp=[],n;
      for(n=0;n<fc.ring.length;n++){
        var p=fc.ring[n];
        var x=p[0]*cy+p[2]*sy, z=-p[0]*sy+p[2]*cy, y=p[1];
        var y2=y*cosx-z*sinx;
        sp.push([CX+R*x, CY-R*y2]);
      }
      draw.push({sp:sp,cz:ccz,type:fc.type});
    }
    draw.sort(function(a,b){return a.cz-b.cz;});

    for(var di=0;di<draw.length;di++){
      var d=draw[di], s=0.42+0.58*Math.min(d.cz,1);
      ctx.beginPath(); ctx.moveTo(d.sp[0][0],d.sp[0][1]);
      for(n=1;n<d.sp.length;n++) ctx.lineTo(d.sp[n][0],d.sp[n][1]);
      ctx.closePath();
      ctx.fillStyle=shade(d.type==='pent'?CONFIG.pentColor:CONFIG.hexColor,s);
      ctx.fill();
      ctx.lineWidth=1.4; ctx.strokeStyle=shade(CONFIG.seamColor,s);
      ctx.lineJoin='round'; ctx.stroke();
    }

    var g=ctx.createRadialGradient(CX-R*0.34,CY-R*0.36,R*0.1,CX,CY,R);
    g.addColorStop(0,'rgba(255,255,255,0.07)');
    g.addColorStop(0.55,'rgba(255,255,255,0)');
    g.addColorStop(1,'rgba(0,0,0,0.32)');
    ctx.beginPath(); ctx.arc(CX,CY,R,0,Math.PI*2);
    ctx.fillStyle=g; ctx.fill();

    requestAnimationFrame(frame);
  }

  if(window.matchMedia && window.matchMedia('(prefers-reduced-motion:reduce)').matches){
    last=0; frame(16);
  } else {
    requestAnimationFrame(frame);
  }
})();