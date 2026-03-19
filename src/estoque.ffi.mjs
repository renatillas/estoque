// Estoque - Rapier3D FFI for Gleam
//
// This module provides JavaScript bindings to Rapier3D physics engine.
// Rapier uses WASM and requires async initialization before use.

import { Result$Ok, Result$Error, toList } from "../gleam_stdlib/gleam.mjs";

// Rapier module - loaded dynamically
let RAPIER = null;

/**
 * Initialize the Rapier WASM module.
 * Must be called before using any other functions.
 */
export async function init() {
  if (RAPIER !== null) {
    return Result$Ok(RAPIER);
  }

  try {
    // Dynamic import of Rapier
    const rapierModule = await import("@dimforge/rapier3d-compat");
    await rapierModule.default.init();
    RAPIER = rapierModule.default;
    return Result$Ok(RAPIER);
  } catch (e) {
    return Result$Error(e.message || "Failed to initialize Rapier");
  }
}

// === WORLD ===

export function createWorld(_physics, gravityX, gravityY, gravityZ) {
  const gravity = { x: gravityX, y: gravityY, z: gravityZ };
  const world = new RAPIER.World(gravity);

  // Create event queue for collision events
  world._eventQueue = new RAPIER.EventQueue(true);

  return world;
}

export function stepWorld(world) {
  world.step(world._eventQueue);
}

export function setGravity(world, x, y, z) {
  world.gravity = { x, y, z };
}

export function getGravity(world) {
  const g = world.gravity;
  return [g.x, g.y, g.z];
}

// === RIGID BODY DESCRIPTORS ===

export function rigidBodyDescDynamic() {
  return RAPIER.RigidBodyDesc.dynamic();
}

export function rigidBodyDescFixed() {
  return RAPIER.RigidBodyDesc.fixed();
}

export function rigidBodyDescKinematicPositionBased() {
  return RAPIER.RigidBodyDesc.kinematicPositionBased();
}

export function rigidBodyDescKinematicVelocityBased() {
  return RAPIER.RigidBodyDesc.kinematicVelocityBased();
}

export function setRigidBodyDescTranslation(desc, x, y, z) {
  return desc.setTranslation(x, y, z);
}

export function setRigidBodyDescRotation(desc, x, y, z, w) {
  return desc.setRotation({ x, y, z, w });
}

export function setRigidBodyDescLinvel(desc, x, y, z) {
  return desc.setLinvel(x, y, z);
}

export function setRigidBodyDescAngvel(desc, x, y, z) {
  return desc.setAngvel({ x, y, z });
}

export function setRigidBodyDescLinearDamping(desc, damping) {
  return desc.setLinearDamping(damping);
}

export function setRigidBodyDescAngularDamping(desc, damping) {
  return desc.setAngularDamping(damping);
}

export function setRigidBodyDescCcdEnabled(desc, enabled) {
  return desc.setCcdEnabled(enabled);
}

export function setRigidBodyDescEnabledRotations(desc, rx, ry, rz) {
  return desc.enabledRotations(rx, ry, rz);
}

// === RIGID BODY CREATION & ACCESS ===

export function createRigidBody(desc, world) {
  return world.createRigidBody(desc);
}

export function removeBody(world, body) {
  world.removeRigidBody(body);
}

// === RIGID BODY PROPERTIES ===

export function getBodyTranslation(body) {
  const t = body.translation();
  return [t.x, t.y, t.z];
}

export function getBodyRotation(body) {
  const r = body.rotation();
  return [r.x, r.y, r.z, r.w];
}

export function setBodyTranslation(body, x, y, z) {
  body.setTranslation({ x, y, z }, true);
}

export function setBodyRotation(body, x, y, z, w) {
  body.setRotation({ x, y, z, w }, true);
}

export function getBodyLinvel(body) {
  const v = body.linvel();
  return [v.x, v.y, v.z];
}

export function setBodyLinvel(body, x, y, z) {
  body.setLinvel({ x, y, z }, true);
}

export function getBodyAngvel(body) {
  const v = body.angvel();
  return [v.x, v.y, v.z];
}

export function setBodyAngvel(body, x, y, z) {
  body.setAngvel({ x, y, z }, true);
}

export function isBodySleeping(body) {
  return body.isSleeping();
}

