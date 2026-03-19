//// Gleam wrapper for Rapier3D on the JavaScript target.
////
//// The public API is shaped around typed definitions rather than exposing
//// Rapier descriptor builders directly.
////
//// Typical usage:
//// - call `init`
//// - create a `World` with the returned `Physics` capability
//// - build `BodyDefinition` and `ColliderDefinition` values
//// - spawn bodies and attach colliders
//// - step the world and inspect state
////
import gleam/int
import gleam/javascript/promise
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import quaternion
import vec/vec3
import vec/vec3f

type RawVector3 =
  #(Float, Float, Float)

type RawQuaternion =
  #(Float, Float, Float, Float)

type RigidBodyBuilder

type ColliderBuilder

/// Physics runtime capability returned by [`init`].
///
/// A `Physics` value proves that Rapier has been initialised successfully.
/// It is required to create a [`World`].
///
pub type Physics

/// Physics world handle.
///
/// Worlds own rigid bodies, colliders, and the collision event queue.
///
pub type World

/// Rigid body handle stored inside a [`World`].
///
pub type RigidBody

/// Collider handle stored inside a [`World`].
///
pub type Collider

/// Broad class of rigid body simulated by Rapier.
///
pub type BodyType {
  Dynamic
  Fixed
  KinematicPosition
  KinematicVelocity
}

/// Shape used to build a collider definition.
///
pub type ColliderShape {
  Cuboid(half_extents: vec3.Vec3(Float))
  Ball(radius: Float)
  Capsule(half_height: Float, radius: Float)
  Cylinder(half_height: Float, radius: Float)
  Cone(half_height: Float, radius: Float)
}

/// Collision detection mode used by a rigid body.
///
pub type CollisionDetection {
  Discrete
  Continuous
}

/// Whether a body may rotate around a given axis.
///
pub type AxisLock {
  Locked
  Unlocked
}

/// Event subscription for colliders.
///
pub type ActiveEvents {
  NoActiveEvents
  CollisionEvents
}

/// Whether a collider behaves as a solid object or a sensor.
///
pub type SensorState {
  Solid
  Sensor
}

/// Kind of collision event emitted by Rapier.
///
pub type CollisionEventType {
  CollisionStarted
  CollisionStopped
}

/// Failure returned when Rapier could not be initialised.
///
pub type InitError {
  InitializationFailed(reason: String)
}

/// Error returned when a raycast does not hit any collider.
///
pub type RaycastMiss {
  RaycastMiss
}

/// Collision event drained from a world's event queue.
///
pub type CollisionEvent {
  CollisionEvent(
    collider_a: Collider,
    collider_b: Collider,
    event_type: CollisionEventType,
    is_sensor: Bool,
  )
}

/// Successful raycast result.
///
pub type RaycastHit {
  RaycastHit(point: vec3.Vec3(Float), collider: Collider, time_of_impact: Float)
}

/// Pair of linear and angular damping values.
///
pub opaque type Damping {
  Damping(linear: Float, angular: Float)
}

/// Rotation policy for the three body axes.
///
pub opaque type RotationConstraints {
  RotationConstraints(x: AxisLock, y: AxisLock, z: AxisLock)
}

/// Collision layer membership and filter configuration.
///
/// Layers are represented as integers and packed internally into Rapier's
/// group bitset format.
///
pub opaque type CollisionGroup {
  CollisionGroup(memberships: List(Int), filters: List(Int))
}

/// Definition used to spawn a rigid body.
///
pub opaque type BodyDefinition {
  BodyDefinition(
    body_type: BodyType,
    translation: vec3.Vec3(Float),
    rotation: quaternion.Quaternion,
    linear_velocity: vec3.Vec3(Float),
    angular_velocity: vec3.Vec3(Float),
    damping: Damping,
    collision_detection: CollisionDetection,
    rotation_constraints: RotationConstraints,
  )
}

