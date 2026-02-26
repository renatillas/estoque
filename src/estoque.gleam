import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/result
import quaternion.{type Quaternion}
import vec/vec3.{type Vec3}

type RawVector3 =
  #(Float, Float, Float)

type RawQuaternion =
  #(Float, Float, Float, Float)

pub type World

pub type RigidBody

pub type Collider

pub type RigidBodyBuilder

pub type ColliderBuilder

pub type BodyType {
  Dynamic
  Fixed
  KinematicPosition
  KinematicVelocity
}

pub type ColliderShape {
  Cuboid(half_x: Float, half_y: Float, half_z: Float)
  Ball(radius: Float)
  Capsule(half_height: Float, radius: Float)
  Cylinder(half_height: Float, radius: Float)
  Cone(half_height: Float, radius: Float)
}

pub type CollisionEventType {
  CollisionStarted
  CollisionStopped
}

pub type CollisionEvent {
  CollisionEvent(
    collider_a: Collider,
    collider_b: Collider,
    event_type: CollisionEventType,
    is_sensor: Bool,
  )
}

pub type RaycastHit {
  RaycastHit(point: Vec3(Float), collider: Collider, time_of_impact: Float)
}

@external(javascript, "./estoque.ffi.mjs", "init")
pub fn init() -> Promise(Result(Nil, String))

pub fn new_world(gravity: Vec3(Float)) -> World {
  do_create_world(gravity.x, gravity.y, gravity.z)
}

@external(javascript, "./estoque.ffi.mjs", "createWorld")
fn do_create_world(
  gravity_x: Float,
  gravity_y: Float,
  gravity_z: Float,
) -> World

@external(javascript, "./estoque.ffi.mjs", "stepWorld")
pub fn step(world: World) -> Nil