export function wakeUpBody(body) {
  body.wakeUp();
}

export function sleepBody(body) {
  body.sleep();
}

// === FORCES & IMPULSES ===

export function applyForce(body, fx, fy, fz) {
  body.addForce({ x: fx, y: fy, z: fz }, true);
}

export function applyImpulse(body, ix, iy, iz) {
  body.applyImpulse({ x: ix, y: iy, z: iz }, true);
}

export function applyTorque(body, tx, ty, tz) {
  body.addTorque({ x: tx, y: ty, z: tz }, true);
}

export function applyTorqueImpulse(body, tx, ty, tz) {
  body.applyTorqueImpulse({ x: tx, y: ty, z: tz }, true);
}

export function applyForceAtPoint(body, fx, fy, fz, px, py, pz) {
  body.addForceAtPoint({ x: fx, y: fy, z: fz }, { x: px, y: py, z: pz }, true);
}

export function applyImpulseAtPoint(body, ix, iy, iz, px, py, pz) {
  body.applyImpulseAtPoint({ x: ix, y: iy, z: iz }, { x: px, y: py, z: pz }, true);
}

// === COLLIDER DESCRIPTORS ===

export function colliderDescBall(radius) {
  return RAPIER.ColliderDesc.ball(radius);
}

export function colliderDescCuboid(hx, hy, hz) {
  return RAPIER.ColliderDesc.cuboid(hx, hy, hz);
}

export function colliderDescCapsule(halfHeight, radius) {
  return RAPIER.ColliderDesc.capsule(halfHeight, radius);
}

export function colliderDescCylinder(halfHeight, radius) {
  return RAPIER.ColliderDesc.cylinder(halfHeight, radius);
}

export function colliderDescCone(halfHeight, radius) {
  return RAPIER.ColliderDesc.cone(halfHeight, radius);
}

export function setColliderDescFriction(desc, friction) {
  return desc.setFriction(friction);
}

export function setColliderDescRestitution(desc, restitution) {
  return desc.setRestitution(restitution);
}

export function setColliderDescDensity(desc, density) {
  return desc.setDensity(density);
}

export function setColliderDescSensor(desc, isSensor) {
  return desc.setSensor(isSensor);
}

export function setColliderDescTranslation(desc, x, y, z) {
  return desc.setTranslation(x, y, z);
}

export function setColliderDescRotation(desc, x, y, z, w) {
  return desc.setRotation({ x, y, z, w });
}


export function setColliderDescCollisionGroups(desc, groups) {
  return desc.setCollisionGroups(groups);
}

export function setColliderDescActiveEvents(desc, events) {
  if (events == true) {
    return desc.setActiveEvents(RAPIER.ActiveEvents.COLLISION_EVENTS);
  }
  return desc;
}

// === COLLIDER CREATION ===

export function createCollider(desc, world, parentBody) {
  return world.createCollider(desc, parentBody);
}

export function colliderId(collider) {
  return collider.handle;
}

export function removeCollider(world, collider) {
  world.removeCollider(collider, true);
}

// === RAYCASTING ===

export function castRayRaw(world, originX, originY, originZ, dirX, dirY, dirZ, maxToi, solid) {
  const ray = new RAPIER.Ray(
    { x: originX, y: originY, z: originZ },
    { x: dirX, y: dirY, z: dirZ }
  );

  const hit = world.castRay(ray, maxToi, solid);

  if (hit === null) {
    return Result$Error();
  }

  const collider = world.getCollider(hit.collider);

  // If the collider was removed between the ray hit and now, return Error
  if (!collider) {
    return Result$Error();
  }

  const point = ray.pointAt(hit.timeOfImpact);

  return Result$Ok([
    [point.x, point.y, point.z],
    collider,
    hit.timeOfImpact
  ]);
}

// === COLLISION EVENTS ===

export function drainCollisionEventsRaw(world) {
  const events = [];

  world._eventQueue.drainCollisionEvents((handle1, handle2, started) => {
    const c1 = world.getCollider(handle1);
    const c2 = world.getCollider(handle2);
    // Skip events where either collider was removed
    if (!c1 || !c2) return;
    const isSensor = c1.isSensor() || c2.isSensor();
    events.push([c1, c2, started, isSensor]);
  });

  return toList(events);
}