/// Definition used to attach a collider to a rigid body.
///
pub opaque type ColliderDefinition {
  ColliderDefinition(
    shape: ColliderShape,
    translation: vec3.Vec3(Float),
    rotation: quaternion.Quaternion,
    friction: Float,
    restitution: Float,
    density: Float,
    sensor_state: SensorState,
    collision_group: Option(CollisionGroup),
    active_events: ActiveEvents,
  )
}

/// Create a damping value from linear and angular components.
///
pub fn damping(linear linear: Float, angular angular: Float) -> Damping {
  Damping(linear:, angular:)
}

/// Damping value with both components set to zero.
///
pub fn no_damping() -> Damping {
  Damping(linear: 0.0, angular: 0.0)
}

/// Create explicit rotation constraints for the three axes.
///
pub fn rotation_constraints(
  x x: AxisLock,
  y y: AxisLock,
  z z: AxisLock,
) -> RotationConstraints {
  RotationConstraints(x:, y:, z:)
}

/// Allow rotation around all axes.
///
pub fn free_rotation() -> RotationConstraints {
  RotationConstraints(x: Unlocked, y: Unlocked, z: Unlocked)
}

/// Prevent rotation around all axes.
///
pub fn locked_rotation() -> RotationConstraints {
  RotationConstraints(x: Locked, y: Locked, z: Locked)
}

/// Create a collision group from membership and filter layers.
///
/// Membership layers describe which groups this collider belongs to.
/// Filter layers describe which groups it can interact with.
///
pub fn collision_group(
  memberships memberships: List(Int),
  filters filters: List(Int),
) -> CollisionGroup {
  CollisionGroup(memberships:, filters:)
}

/// Create a dynamic body definition at the given translation.
///
pub fn dynamic_body(at translation: vec3.Vec3(Float)) -> BodyDefinition {
  BodyDefinition(
    body_type: Dynamic,
    translation:,
    rotation: quaternion.identity,
    linear_velocity: vec3f.zero,
    angular_velocity: vec3f.zero,
    damping: no_damping(),
    collision_detection: Discrete,
    rotation_constraints: free_rotation(),
  )
}

/// Create a fixed body definition at the given translation.
///
pub fn fixed_body(at translation: vec3.Vec3(Float)) -> BodyDefinition {
  BodyDefinition(..dynamic_body(translation), body_type: Fixed)
}

/// Create a position-based kinematic body definition.
///
pub fn kinematic_position_body(
  at translation: vec3.Vec3(Float),
) -> BodyDefinition {
  BodyDefinition(..dynamic_body(translation), body_type: KinematicPosition)
}

/// Create a velocity-based kinematic body definition.
///
pub fn kinematic_velocity_body(
  at translation: vec3.Vec3(Float),
) -> BodyDefinition {
  BodyDefinition(..dynamic_body(translation), body_type: KinematicVelocity)
}

/// Set the initial rotation for a body definition.
///
pub fn with_rotation(
  definition: BodyDefinition,
  rotation rotation: quaternion.Quaternion,
) -> BodyDefinition {
  BodyDefinition(..definition, rotation:)
}

/// Set the initial linear velocity for a body definition.
///
pub fn with_linear_velocity(
  definition: BodyDefinition,
  velocity velocity: vec3.Vec3(Float),
) -> BodyDefinition {
  BodyDefinition(..definition, linear_velocity: velocity)
}

/// Set the initial angular velocity for a body definition.
///
pub fn with_angular_velocity(
  definition: BodyDefinition,
  velocity velocity: vec3.Vec3(Float),
) -> BodyDefinition {
  BodyDefinition(..definition, angular_velocity: velocity)
}

/// Set damping values for a body definition.
///
pub fn with_damping(
  definition: BodyDefinition,
  damping damping: Damping,
) -> BodyDefinition {
  BodyDefinition(..definition, damping:)
}

