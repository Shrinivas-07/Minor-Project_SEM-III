import React, { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';

const SATELLITE_COLORS = [
  0x3b82f6, // Software & AI
  0x06b6d4, // Aviation & Space
  0x10b981, // Medical & Bio
  0xf43f5e, // Design & Creative
  0xf59e0b, // Govt & Law
  0x8b5cf6, // Finance & Quant
  0xea580c, // Core Engineering
  0x16a34a, // Green Tech
];

/**
 * HeroCompass3D — Real-Time Interactive WebGL 3D Orbital Career Compass
 * Drag to orbit in 3D space, responds to cursor parallax, scroll tilt, and active field accent color.
 * Falls back gracefully to a layered 3D CSS badge if WebGL is unavailable.
 */
export default function HeroCompass3D({
  accentHex = '#3B82F6',
  scrollTilt = 0,
  height = 310,
  className = '',
}) {
  const mountRef = useRef(null);
  const accentRef = useRef(accentHex);
  const scrollTiltRef = useRef(scrollTilt);
  const [webglFailed, setWebglFailed] = useState(false);

  useEffect(() => {
    accentRef.current = accentHex;
  }, [accentHex]);

  useEffect(() => {
    scrollTiltRef.current = scrollTilt;
  }, [scrollTilt]);

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    let renderer;
    try {
      renderer = new THREE.WebGLRenderer({
        antialias: true,
        alpha: true,
        powerPreference: 'high-performance',
      });
    } catch {
      setWebglFailed(true);
      return;
    }

    const width = container.clientWidth || 360;
    const h = container.clientHeight || height;

    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.setSize(width, h);
    container.innerHTML = '';
    container.appendChild(renderer.domElement);

    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(42, width / h, 0.1, 100);
    camera.position.set(0, 0.25, 6.4);

    // Three-point studio lighting for crisp 3D depth
    const ambient = new THREE.AmbientLight(0xffffff, 0.9);
    scene.add(ambient);

    const keyLight = new THREE.DirectionalLight(0xffffff, 1.8);
    keyLight.position.set(4, 5, 6);
    scene.add(keyLight);

    const rimLight = new THREE.PointLight(0x38bdf8, 2.2, 18);
    rimLight.position.set(-4, -2, 4);
    scene.add(rimLight);

    const warmLight = new THREE.PointLight(0xf59e0b, 1.4, 16);
    warmLight.position.set(3, -3, -2);
    scene.add(warmLight);

    const rootGroup = new THREE.Group();
    scene.add(rootGroup);

    // 1. Central Faceted Crystal Core
    const coreGeo = new THREE.IcosahedronGeometry(1.18, 0);
    const coreMat = new THREE.MeshPhysicalMaterial({
      color: new THREE.Color(accentRef.current),
      roughness: 0.18,
      metalness: 0.25,
      clearcoat: 0.9,
      clearcoatRoughness: 0.12,
      flatShading: true,
    });
    const coreMesh = new THREE.Mesh(coreGeo, coreMat);
    rootGroup.add(coreMesh);

    // Wireframe geometric halo around core
    const wireGeo = new THREE.IcosahedronGeometry(1.42, 0);
    const wireMat = new THREE.MeshBasicMaterial({
      color: 0x93c5fd,
      wireframe: true,
      transparent: true,
      opacity: 0.28,
    });
    const wireMesh = new THREE.Mesh(wireGeo, wireMat);
    rootGroup.add(wireMesh);

    // 2. Sculpted North-East Compass Arrow Ring
    const ringGeo = new THREE.TorusGeometry(2.05, 0.045, 16, 96);
    const ringMat = new THREE.MeshStandardMaterial({
      color: 0xe2e8f0,
      metalness: 0.65,
      roughness: 0.22,
    });
    const ring1 = new THREE.Mesh(ringGeo, ringMat);
    ring1.rotation.x = Math.PI * 0.36;
    ring1.rotation.y = Math.PI * 0.12;
    rootGroup.add(ring1);

    const ring2Geo = new THREE.TorusGeometry(2.45, 0.03, 14, 96);
    const ring2Mat = new THREE.MeshStandardMaterial({
      color: 0x818cf8,
      metalness: 0.5,
      roughness: 0.3,
      transparent: true,
      opacity: 0.72,
    });
    const ring2 = new THREE.Mesh(ring2Geo, ring2Mat);
    ring2.rotation.x = -Math.PI * 0.28;
    ring2.rotation.z = Math.PI * 0.18;
    rootGroup.add(ring2);

    // 3. Eight Color-Science Field Satellites orbiting smoothly
    const satellites = [];
    const satGeo = new THREE.OctahedronGeometry(0.22, 0);
    SATELLITE_COLORS.forEach((hex, idx) => {
      const mat = new THREE.MeshStandardMaterial({
        color: hex,
        roughness: 0.2,
        metalness: 0.3,
        emissive: hex,
        emissiveIntensity: 0.22,
      });
      const mesh = new THREE.Mesh(satGeo, mat);
      const angle = (idx / SATELLITE_COLORS.length) * Math.PI * 2;
      const radius = idx % 2 === 0 ? 2.05 : 2.45;
      const yTilt = idx % 2 === 0 ? 0.55 : -0.5;
      satellites.push({ mesh, angle, radius, yTilt, speed: idx % 2 === 0 ? 0.36 : -0.28 });
      rootGroup.add(mesh);
    });

    // Interactive Drag & Hover Inertia
    let isDragging = false;
    let prevX = 0;
    let prevY = 0;
    let targetRotX = 0.18;
    let targetRotY = -0.35;
    let velX = 0;
    let velY = 0;

    const canvas = renderer.domElement;
    canvas.style.touchAction = 'pan-y';

    const onPointerDown = (e) => {
      isDragging = true;
      prevX = e.clientX;
      prevY = e.clientY;
    };

    const onPointerMove = (e) => {
      if (isDragging) {
        const dx = e.clientX - prevX;
        const dy = e.clientY - prevY;
        velY = dx * 0.008;
        velX = dy * 0.008;
        targetRotY += velY;
        targetRotX = Math.max(-1.1, Math.min(1.1, targetRotX + velX));
        prevX = e.clientX;
        prevY = e.clientY;
      } else {
        const rect = canvas.getBoundingClientRect();
        const nx = ((e.clientX - rect.left) / rect.width - 0.5) * 0.35;
        const ny = ((e.clientY - rect.top) / rect.height - 0.5) * 0.25;
        velY = nx * 0.02;
        velX = ny * 0.02;
      }
    };

    const onPointerUp = () => {
      isDragging = false;
    };

    canvas.addEventListener('pointerdown', onPointerDown);
    window.addEventListener('pointermove', onPointerMove, { passive: true });
    window.addEventListener('pointerup', onPointerUp);

    const onResize = () => {
      if (!container) return;
      const w = container.clientWidth || 360;
      const newH = container.clientHeight || height;
      camera.aspect = w / newH;
      camera.updateProjectionMatrix();
      renderer.setSize(w, newH);
    };
    window.addEventListener('resize', onResize);

    let rafId = 0;
    const clock = new THREE.Clock();
    const targetColor = new THREE.Color(accentRef.current);

    const animate = () => {
      rafId = requestAnimationFrame(animate);
      const t = clock.getElapsedTime();

      targetColor.set(accentRef.current);
      coreMat.color.lerp(targetColor, 0.06);
      rimLight.color.lerp(targetColor, 0.05);

      if (!isDragging) {
        targetRotY += 0.0038 + velY * 0.15;
        velX *= 0.92;
        velY *= 0.92;
      }

      rootGroup.rotation.y += (targetRotY - rootGroup.rotation.y) * 0.08;
      rootGroup.rotation.x += (targetRotX + scrollTiltRef.current * 0.35 - rootGroup.rotation.x) * 0.08;
      rootGroup.position.y = Math.sin(t * 1.4) * 0.1;

      coreMesh.rotation.y = t * 0.25;
      wireMesh.rotation.y = -t * 0.18;
      wireMesh.rotation.z = t * 0.12;
      ring1.rotation.z = t * 0.22;
      ring2.rotation.y = -t * 0.16;

      satellites.forEach((s) => {
        const a = s.angle + t * s.speed;
        s.mesh.position.set(
          Math.cos(a) * s.radius,
          Math.sin(a * 1.2) * s.yTilt,
          Math.sin(a) * s.radius
        );
        s.mesh.rotation.x = t * 0.9;
        s.mesh.rotation.y = t * 0.7;
      });

      renderer.render(scene, camera);
    };
    animate();

    return () => {
      cancelAnimationFrame(rafId);
      canvas.removeEventListener('pointerdown', onPointerDown);
      window.removeEventListener('pointermove', onPointerMove);
      window.removeEventListener('pointerup', onPointerUp);
      window.removeEventListener('resize', onResize);
      coreGeo.dispose();
      coreMat.dispose();
      wireGeo.dispose();
      wireMat.dispose();
      ringGeo.dispose();
      ringMat.dispose();
      ring2Geo.dispose();
      ring2Mat.dispose();
      satGeo.dispose();
      renderer.dispose();
    };
  }, [height]);

  if (webglFailed) {
    return (
      <div
        className={`flex items-center justify-center rounded-3xl bg-cosmic-950/60 border border-white/15 ${className}`}
        style={{ height }}
      >
        <div
          className="w-28 h-28 rounded-3xl shadow-2xl border-2 border-white/25 rotate-12 transition-colors duration-500"
          style={{
            background: `linear-gradient(135deg, ${accentHex}, #17153B)`,
          }}
        />
      </div>
    );
  }

  return (
    <div
      ref={mountRef}
      data-cursor="Drag 3D"
      data-cursor-color={accentHex}
      className={`w-full cursor-grab active:cursor-grabbing select-none ${className}`}
      style={{ height }}
      aria-label="Interactive 3D ClearPath Career Orbit"
    />
  );
}
