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
    return Result$Ok();
  }

  try {
    // Dynamic import of Rapier
    const rapierModule = await import("@dimforge/rapier3d-compat");
    await rapierModule.default.init();
    RAPIER = rapierModule.default;
    return Result$Ok(undefined);
  } catch (e) {
    return Result$Error(e.message || "Failed to initialize Rapier");
  }
}

// === WORLD ===

export function createWorld(gravityX, gravityY, gravityZ) {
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

// === RIGID BODY CREATION & ACCESS ===

export function createRigidBody(world, desc) {
  return world.createRigidBody(desc);
}

export function getRigidBody(world, handle) {
  const body = world.getRigidBody(handle);
  if (body === null || body === undefined) {
    return Result$Error();
  }
  return Result$Ok(body);
}

export function removeRigidBody(world, handle) {
  world.removeRigidBody(world.getRigidBody(handle));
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

export function collisionGroups(membership, filter) {
  // Upper 16 bits = membership, lower 16 bits = filter
  return ((membership & 0xFFFF) << 16) | (filter & 0xFFFF);
}

export function setColliderDescCollisionGroups(desc, groups) {
  return desc.setCollisionGroups(Number(groups));
}

// === COLLIDER CREATION ===

export function createCollider(world, desc, parentHandle) {
  const parent = world.getRigidBody(parentHandle);
  return world.createCollider(desc, parent);
}

export function removeCollider(world, handle) {
  world.removeCollider(world.getCollider(handle), true);
}

export function getColliderParent(world, handle) {
  const collider = world.getCollider(handle);
  if (!collider) {
    return Result$Error();
  }
  const parent = collider.parent();
  if (parent === null || parent === undefined) {
    return Result$Error();
  }
  return Result$Ok(parent);
}

// === RAYCASTING ===

export function castRay(world, originX, originY, originZ, dirX, dirY, dirZ, maxToi, solid) {
  const ray = new RAPIER.Ray(
    { x: originX, y: originY, z: originZ },
    { x: dirX, y: dirY, z: dirZ }
  );

  const hit = world.castRay(ray, maxToi, solid);

  if (hit === null) {
    return Result$Error();
  }

  // Store ray and hit info for later retrieval
  return Result$Ok({
    _ray: ray,
    _hit: hit,
    _world: world,
  });
}

export function getRaycastHitPoint(hitData) {
  const point = hitData._ray.pointAt(hitData._hit.toi);
  return [point.x, point.y, point.z];
}

export function getRaycastHitNormal(hitData) {
  const collider = hitData._world.getCollider(hitData._hit.collider);
  const normal = collider.castRayAndGetNormal(hitData._ray, hitData._hit.toi, true);
  if (normal) {
    return [normal.normal.x, normal.normal.y, normal.normal.z];
  }
  return [0, 1, 0]; // Default up normal
}

export function getRaycastHitCollider(hitData) {
  return hitData._hit.collider;
}

export function getRaycastHitToi(hitData) {
  return hitData._hit.toi;
}

// === COLLISION EVENTS ===

export function drainCollisionEvents(world) {
  const events = [];

  world._eventQueue.drainCollisionEvents((handle1, handle2, started) => {
    events.push({
      _type: started ? "started" : "stopped",
      _collider1: handle1,
      _collider2: handle2,
      _sensor: false, // Will be determined below
    });
  });

  // Check if either collider is a sensor
  for (const event of events) {
    const c1 = world.getCollider(event._collider1);
    const c2 = world.getCollider(event._collider2);
    event._sensor = (c1 && c1.isSensor()) || (c2 && c2.isSensor());
  }

  return toList(events);
}

export function getCollisionEventType(event) {
  return event._type;
}

export function getCollisionEventColliders(event) {
  return [event._collider1, event._collider2];
}

export function isCollisionEventSensor(event) {
  return event._sensor;
}

// === CHARACTER CONTROLLER ===

export function createCharacterController(offset) {
  return new RAPIER.KinematicCharacterController(offset);
}

export function computeCharacterMovement(controller, world, colliderHandle, desiredX, desiredY, desiredZ) {
  const collider = world.getCollider(colliderHandle);

  controller.computeColliderMovement(
    collider,
    { x: desiredX, y: desiredY, z: desiredZ },
    RAPIER.QueryFilterFlags.EXCLUDE_SENSORS,
    null
  );

  const movement = controller.computedMovement();
  return [movement.x, movement.y, movement.z];
}

export function isCharacterGrounded(controller) {
  return controller.computedGrounded();
}

export function setCharacterAutostep(controller, maxHeight, minWidth, includeDynamic) {
  controller.enableAutostep(maxHeight, minWidth, includeDynamic);
}

export function setCharacterMaxSlopeClimbAngle(controller, angle) {
  controller.setMaxSlopeClimbAngle(angle);
}

/**
 * Get the RAPIER module reference for use by other FFI modules.
 */
export function getRapier() {
  return RAPIER;
}

// === UTILITIES ===

export function handleToInt(handle) {
  // Rapier handles have a raw() method or can be used directly as numbers
  return typeof handle.raw === 'function' ? handle.raw() : Number(handle);
}

export function colliderHandleToInt(handle) {
  return typeof handle.raw === 'function' ? handle.raw() : Number(handle);
}
