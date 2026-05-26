/* ════════════════════════════════════════════════════════════════
   Kick-Treff · 메인 히어로 회전 축구공 (이미지 텍스처 버전)
   사용처: WEB-INF/views/main/main.jsp (.mp-hero-right 내부)

   ▶ 의존성: three.js (CDN 자동 로드)
   ▶ 공 교체: CONFIG.imageUrl 만 바꾸면 됨
       trionda.png · brazuca.png · jabulani.png · telstar.png ...
       어떤 공 이미지든 동일 동작
   ▶ 이미지 준비: 정사각 (1024x1024 권장), 배경 투명/단색
   ════════════════════════════════════════════════════════════════ */
(function () {
  var CONFIG = {
    canvasId : 'ktBall',
    imageUrl : '/Kick-Treff/images/trionda.png',
    size     : 600,
    speed    : 0.005,
    tilt     : -0.20,
    light    : 0.9,
    ambient  : 0.65
  };

  function start(){
    var cv = document.getElementById(CONFIG.canvasId);
    if (!cv || !window.THREE) return;

    var SZ = CONFIG.size;
    var dpr = Math.min(window.devicePixelRatio || 1, 2);
    cv.style.width = SZ + 'px'; cv.style.height = SZ + 'px';

    var scene = new THREE.Scene();
    var camera = new THREE.PerspectiveCamera(28, 1, 0.1, 100);
    camera.position.set(0, 0, 8);

    var renderer = new THREE.WebGLRenderer({
      canvas: cv, alpha: true, antialias: true
    });
    renderer.setSize(SZ, SZ, false);
    renderer.setPixelRatio(dpr);
    renderer.setClearColor(0x000000, 0);

    var loader = new THREE.TextureLoader();
    loader.crossOrigin = 'anonymous';

    var tex = loader.load(CONFIG.imageUrl, function(t){
      t.colorSpace = THREE.SRGBColorSpace;
      t.anisotropy = renderer.capabilities.getMaxAnisotropy();
      t.needsUpdate = true;
    });

    var geo = new THREE.SphereGeometry(1.6, 128, 128);
    var mat = new THREE.MeshStandardMaterial({
      map: tex,
      roughness: 0.45,
      metalness: 0.02
    });
    var ball = new THREE.Mesh(geo, mat);
    ball.rotation.x = CONFIG.tilt;
    scene.add(ball);

    scene.add(new THREE.AmbientLight(0xffffff, CONFIG.ambient));
    var key = new THREE.DirectionalLight(0xffffff, CONFIG.light);
    key.position.set(3, 4, 5);
    scene.add(key);
    var rim = new THREE.DirectionalLight(0xc9ff00, 0.18);
    rim.position.set(-4, -2, -3);
    scene.add(rim);

    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion:reduce)').matches;

    function loop(){
      if (!reduce) ball.rotation.y += CONFIG.speed;
      renderer.render(scene, camera);
      requestAnimationFrame(loop);
    }
    loop();

    window.KtBall = {
      setImage: function(url){
        loader.load(url, function(nt){
          nt.colorSpace = THREE.SRGBColorSpace;
          nt.anisotropy = renderer.capabilities.getMaxAnisotropy();
          if (mat.map) mat.map.dispose();
          mat.map = nt;
          mat.needsUpdate = true;
          CONFIG.imageUrl = url;
        });
      },
      setSpeed: function(v){ CONFIG.speed = v; },
      ball: ball, scene: scene, renderer: renderer
    };
  }

  function loadThree(cb){
    if (window.THREE) return cb();
    var s = document.createElement('script');
    s.src = 'https://cdnjs.cloudflare.com/ajax/libs/three.js/0.160.0/three.min.js';
    s.onload = cb;
    document.head.appendChild(s);
  }

  if (document.readyState === 'loading'){
    document.addEventListener('DOMContentLoaded', function(){ loadThree(start); });
  } else {
    loadThree(start);
  }
})();
