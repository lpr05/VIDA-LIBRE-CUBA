import * as THREE from 'https://esm.sh/three@0.170.0';

export function mountWorld3D(root, options = {}) {
  if (!root || root.dataset.worldMounted === 'yes') return;
  root.dataset.worldMounted = 'yes';
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x9bb9c8);
  scene.fog = new THREE.Fog(0x9bb9c8, 38, 115);
  const camera = new THREE.PerspectiveCamera(62, 1, 0.1, 180);
  const renderer = new THREE.WebGLRenderer({ antialias: false, powerPreference: 'low-power' });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
  renderer.shadowMap.enabled = false;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  root.prepend(renderer.domElement);
  renderer.domElement.className = 'world-canvas';
  const hemi = new THREE.HemisphereLight(0xe4f4ff, 0x75604a, 2.1); scene.add(hemi);
  const sun = new THREE.DirectionalLight(0xffe0ae, 2.0); sun.position.set(-18, 28, 12); scene.add(sun);

  const mat = (color, roughness=0.9) => new THREE.MeshStandardMaterial({color, roughness});
  const groundMat=mat(0x8a8a78), roadMat=mat(0x333a3c), sidewalkMat=mat(0xb8aa91);
  const box=(w,h,d,m,x,y,z,parent=scene)=>{const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(x,y,z);parent.add(o);return o;};
  box(120,.25,120,groundMat,0,-.2,0);
  box(120,.12,14,roadMat,0,-.02,0);
  box(120,.22,3,sidewalkMat,0,.05,8.5); box(120,.22,3,sidewalkMat,0,.05,-8.5);
  const lineMat=mat(0xd8cda6); for(let x=-55;x<55;x+=8) box(3,.025,.12,lineMat,x,.12,0);

  const buildingColors=[0xd5b58b,0xb9c3ae,0xd8d0b8,0xc77f64,0x9eb8b0,0xe1c68f];
  const windowMat=mat(0x273e48,.45), trim=mat(0xf1dfbd);
  function building(x,z,w,h,d,color,front= z>0 ? -1:1){
    const g=new THREE.Group();g.position.set(x,0,z);scene.add(g);
    box(w,h,d,mat(color),0,h/2,0,g);
    box(w+.25,.22,d+.25,mat(0x8a5e42),0,h+.05,0,g);
    const floors=Math.max(1,Math.floor(h/3.1)), cols=Math.max(2,Math.floor(w/2.7));
    for(let f=0;f<floors;f++) for(let c=0;c<cols;c++){
      const xx=-w/2+(c+.5)*w/cols, yy=1.3+f*2.8;
      if(yy>h-.6) continue;
      box(.82,1.15,.08,windowMat,xx,yy,front*(d/2+.045),g);
      box(.94,.10,.15,trim,xx,yy-.62,front*(d/2+.08),g);
      if((c+f)%3===0) box(1.02,.10,.42,mat(0xeee0c7),xx,yy-.72,front*(d/2+.2),g);
    }
    return g;
  }
  for(let i=0;i<12;i++){
    const x=-48+i*8.8, h=8+(i%4)*2.4;
    building(x,15,7,h,9,buildingColors[i%buildingColors.length],-1);
    building(x,-15,7,h-1,9,buildingColors[(i+2)%buildingColors.length],1);
  }
  // balconies, doors and a small corner bodega
  for(let x=-42;x<48;x+=17){
    box(3.2,.16,.9,mat(0x4d514a),x,2.9,10.1);
    box(.12,.8,.12,trim,x-1.5,2.5,10.45); box(.12,.8,.12,trim,x+1.5,2.5,10.45);
  }
  const sign=box(5.2,.9,.12,mat(0x315d4d),-19,3.4,10.2);
  const signCanvas=document.createElement('canvas');signCanvas.width=512;signCanvas.height=128;
  const ctx=signCanvas.getContext('2d');ctx.fillStyle='#315d4d';ctx.fillRect(0,0,512,128);ctx.fillStyle='#fff4d7';ctx.font='bold 58px sans-serif';ctx.textAlign='center';ctx.fillText('BODEGA',256,83);
  const tex=new THREE.CanvasTexture(signCanvas);sign.material=new THREE.MeshBasicMaterial({map:tex});

  const traffic=[];
  function car(x,z,color,rot=0,speed=0){
    const g=new THREE.Group();g.position.set(x,0,z);g.rotation.y=rot;scene.add(g);
    box(3.6,.85,1.75,mat(color),0,.85,0,g); box(2.0,.72,1.5,mat(0x9fc0c9,.35),-.15,1.55,0,g);
    const wheelMat=mat(0x17191a); const wheels=[]; for(const wx of [-1.15,1.15])for(const wz of [-.9,.9]){
      const wh=new THREE.Mesh(new THREE.CylinderGeometry(.39,.39,.2,12),wheelMat);wh.rotation.z=Math.PI/2;wh.position.set(wx,.42,wz);g.add(wh);wheels.push(wh);
    }
    if(speed) traffic.push({group:g,wheels,speed,axis:'x'});
    box(.15,.22,.25,mat(0xffe2a0),1.83,.9,-.55,g);box(.15,.22,.25,mat(0xffe2a0),1.83,.9,.55,g);
    return g;
  }
  car(-8,5,0x8e3428,Math.PI/2,2.1); car(8,-5,0xd8c9a7,-Math.PI/2,-1.6); car(30,5,0x294e73,Math.PI/2,1.3);
  // palms
  for(const x of [-36,-4,25,44]){
    const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.22,.36,5,7),mat(0x79533a));trunk.position.set(x,2.5,9.5);scene.add(trunk);
    for(let k=0;k<7;k++){const leaf=new THREE.Mesh(new THREE.ConeGeometry(.28,3.6,5),mat(0x32664a));leaf.position.set(x+Math.cos(k)*1.25,5.2,9.5+Math.sin(k)*1.25);leaf.rotation.z=Math.cos(k)*.8;leaf.rotation.x=Math.sin(k)*.8;scene.add(leaf);}
  }
  // player placeholder with human proportions; replaceable with a detailed GLB character later
  const player=new THREE.Group();scene.add(player);
  const skin=mat(0x9b684d), shirt=mat(0xd7d1c1), pants=mat(0x293b4b), shoes=mat(0x242322), hair=mat(0x211c19);
  const sphere=(r,m,x,y,z,parent)=>{const o=new THREE.Mesh(new THREE.SphereGeometry(r,12,10),m);o.position.set(x,y,z);parent.add(o);return o;};
  box(.68,.85,.34,shirt,0,1.55,0,player);
  sphere(.29,skin,0,2.2,0,player);sphere(.3,hair,0,2.39,-.02,player);
  const limbs=[];
  for(const side of [-1,1]){
    const arm=new THREE.Mesh(new THREE.CapsuleGeometry(.105,.62,3,7),shirt);arm.position.set(side*.48,1.55,0);arm.rotation.z=side*.13;player.add(arm);limbs.push(arm);
    const leg=new THREE.Mesh(new THREE.CapsuleGeometry(.13,.72,3,7),pants);leg.position.set(side*.2,.65,0);player.add(leg);limbs.push(leg);
    box(.25,.13,.42,shoes,side*.2,.12,.06,player);
  }
  player.position.set(0,0,2.2);
  let yaw=0, pitch=.28, moveX=0, moveY=0, running=false, walking=0, last=performance.now();
  const joystick=root.querySelector('.world-stick'), knob=root.querySelector('.world-knob');
  let joyPointer=null, dragPointer=null, lastX=0,lastY=0;
  const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
  function joyStart(e){e.preventDefault();joyPointer=e.pointerId;joystick.setPointerCapture(e.pointerId);joyMove(e);}
  function joyMove(e){if(e.pointerId!==joyPointer)return;const r=joystick.getBoundingClientRect(),dx=e.clientX-(r.left+r.width/2),dy=e.clientY-(r.top+r.height/2),len=Math.hypot(dx,dy),s=Math.min(1,len/(r.width*.36));moveX=dx/(len||1)*s;moveY=dy/(len||1)*s;knob.style.transform=`translate(${moveX*29}px,${moveY*29}px)`;}
  function joyEnd(e){if(e.pointerId!==joyPointer)return;joyPointer=null;moveX=moveY=0;knob.style.transform='translate(0,0)';}
  joystick.addEventListener('pointerdown',joyStart);joystick.addEventListener('pointermove',joyMove);joystick.addEventListener('pointerup',joyEnd);joystick.addEventListener('pointercancel',joyEnd);
  renderer.domElement.addEventListener('pointerdown',e=>{dragPointer=e.pointerId;lastX=e.clientX;lastY=e.clientY;renderer.domElement.setPointerCapture(e.pointerId);});
  renderer.domElement.addEventListener('pointermove',e=>{if(dragPointer!==e.pointerId)return;const dx=e.clientX-lastX,dy=e.clientY-lastY;lastX=e.clientX;lastY=e.clientY;yaw-=dx*.006;pitch=clamp(pitch+dy*.003,-.1,.85);});
  renderer.domElement.addEventListener('pointerup',()=>dragPointer=null);renderer.domElement.addEventListener('pointercancel',()=>dragPointer=null);
  const keys={};const down=e=>{keys[e.key.toLowerCase()]=true;};const up=e=>{keys[e.key.toLowerCase()]=false;};window.addEventListener('keydown',down);window.addEventListener('keyup',up);
  const resize=()=>{const w=root.clientWidth,h=root.clientHeight;camera.aspect=w/Math.max(h,1);camera.updateProjectionMatrix();renderer.setSize(w,h,false);};new ResizeObserver(resize).observe(root);resize();
  let active=true;
  function frame(now){
    if(!active)return;requestAnimationFrame(frame);
    const dt=Math.min((now-last)/1000,.05);last=now;
    for(const vehicle of traffic){vehicle.group.position.x+=vehicle.speed*dt;if(vehicle.group.position.x>58)vehicle.group.position.x=-58;if(vehicle.group.position.x< -58)vehicle.group.position.x=58;for(const wheel of vehicle.wheels)wheel.rotation.x+=vehicle.speed*dt*1.8;}
    let ax=moveX+(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);
    let ay=moveY+(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0);
    const len=Math.hypot(ax,ay);if(len>1){ax/=len;ay/=len;}
    const forward=new THREE.Vector3(-Math.sin(yaw),0,-Math.cos(yaw)), right=new THREE.Vector3(Math.cos(yaw),0,-Math.sin(yaw));
    const velocity=forward.multiplyScalar(-ay).add(right.multiplyScalar(ax));
    if(velocity.lengthSq()>.01){velocity.normalize();player.position.addScaledVector(velocity,dt*(keys.shift?7:4));player.rotation.y=Math.atan2(velocity.x,velocity.z);walking+=dt*9;}
    limbs[0].rotation.x=Math.sin(walking)*.45;limbs[1].rotation.x=-Math.sin(walking)*.45;limbs[2].rotation.x=-Math.sin(walking)*.55;limbs[3].rotation.x=Math.sin(walking)*.55;
    player.position.x=clamp(player.position.x,-52,52);player.position.z=clamp(player.position.z,-5.8,5.8);
    const target=new THREE.Vector3(player.position.x+Math.sin(yaw)*8,player.position.y+4.2+pitch*3,player.position.z+Math.cos(yaw)*8);
    camera.position.lerp(target,1-Math.exp(-dt*5));camera.lookAt(player.position.x,1.25,player.position.z);
    renderer.render(scene,camera);
  }
  requestAnimationFrame(frame);
  return ()=>{active=false;window.removeEventListener('keydown',down);window.removeEventListener('keyup',up);renderer.dispose();root.dataset.worldMounted='no';};
}