/// Set the collision detection mode for a body definition.
///
pub fn with_collision_detection(
  definition: BodyDefinition,
  collision_detection collision_detection: CollisionDetection,
) -> BodyDefinition {
  BodyDefinition(..definition, collision_detection:)
}

/// Set per-axis rotation constraints for a body definition.
///
pub fn with_rotation_constraints(
  definition: BodyDefinition,
  rotation_constraints rotation_constraints: RotationConstraints,
) -> BodyDefinition {
  BodyDefinition(..definition, rotation_constraints:)
}

/// Create a ball collider definition.
///
pub fn ball_collider(radius radius: Float) -> ColliderDefinition {
  ColliderDefinition(
    shape: Ball(radius),
    translation: vec3f.zero,
    rotation: quaternion.identity,
    friction: 0.5,
    restitution: 0.0,
    density: 1.0,
    sensor_state: Solid,
    collision_group: None,
    active_events: NoActiveEvents,
  )
}

/// Create a cuboid collider definition from half extents.
///
pub fn cuboid_collider(
  half_extents half_extents: vec3.Vec3(Float),
) -> ColliderDefinition {
  ColliderDefinition(..ball_collider(0.5), shape: Cuboid(half_extents))
}

/// Create a capsule collider definition.
///
pub fn capsule_collider(
  half_height half_height: Float,
  radius radius: Float,
) -> ColliderDefinition {
  ColliderDefinition(
    ..ball_collider(radius),
    shape: Capsule(half_height, radius),
  )
}

/// Create a cylinder collider definition.
///
pub fn cylinder_collider(
  half_height half_height: Float,
  radius radius: Float,
) -> ColliderDefinition {
  ColliderDefinition(
    ..ball_collider(radius),
    shape: Cylinder(half_height, radius),
  )
}

/// Create a cone collider definition.
///
pub fn cone_collider(
  half_height half_height: Float,
  radius radius: Float,
) -> ColliderDefinition {
  ColliderDefinition(..ball_collider(radius), shape: Cone(half_height, radius))
}

/// Set the local collider translation relative to its parent body.
///
pub fn with_collider_translation(
  definition: ColliderDefinition,
  translation translation: vec3.Vec3(Float),
) -> ColliderDefinition {
  ColliderDefinition(..definition, translation:)
}

/// Set the local collider rotation relative to its parent body.
///
pub fn with_collider_rotation(
  definition: ColliderDefinition,
  rotation rotation: quaternion.Quaternion,
) -> ColliderDefinition {
  ColliderDefinition(..definition, rotation:)
}

/// Set the collider friction coefficient.
///
pub fn with_friction(
  definition: ColliderDefinition,
  friction friction: Float,
) -> ColliderDefinition {
  ColliderDefinition(..definition, friction:)
}

/// Set the collider restitution coefficient.
///
pub fn with_restitution(
  definition: ColliderDefinition,
  restitution restitution: Float,
) -> ColliderDefinition {
  ColliderDefinition(..definition, restitution:)
}

/// Set the collider density.
///
pub fn with_density(
  definition: ColliderDefinition,
  density density: Float,
) -> ColliderDefinition {
  ColliderDefinition(..definition, density:)
}

/// Mark the collider as a sensor.
///
pub fn as_sensor(definition: ColliderDefinition) -> ColliderDefinition {
  ColliderDefinition(..definition, sensor_state: Sensor)
}

/// Mark the collider as a solid collider.
///
pub fn as_solid(definition: ColliderDefinition) -> ColliderDefinition {
  ColliderDefinition(..definition, sensor_state: Solid)
}

/// Attach a collision group configuration to the collider definition.
///
pub fn with_collision_group(
  definition: ColliderDefinition,
  collision_group collision_group: CollisionGroup,
) -> ColliderDefinition {
  ColliderDefinition(..definition, collision_group: Some(collision_group))
}

/// Remove any collision group configuration from the collider definition.
///
pub fn without_collision_group(
  definition: ColliderDefinition,
) -> ColliderDefinition {
  ColliderDefinition(..definition, collision_group: None)
}