pub fn set_gravity(world: World, gravity: Vec3(Float)) -> Nil {
  do_set_gravity(world, gravity.x, gravity.y, gravity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setGravity")
fn do_set_gravity(world: World, x: Float, y: Float, z: Float) -> Nil

pub fn get_gravity(world: World) -> Vec3(Float) {
  do_get_gravity(world)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getGravity")
fn do_get_gravity(world: World) -> RawVector3

pub fn rigid_body(body_type: BodyType) -> RigidBodyBuilder {
  case body_type {
    Dynamic -> dynamic()
    Fixed -> fixed()
    KinematicPosition -> kinematic_position()
    KinematicVelocity -> kinematic_velocity()
  }
}

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescDynamic")
fn dynamic() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescFixed")
fn fixed() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicPositionBased")
fn kinematic_position() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicVelocityBased")
fn kinematic_velocity() -> RigidBodyBuilder

pub fn translation(
  builder: RigidBodyBuilder,
  translation: Vec3(Float),
) -> RigidBodyBuilder {
  do_translation(builder, translation.x, translation.y, translation.z)
}

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescTranslation")
fn do_translation(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

pub fn rotation(
  builder: RigidBodyBuilder,
  rotation: Quaternion,
) -> RigidBodyBuilder {
  do_rotation(builder, rotation.x, rotation.y, rotation.z, rotation.w)
}

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescRotation")
fn do_rotation(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> RigidBodyBuilder

pub fn linear_velocity(
  builder: RigidBodyBuilder,
  velocity: Vec3(Float),
) -> RigidBodyBuilder {
  do_linear_velocity(builder, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinvel")
fn do_linear_velocity(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

pub fn angular_velocity(
  builder: RigidBodyBuilder,
  velocity: Vec3(Float),
) -> RigidBodyBuilder {
  do_angular_velocity(builder, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngvel")
fn do_angular_velocity(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinearDamping")
pub fn linear_damping(
  builder: RigidBodyBuilder,
  damping: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngularDamping")
pub fn angular_damping(
  builder: RigidBodyBuilder,
  damping: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescCcdEnabled")
pub fn continous_collision_detection(
  builder: RigidBodyBuilder,
  enabled: Bool,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescEnabledRotations")
pub fn enabled_rotations(
  builder: RigidBodyBuilder,
  rx: Bool,
  ry: Bool,
  rz: Bool,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "createRigidBody")
pub fn new_rigidbody(builder: RigidBodyBuilder, world: World) -> RigidBody

@external(javascript, "./estoque.ffi.mjs", "removeBody")
pub fn remove_rigid_body(world: World, body: RigidBody) -> Nil

pub fn get_translation(body: RigidBody) -> Vec3(Float) {
  do_get_translation(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyTranslation")
fn do_get_translation(body: RigidBody) -> RawVector3

pub fn get_rotation(body: RigidBody) -> Quaternion {
  do_get_rotation(body)
  |> quaternion.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyRotation")
fn do_get_rotation(body: RigidBody) -> RawQuaternion

pub fn set_translation(body: RigidBody, position: Vec3(Float)) -> Nil {
  do_set_translation(body, position.x, position.y, position.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyTranslation")
fn do_set_translation(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

pub fn set_rotation(body: RigidBody, rotation: Quaternion) -> Nil {
  do_set_rotation(body, rotation.x, rotation.y, rotation.z, rotation.w)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyRotation")
fn do_set_rotation(
  body: RigidBody,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> Nil

pub fn get_linear_velocity(body: RigidBody) -> Vec3(Float) {
  do_get_linear_velocity(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyLinvel")
fn do_get_linear_velocity(body: RigidBody) -> RawVector3

pub fn set_linear_velocity(body: RigidBody, velocity: Vec3(Float)) -> Nil {
  do_set_linear_velocity(body, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyLinvel")
fn do_set_linear_velocity(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

pub fn get_angular_velocity(body: RigidBody) -> Vec3(Float) {
  do_get_angular_velocity(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyAngvel")
fn do_get_angular_velocity(body: RigidBody) -> RawVector3

pub fn set_angular_velocity(body: RigidBody, velocity: Vec3(Float)) -> Nil {
  do_set_angular_velocity(body, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyAngvel")
fn do_set_angular_velocity(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

@external(javascript, "./estoque.ffi.mjs", "isBodySleeping")
pub fn is_sleeping(body: RigidBody) -> Bool

@external(javascript, "./estoque.ffi.mjs", "wakeUpBody")
pub fn wake_up(body: RigidBody) -> Nil

@external(javascript, "./estoque.ffi.mjs", "sleepBody")
pub fn sleep(body: RigidBody) -> Nil

pub fn apply_force(body: RigidBody, force: Vec3(Float)) -> Nil {
  do_apply_force(body, force.x, force.y, force.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyForce")
fn do_apply_force(body: RigidBody, fx: Float, fy: Float, fz: Float) -> Nil

pub fn apply_impulse(body: RigidBody, impulse: Vec3(Float)) -> Nil {
  do_apply_impulse(body, impulse.x, impulse.y, impulse.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyImpulse")
fn do_apply_impulse(body: RigidBody, ix: Float, iy: Float, iz: Float) -> Nil

pub fn apply_torque(body: RigidBody, torque: Vec3(Float)) -> Nil {
  do_apply_torque(body, torque.x, torque.y, torque.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyTorque")
fn do_apply_torque(body: RigidBody, tx: Float, ty: Float, tz: Float) -> Nil

pub fn apply_torque_impulse(body: RigidBody, torque: Vec3(Float)) -> Nil {
  do_apply_torque_impulse(body, torque.x, torque.y, torque.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyTorqueImpulse")
fn do_apply_torque_impulse(
  body: RigidBody,
  tx: Float,
  ty: Float,
  tz: Float,
) -> Nil

pub fn apply_force_at_point(
  body: RigidBody,
  force: Vec3(Float),
  point: Vec3(Float),
) -> Nil {
  do_apply_force_at_point(
    body,
    force.x,
    force.y,
    force.z,
    point.x,
    point.y,
    point.z,
  )
}

@external(javascript, "./estoque.ffi.mjs", "applyForceAtPoint")
fn do_apply_force_at_point(
  body: RigidBody,
  fx: Float,
  fy: Float,
  fz: Float,
  px: Float,
  py: Float,
  pz: Float,
) -> Nil

pub fn apply_impulse_at_point(
  body: RigidBody,
  impulse: Vec3(Float),
  point: Vec3(Float),
) -> Nil {
  do_apply_impulse_at_point(
    body,
    impulse.x,
    impulse.y,
    impulse.z,
    point.x,
    point.y,
    point.z,
  )
}

@external(javascript, "./estoque.ffi.mjs", "applyImpulseAtPoint")
fn do_apply_impulse_at_point(
  body: RigidBody,
  ix: Float,
  iy: Float,
  iz: Float,
  px: Float,
  py: Float,
  pz: Float,
) -> Nil

pub fn collider(shape: ColliderShape) -> ColliderBuilder {
  case shape {
    Cuboid(hx, hy, hz) -> cuboid(hx, hy, hz)
    Ball(radius) -> ball(radius)
    Capsule(half_height, radius) -> capsule(half_height, radius)
    Cylinder(half_height, radius) -> cylinder(half_height, radius)
    Cone(half_height, radius) -> cone(half_height, radius)
  }
}

@external(javascript, "./estoque.ffi.mjs", "colliderDescBall")
fn ball(radius: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "colliderDescCuboid")
fn cuboid(hx: Float, hy: Float, hz: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "colliderDescCapsule")
fn capsule(half_height: Float, radius: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "colliderDescCylinder")
fn cylinder(half_height: Float, radius: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "colliderDescCone")
fn cone(half_height: Float, radius: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescFriction")
pub fn friction(builder: ColliderBuilder, friction: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescRestitution")
pub fn restitution(
  builder: ColliderBuilder,
  restitution: Float,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescDensity")
pub fn density(builder: ColliderBuilder, density: Float) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescSensor")
pub fn sensor(builder: ColliderBuilder, is_sensor: Bool) -> ColliderBuilder

pub fn collider_translation(
  builder: ColliderBuilder,
  translation: Vec3(Float),
) -> ColliderBuilder {
  do_collider_translation(builder, translation.x, translation.y, translation.z)
}

@external(javascript, "./estoque.ffi.mjs", "setColliderDescTranslation")
fn do_collider_translation(
  builder: ColliderBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> ColliderBuilder

pub fn collider_rotation(
  builder: ColliderBuilder,
  rotation: Quaternion,
) -> ColliderBuilder {
  do_collider_rotation(builder, rotation.x, rotation.y, rotation.z, rotation.w)
}

@external(javascript, "./estoque.ffi.mjs", "setColliderDescRotation")
fn do_collider_rotation(
  builder: ColliderBuilder,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> ColliderBuilder

pub fn new_collision_group(membership: Int, filter: Int) -> Int {
  int.bitwise_or(
    int.bitwise_shift_left(membership, 16),
    int.bitwise_and(filter, 0xFFFF),
  )
}

@external(javascript, "./estoque.ffi.mjs", "setColliderDescCollisionGroups")
pub fn collision_groups(
  builder: ColliderBuilder,
  groups: Int,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescActiveEvents")
pub fn set_collider_builder_active_events(
  builder: ColliderBuilder,
  bool: Bool,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "createCollider")
pub fn new_collider(
  builder: ColliderBuilder,
  world: World,
  parent: RigidBody,
) -> Collider

@external(javascript, "./estoque.ffi.mjs", "colliderId")
pub fn collider_id(collider: Collider) -> Int

@external(javascript, "./estoque.ffi.mjs", "removeCollider")
pub fn remove_collider(world: World, collider: Collider) -> Nil

pub fn cast_ray(
  world: World,
  origin origin: Vec3(Float),
  direction direction: Vec3(Float),
  max_time_of_impact max_time_of_impact: Float,
  hit_inside_shapes hit_inside_shapes: Bool,
) -> Result(RaycastHit, Nil) {
  use #(point, collider, time_of_impact) <- result.map(do_cast_ray(
    world,
    origin.x,
    origin.y,
    origin.z,
    direction.x,
    direction.y,
    direction.z,
    max_time_of_impact,
    hit_inside_shapes,
  ))
  RaycastHit(point: point |> vec3.from_tuple, collider:, time_of_impact:)
}

@external(javascript, "./estoque.ffi.mjs", "castRayRaw")
fn do_cast_ray(
  world: World,
  origin_x: Float,
  origin_y: Float,
  origin_z: Float,
  dir_x: Float,
  dir_y: Float,
  dir_z: Float,
  max_toi: Float,
  solid: Bool,
) -> Result(#(RawVector3, Collider, Float), Nil)

// COLLISION EVENTS ------------------------------------------------------------

/// Drain all collision events that occurred since the last drain.
///
/// Call this after stepping the world to process collision events.
/// Returns `CollisionEvent` records with `Collider` objects.
///
pub fn drain_collision_events(world: World) -> List(CollisionEvent) {
  do_drain_collision_events(world)
  |> list.map(fn(raw) {
    let #(a, b, started, is_sensor) = raw
    let event_type = case started {
      True -> CollisionStarted
      False -> CollisionStopped
    }
    CollisionEvent(collider_a: a, collider_b: b, event_type:, is_sensor:)
  })
}

@external(javascript, "./estoque.ffi.mjs", "drainCollisionEventsRaw")
fn do_drain_collision_events(
  world: World,
) -> List(#(Collider, Collider, Bool, Bool))