/// Set which events the collider should emit.
///
pub fn with_active_events(
  definition: ColliderDefinition,
  active_events active_events: ActiveEvents,
) -> ColliderDefinition {
  ColliderDefinition(..definition, active_events:)
}

fn axis_lock_enabled(lock: AxisLock) -> Bool {
  case lock {
    Locked -> False
    Unlocked -> True
  }
}

fn layers_to_bits(layers: List(Int)) -> Int {
  list.fold(over: layers, from: 0, with: fn(bits, layer) {
    int.bitwise_or(bits, int.bitwise_shift_left(1, layer))
  })
}

fn collision_group_bits(group: CollisionGroup) -> Int {
  let CollisionGroup(memberships:, filters:) = group
  int.bitwise_or(
    int.bitwise_shift_left(layers_to_bits(memberships), 16),
    int.bitwise_and(layers_to_bits(filters), 0xFFFF),
  )
}

@external(javascript, "./estoque.ffi.mjs", "init")
fn do_init() -> promise.Promise(Result(Physics, String))

/// Initialise Rapier and return a capability required to create worlds.
///
/// This must succeed before any world can be created.
///
pub fn init() -> promise.Promise(Result(Physics, InitError)) {
  do_init()
  |> promise.map(fn(raw_result) {
    result.map_error(over: raw_result, with: InitializationFailed)
  })
}

/// Create a new physics world with the given gravity.
///
pub fn new_world(physics: Physics, gravity: vec3.Vec3(Float)) -> World {
  do_create_world(physics, gravity.x, gravity.y, gravity.z)
}

@external(javascript, "./estoque.ffi.mjs", "createWorld")
fn do_create_world(
  physics: Physics,
  gravity_x: Float,
  gravity_y: Float,
  gravity_z: Float,
) -> World

/// Advance the world simulation by one step.
///
@external(javascript, "./estoque.ffi.mjs", "stepWorld")
pub fn step(world: World) -> Nil

/// Update the gravity vector for a world.
///
pub fn set_gravity(world: World, gravity: vec3.Vec3(Float)) -> Nil {
  do_set_gravity(world, gravity.x, gravity.y, gravity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setGravity")
fn do_set_gravity(world: World, x: Float, y: Float, z: Float) -> Nil

/// Read the current gravity vector from a world.
///
pub fn gravity(world: World) -> vec3.Vec3(Float) {
  do_get_gravity(world)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getGravity")
fn do_get_gravity(world: World) -> RawVector3

fn empty_rigid_body_builder(body_type: BodyType) -> RigidBodyBuilder {
  case body_type {
    Dynamic -> dynamic()
    Fixed -> fixed()
    KinematicPosition -> kinematic_position()
    KinematicVelocity -> kinematic_velocity()
  }
}

fn build_rigid_body(definition: BodyDefinition) -> RigidBodyBuilder {
  let BodyDefinition(
    body_type: body_type,
    translation: translation,
    rotation: rotation,
    linear_velocity: linear_velocity,
    angular_velocity: angular_velocity,
    damping: Damping(linear: linear_damping, angular: angular_damping),
    collision_detection: collision_detection,
    rotation_constraints: RotationConstraints(x:, y:, z:),
  ) = definition

  empty_rigid_body_builder(body_type)
  |> do_translation(translation.x, translation.y, translation.z)
  |> do_rotation(rotation.x, rotation.y, rotation.z, rotation.w)
  |> do_linear_velocity(linear_velocity.x, linear_velocity.y, linear_velocity.z)
  |> do_angular_velocity(
    angular_velocity.x,
    angular_velocity.y,
    angular_velocity.z,
  )
  |> set_linear_damping(linear_damping)
  |> set_angular_damping(angular_damping)
  |> set_continuous_collision_detection(collision_detection)
  |> set_enabled_rotations(
    axis_lock_enabled(x),
    axis_lock_enabled(y),
    axis_lock_enabled(z),
  )
}

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescDynamic")
fn dynamic() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescFixed")
fn fixed() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicPositionBased")
fn kinematic_position() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicVelocityBased")
fn kinematic_velocity() -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescTranslation")
fn do_translation(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescRotation")
fn do_rotation(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinvel")
fn do_linear_velocity(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngvel")
fn do_angular_velocity(
  builder: RigidBodyBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinearDamping")
fn set_linear_damping(
  builder: RigidBodyBuilder,
  damping: Float,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngularDamping")
fn set_angular_damping(
  builder: RigidBodyBuilder,
  damping: Float,
) -> RigidBodyBuilder

fn set_continuous_collision_detection(
  builder: RigidBodyBuilder,
  collision_detection: CollisionDetection,
) -> RigidBodyBuilder {
  let enabled = case collision_detection {
    Discrete -> False
    Continuous -> True
  }
  do_set_continuous_collision_detection(builder, enabled)
}

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescCcdEnabled")
fn do_set_continuous_collision_detection(
  builder: RigidBodyBuilder,
  enabled: Bool,
) -> RigidBodyBuilder

@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescEnabledRotations")
fn set_enabled_rotations(
  builder: RigidBodyBuilder,
  rx: Bool,
  ry: Bool,
  rz: Bool,
) -> RigidBodyBuilder

/// Spawn a rigid body in the given world from a body definition.
///
pub fn spawn_body(world: World, definition: BodyDefinition) -> RigidBody {
  create_rigid_body(build_rigid_body(definition), world)
}

@external(javascript, "./estoque.ffi.mjs", "createRigidBody")
fn create_rigid_body(builder: RigidBodyBuilder, world: World) -> RigidBody

/// Remove a rigid body from a world.
///
@external(javascript, "./estoque.ffi.mjs", "removeBody")
pub fn remove_rigid_body(world: World, body: RigidBody) -> Nil

/// Read a rigid body's world translation.
///
pub fn body_translation(body: RigidBody) -> vec3.Vec3(Float) {
  do_get_translation(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyTranslation")
fn do_get_translation(body: RigidBody) -> RawVector3

/// Read a rigid body's world rotation.
///
pub fn body_rotation(body: RigidBody) -> quaternion.Quaternion {
  do_get_rotation(body)
  |> quaternion.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyRotation")
fn do_get_rotation(body: RigidBody) -> RawQuaternion

/// Set a rigid body's world translation.
///
pub fn set_body_translation(body: RigidBody, position: vec3.Vec3(Float)) -> Nil {
  do_set_translation(body, position.x, position.y, position.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyTranslation")
fn do_set_translation(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

/// Set a rigid body's world rotation.
///
pub fn set_body_rotation(
  body: RigidBody,
  rotation: quaternion.Quaternion,
) -> Nil {
  do_set_body_rotation(body, rotation.x, rotation.y, rotation.z, rotation.w)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyRotation")
fn do_set_body_rotation(
  body: RigidBody,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> Nil

/// Read a rigid body's linear velocity.
///
pub fn body_linear_velocity(body: RigidBody) -> vec3.Vec3(Float) {
  do_get_linear_velocity(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyLinvel")
fn do_get_linear_velocity(body: RigidBody) -> RawVector3

/// Set a rigid body's linear velocity.
///
pub fn set_body_linear_velocity(
  body: RigidBody,
  velocity: vec3.Vec3(Float),
) -> Nil {
  do_set_linear_velocity(body, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyLinvel")
fn do_set_linear_velocity(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

/// Read a rigid body's angular velocity.
///
pub fn body_angular_velocity(body: RigidBody) -> vec3.Vec3(Float) {
  do_get_angular_velocity(body)
  |> vec3.from_tuple
}

@external(javascript, "./estoque.ffi.mjs", "getBodyAngvel")
fn do_get_angular_velocity(body: RigidBody) -> RawVector3

/// Set a rigid body's angular velocity.
///
pub fn set_body_angular_velocity(
  body: RigidBody,
  velocity: vec3.Vec3(Float),
) -> Nil {
  do_set_angular_velocity(body, velocity.x, velocity.y, velocity.z)
}

@external(javascript, "./estoque.ffi.mjs", "setBodyAngvel")
fn do_set_angular_velocity(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

/// Check whether a body is currently sleeping.
///
@external(javascript, "./estoque.ffi.mjs", "isBodySleeping")
pub fn is_sleeping(body: RigidBody) -> Bool

/// Wake a sleeping body.
///
@external(javascript, "./estoque.ffi.mjs", "wakeUpBody")
pub fn wake_up(body: RigidBody) -> Nil

/// Force a body to sleep.
///
@external(javascript, "./estoque.ffi.mjs", "sleepBody")
pub fn sleep(body: RigidBody) -> Nil

/// Apply a force to the centre of mass of a body.
///
pub fn apply_force(body: RigidBody, force: vec3.Vec3(Float)) -> Nil {
  do_apply_force(body, force.x, force.y, force.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyForce")
fn do_apply_force(body: RigidBody, fx: Float, fy: Float, fz: Float) -> Nil

/// Apply an impulse to the centre of mass of a body.
///
pub fn apply_impulse(body: RigidBody, impulse: vec3.Vec3(Float)) -> Nil {
  do_apply_impulse(body, impulse.x, impulse.y, impulse.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyImpulse")
fn do_apply_impulse(body: RigidBody, ix: Float, iy: Float, iz: Float) -> Nil

/// Apply a torque to a body.
///
pub fn apply_torque(body: RigidBody, torque: vec3.Vec3(Float)) -> Nil {
  do_apply_torque(body, torque.x, torque.y, torque.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyTorque")
fn do_apply_torque(body: RigidBody, tx: Float, ty: Float, tz: Float) -> Nil

/// Apply a torque impulse to a body.
///
pub fn apply_torque_impulse(body: RigidBody, torque: vec3.Vec3(Float)) -> Nil {
  do_apply_torque_impulse(body, torque.x, torque.y, torque.z)
}

@external(javascript, "./estoque.ffi.mjs", "applyTorqueImpulse")
fn do_apply_torque_impulse(
  body: RigidBody,
  tx: Float,
  ty: Float,
  tz: Float,
) -> Nil

/// Apply a force to a body at a world-space point.
///
pub fn apply_force_at_point(
  body: RigidBody,
  force: vec3.Vec3(Float),
  point: vec3.Vec3(Float),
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

/// Apply an impulse to a body at a world-space point.
///
pub fn apply_impulse_at_point(
  body: RigidBody,
  impulse: vec3.Vec3(Float),
  point: vec3.Vec3(Float),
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

fn empty_collider_builder(shape: ColliderShape) -> ColliderBuilder {
  case shape {
    Cuboid(half_extents) ->
      cuboid(half_extents.x, half_extents.y, half_extents.z)
    Ball(radius) -> ball(radius)
    Capsule(half_height, radius) -> capsule(half_height, radius)
    Cylinder(half_height, radius) -> cylinder(half_height, radius)
    Cone(half_height, radius) -> cone(half_height, radius)
  }
}

fn build_collider(definition: ColliderDefinition) -> ColliderBuilder {
  let ColliderDefinition(
    shape: shape,
    translation: translation,
    rotation: rotation,
    friction: friction,
    restitution: restitution,
    density: density,
    sensor_state: sensor_state,
    collision_group: collision_group,
    active_events: active_events,
  ) = definition

  let builder =
    empty_collider_builder(shape)
    |> set_collider_friction(friction)
    |> set_collider_restitution(restitution)
    |> set_collider_density(density)
    |> set_collider_sensor(sensor_state)
    |> do_collider_translation(translation.x, translation.y, translation.z)
    |> do_collider_rotation(rotation.x, rotation.y, rotation.z, rotation.w)
    |> set_collider_active_events(active_events)

  case collision_group {
    Some(group) ->
      set_collider_collision_groups(builder, collision_group_bits(group))
    None -> builder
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
fn set_collider_friction(
  builder: ColliderBuilder,
  friction: Float,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescRestitution")
fn set_collider_restitution(
  builder: ColliderBuilder,
  restitution: Float,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescDensity")
fn set_collider_density(
  builder: ColliderBuilder,
  density: Float,
) -> ColliderBuilder

fn set_collider_sensor(
  builder: ColliderBuilder,
  sensor_state: SensorState,
) -> ColliderBuilder {
  let is_sensor = case sensor_state {
    Solid -> False
    Sensor -> True
  }
  do_set_collider_sensor(builder, is_sensor)
}

@external(javascript, "./estoque.ffi.mjs", "setColliderDescSensor")
fn do_set_collider_sensor(
  builder: ColliderBuilder,
  is_sensor: Bool,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescTranslation")
fn do_collider_translation(
  builder: ColliderBuilder,
  x: Float,
  y: Float,
  z: Float,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescRotation")
fn do_collider_rotation(
  builder: ColliderBuilder,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> ColliderBuilder

@external(javascript, "./estoque.ffi.mjs", "setColliderDescCollisionGroups")
fn set_collider_collision_groups(
  builder: ColliderBuilder,
  groups: Int,
) -> ColliderBuilder

fn set_collider_active_events(
  builder: ColliderBuilder,
  active_events: ActiveEvents,
) -> ColliderBuilder {
  let listen = case active_events {
    NoActiveEvents -> False
    CollisionEvents -> True
  }
  do_set_collider_active_events(builder, listen)
}

@external(javascript, "./estoque.ffi.mjs", "setColliderDescActiveEvents")
fn do_set_collider_active_events(
  builder: ColliderBuilder,
  enabled: Bool,
) -> ColliderBuilder

/// Attach a collider to a rigid body from a collider definition.
///
pub fn attach_collider(
  world: World,
  body: RigidBody,
  definition: ColliderDefinition,
) -> Collider {
  create_collider(build_collider(definition), world, body)
}

@external(javascript, "./estoque.ffi.mjs", "createCollider")
fn create_collider(
  builder: ColliderBuilder,
  world: World,
  parent: RigidBody,
) -> Collider

/// Return Rapier's numeric handle for a collider.
///
@external(javascript, "./estoque.ffi.mjs", "colliderId")
pub fn collider_id(collider: Collider) -> Int

/// Remove a collider from a world.
///
@external(javascript, "./estoque.ffi.mjs", "removeCollider")
pub fn remove_collider(world: World, collider: Collider) -> Nil

/// Cast a ray through the world.
///
/// Returns `Ok` with the hit point, collider, and time of impact when a hit is
/// found. Returns `Error(RaycastMiss)` otherwise.
///
pub fn cast_ray(
  world: World,
  origin origin: vec3.Vec3(Float),
  direction direction: vec3.Vec3(Float),
  max_time_of_impact max_time_of_impact: Float,
  hit_inside_shapes hit_inside_shapes: Bool,
) -> Result(RaycastHit, RaycastMiss) {
  do_cast_ray(
    world,
    origin.x,
    origin.y,
    origin.z,
    direction.x,
    direction.y,
    direction.z,
    max_time_of_impact,
    hit_inside_shapes,
  )
  |> result.map(fn(hit) {
    let #(point, collider, time_of_impact) = hit
    RaycastHit(
      point: vec3.from_tuple(point),
      collider: collider,
      time_of_impact: time_of_impact,
    )
  })
  |> result.map_error(fn(_) { RaycastMiss })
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

/// Drain all collision events that occurred since the last drain.
///
/// Call this after stepping the world to process queued collision events.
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
