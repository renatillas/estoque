//// Estoque - Gleam wrapper for Rapier3D physics engine.
////
//// Estoque provides a typed interface to Rapier.js for 3D physics simulation.
//// It follows the same patterns as savoiardi (Three.js wrapper) with opaque
//// types and direct FFI bindings.
////
//// ## Initialization
////
//// Rapier requires async WASM initialization before use:
////
//// ```gleam
//// import estoque
//// import gleam/javascript/promise
////
//// pub fn main() {
////   use _ <- promise.await(estoque.init())
////   // Now you can use physics
////   let world = estoque.create_world(0.0, -9.81, 0.0)
////   // ...
//// }
//// ```
////
//// ## Basic Usage
////
//// ```gleam
//// // Create a physics world with gravity
//// let world = estoque.create_world(0.0, -9.81, 0.0)
////
//// // Create a dynamic rigid body
//// let body_desc = estoque.rigid_body_desc_dynamic()
////   |> estoque.set_body_desc_translation(0.0, 10.0, 0.0)
//// let body_handle = estoque.create_rigid_body(world, body_desc)
////
//// // Add a box collider to the body
//// let collider_desc = estoque.collider_desc_cuboid(0.5, 0.5, 0.5)
//// let _collider = estoque.create_collider(world, collider_desc, body_handle)
////
//// // Step the simulation
//// estoque.step(world, 1.0 /. 60.0)
////
//// // Read the body's new position
//// case estoque.get_rigid_body(world, body_handle) {
////   Some(body) -> {
////     let #(x, y, z) = estoque.get_translation(body)
////     // Use the position...
////   }
////   None -> Nil
//// }
//// ```

// IMPORTS ---------------------------------------------------------------------

import gleam/javascript/promise.{type Promise}

// CORE TYPES ------------------------------------------------------------------

/// The physics world containing all bodies, colliders, and simulation state.
pub type World

/// A rigid body in the physics simulation.
pub type RigidBody

/// A collider (collision shape) attached to a rigid body.
pub type Collider

/// Handle to reference a rigid body in the world.
pub type RigidBodyHandle

/// Handle to reference a collider in the world.
pub type ColliderHandle

/// Descriptor for creating a rigid body.
pub type RigidBodyDesc

/// Descriptor for creating a collider.
pub type ColliderDesc

// QUERY TYPES -----------------------------------------------------------------

/// A ray for raycasting queries.
pub type Ray

/// Result of a raycast hit.
pub type RaycastHit

/// A collision event between two colliders.
pub type CollisionEvent

// RIGID BODY TYPES ------------------------------------------------------------

/// The type of a rigid body.
pub type RigidBodyType {
  /// Affected by forces, gravity, and collisions.
  Dynamic
  /// Immovable, not affected by forces (walls, floors).
  Fixed
  /// Moved by user code, affects dynamic bodies. Position-based.
  KinematicPositionBased
  /// Moved by user code, affects dynamic bodies. Velocity-based.
  KinematicVelocityBased
}

// INITIALIZATION --------------------------------------------------------------

/// Initialize the Rapier WASM module.
///
/// This must be called and awaited before using any other estoque functions.
/// It only needs to be called once per application.
///
/// ## Example
///
/// ```gleam
/// use result <- promise.await(estoque.init())
/// case result {
///   Ok(_) -> // Physics ready
///   Error(msg) -> // Initialization failed
/// }
/// ```
///
@external(javascript, "./estoque.ffi.mjs", "init")
pub fn init() -> Promise(Result(Nil, String))

// WORLD -----------------------------------------------------------------------

/// Create a new physics world with the given gravity.
///
/// ## Parameters
///
/// - `gravity_x`, `gravity_y`, `gravity_z`: Gravity vector components.
///   Typical Earth gravity is (0.0, -9.81, 0.0).
///
@external(javascript, "./estoque.ffi.mjs", "createWorld")
pub fn create_world(
  gravity_x: Float,
  gravity_y: Float,
  gravity_z: Float,
) -> World

/// Step the physics simulation forward.
///
/// Call this once per frame.
///
/// ## Parameters
///
/// - `world`: The physics world to step
///
@external(javascript, "./estoque.ffi.mjs", "stepWorld")
pub fn step(world: World) -> Nil

/// Set the gravity vector for the world.
///
@external(javascript, "./estoque.ffi.mjs", "setGravity")
pub fn set_gravity(world: World, x: Float, y: Float, z: Float) -> Nil

/// Get the current gravity vector.
///
@external(javascript, "./estoque.ffi.mjs", "getGravity")
pub fn get_gravity(world: World) -> #(Float, Float, Float)

// RIGID BODY DESCRIPTORS ------------------------------------------------------

/// Create a descriptor for a dynamic rigid body.
///
/// Dynamic bodies are fully simulated - affected by gravity, forces,
/// and collisions with other bodies.
///
@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescDynamic")
pub fn rigid_body_desc_dynamic() -> RigidBodyDesc

/// Create a descriptor for a fixed (static) rigid body.
///
/// Fixed bodies don't move and aren't affected by forces.
/// Use for walls, floors, and other static geometry.
///
@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescFixed")
pub fn rigid_body_desc_fixed() -> RigidBodyDesc

/// Create a descriptor for a kinematic position-based rigid body.
///
/// Kinematic bodies are moved by user code and affect dynamic bodies
/// during collisions, but aren't affected by forces themselves.
/// Position-based means you set the target position directly.
///
@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicPositionBased")
pub fn rigid_body_desc_kinematic_position() -> RigidBodyDesc

/// Create a descriptor for a kinematic velocity-based rigid body.
///
/// Like position-based kinematic, but you control it via velocity.
///
@external(javascript, "./estoque.ffi.mjs", "rigidBodyDescKinematicVelocityBased")
pub fn rigid_body_desc_kinematic_velocity() -> RigidBodyDesc

/// Set the initial translation (position) on a rigid body descriptor.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescTranslation")
pub fn set_body_desc_translation(
  desc: RigidBodyDesc,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyDesc

/// Set the initial rotation (as quaternion) on a rigid body descriptor.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescRotation")
pub fn set_body_desc_rotation(
  desc: RigidBodyDesc,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> RigidBodyDesc

/// Set the linear velocity on a rigid body descriptor.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinvel")
pub fn set_body_desc_linvel(
  desc: RigidBodyDesc,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyDesc

/// Set the angular velocity on a rigid body descriptor.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngvel")
pub fn set_body_desc_angvel(
  desc: RigidBodyDesc,
  x: Float,
  y: Float,
  z: Float,
) -> RigidBodyDesc

/// Set the linear damping on a rigid body descriptor.
///
/// Damping slows down bodies over time. 0 = no damping, higher = more damping.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescLinearDamping")
pub fn set_body_desc_linear_damping(
  desc: RigidBodyDesc,
  damping: Float,
) -> RigidBodyDesc

/// Set the angular damping on a rigid body descriptor.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescAngularDamping")
pub fn set_body_desc_angular_damping(
  desc: RigidBodyDesc,
  damping: Float,
) -> RigidBodyDesc

/// Enable or disable continuous collision detection (CCD) on a descriptor.
///
/// CCD prevents fast-moving objects from tunneling through thin objects.
///
@external(javascript, "./estoque.ffi.mjs", "setRigidBodyDescCcdEnabled")
pub fn set_body_desc_ccd_enabled(
  desc: RigidBodyDesc,
  enabled: Bool,
) -> RigidBodyDesc

// RIGID BODY CREATION & ACCESS ------------------------------------------------

/// Create a rigid body in the world from a descriptor.
///
/// Returns a handle that can be used to reference the body later.
///
@external(javascript, "./estoque.ffi.mjs", "createRigidBody")
pub fn create_rigid_body(world: World, desc: RigidBodyDesc) -> RigidBodyHandle

/// Get a rigid body by its handle.
///
/// Returns None if the body has been removed.
///
@external(javascript, "./estoque.ffi.mjs", "getRigidBody")
pub fn get_rigid_body(
  world: World,
  handle: RigidBodyHandle,
) -> Result(RigidBody, Nil)

/// Remove a rigid body from the world.
///
/// This also removes all colliders attached to the body.
///
@external(javascript, "./estoque.ffi.mjs", "removeRigidBody")
pub fn remove_rigid_body(world: World, handle: RigidBodyHandle) -> Nil

// RIGID BODY PROPERTIES -------------------------------------------------------

/// Get the translation (position) of a rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "getBodyTranslation")
pub fn get_translation(body: RigidBody) -> #(Float, Float, Float)

/// Get the rotation of a rigid body as a quaternion (x, y, z, w).
///
@external(javascript, "./estoque.ffi.mjs", "getBodyRotation")
pub fn get_rotation(body: RigidBody) -> #(Float, Float, Float, Float)

/// Set the translation (position) of a rigid body.
///
/// For dynamic bodies, prefer using forces/impulses for realistic physics.
/// This is useful for kinematic bodies or teleporting.
///
@external(javascript, "./estoque.ffi.mjs", "setBodyTranslation")
pub fn set_translation(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

/// Set the rotation of a rigid body as a quaternion.
///
@external(javascript, "./estoque.ffi.mjs", "setBodyRotation")
pub fn set_rotation(
  body: RigidBody,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> Nil

/// Get the linear velocity of a rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "getBodyLinvel")
pub fn get_linear_velocity(body: RigidBody) -> #(Float, Float, Float)

/// Set the linear velocity of a rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "setBodyLinvel")
pub fn set_linear_velocity(body: RigidBody, x: Float, y: Float, z: Float) -> Nil

/// Get the angular velocity of a rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "getBodyAngvel")
pub fn get_angular_velocity(body: RigidBody) -> #(Float, Float, Float)

/// Set the angular velocity of a rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "setBodyAngvel")
pub fn set_angular_velocity(
  body: RigidBody,
  x: Float,
  y: Float,
  z: Float,
) -> Nil

/// Check if a rigid body is sleeping (not being simulated).
///
@external(javascript, "./estoque.ffi.mjs", "isBodySleeping")
pub fn is_sleeping(body: RigidBody) -> Bool

/// Wake up a sleeping rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "wakeUpBody")
pub fn wake_up(body: RigidBody) -> Nil

/// Put a rigid body to sleep.
///
@external(javascript, "./estoque.ffi.mjs", "sleepBody")
pub fn sleep(body: RigidBody) -> Nil

// FORCES & IMPULSES -----------------------------------------------------------

/// Apply a force to a rigid body at its center of mass.
///
/// Forces are accumulated and applied during the next simulation step.
/// Use for continuous forces like thrust or wind.
///
@external(javascript, "./estoque.ffi.mjs", "applyForce")
pub fn apply_force(body: RigidBody, fx: Float, fy: Float, fz: Float) -> Nil

/// Apply an impulse to a rigid body at its center of mass.
///
/// Impulses are instant velocity changes. Use for one-time effects
/// like jumps, explosions, or bullet impacts.
///
@external(javascript, "./estoque.ffi.mjs", "applyImpulse")
pub fn apply_impulse(body: RigidBody, ix: Float, iy: Float, iz: Float) -> Nil

/// Apply a torque to a rigid body.
///
/// Torque causes angular acceleration. Use for continuous rotational forces.
///
@external(javascript, "./estoque.ffi.mjs", "applyTorque")
pub fn apply_torque(body: RigidBody, tx: Float, ty: Float, tz: Float) -> Nil

/// Apply a torque impulse to a rigid body.
///
/// Causes instant angular velocity change.
///
@external(javascript, "./estoque.ffi.mjs", "applyTorqueImpulse")
pub fn apply_torque_impulse(
  body: RigidBody,
  tx: Float,
  ty: Float,
  tz: Float,
) -> Nil

/// Apply a force at a specific world-space point on the body.
///
/// This can cause both linear and angular acceleration.
///
@external(javascript, "./estoque.ffi.mjs", "applyForceAtPoint")
pub fn apply_force_at_point(
  body: RigidBody,
  fx: Float,
  fy: Float,
  fz: Float,
  px: Float,
  py: Float,
  pz: Float,
) -> Nil

/// Apply an impulse at a specific world-space point on the body.
///
@external(javascript, "./estoque.ffi.mjs", "applyImpulseAtPoint")
pub fn apply_impulse_at_point(
  body: RigidBody,
  ix: Float,
  iy: Float,
  iz: Float,
  px: Float,
  py: Float,
  pz: Float,
) -> Nil

// COLLIDER DESCRIPTORS --------------------------------------------------------

/// Create a descriptor for a ball (sphere) collider.
///
/// ## Parameters
///
/// - `radius`: The radius of the sphere
///
@external(javascript, "./estoque.ffi.mjs", "colliderDescBall")
pub fn collider_desc_ball(radius: Float) -> ColliderDesc

/// Create a descriptor for a cuboid (box) collider.
///
/// ## Parameters
///
/// - `hx`, `hy`, `hz`: Half-extents (half the width/height/depth)
///
/// For a 2x2x2 box, use half-extents of 1, 1, 1.
///
@external(javascript, "./estoque.ffi.mjs", "colliderDescCuboid")
pub fn collider_desc_cuboid(hx: Float, hy: Float, hz: Float) -> ColliderDesc

/// Create a descriptor for a capsule collider.
///
/// A capsule is a cylinder with hemispherical caps, aligned along the Y axis.
///
/// ## Parameters
///
/// - `half_height`: Half the height of the cylindrical part
/// - `radius`: The radius of the capsule
///
@external(javascript, "./estoque.ffi.mjs", "colliderDescCapsule")
pub fn collider_desc_capsule(half_height: Float, radius: Float) -> ColliderDesc

/// Create a descriptor for a cylinder collider.
///
/// ## Parameters
///
/// - `half_height`: Half the height of the cylinder
/// - `radius`: The radius of the cylinder
///
@external(javascript, "./estoque.ffi.mjs", "colliderDescCylinder")
pub fn collider_desc_cylinder(half_height: Float, radius: Float) -> ColliderDesc

/// Create a descriptor for a cone collider.
///
/// ## Parameters
///
/// - `half_height`: Half the height of the cone
/// - `radius`: The base radius of the cone
///
@external(javascript, "./estoque.ffi.mjs", "colliderDescCone")
pub fn collider_desc_cone(half_height: Float, radius: Float) -> ColliderDesc

/// Set the friction coefficient on a collider descriptor.
///
/// Friction controls how much bodies resist sliding against each other.
/// 0 = no friction (ice), 1 = high friction (rubber).
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescFriction")
pub fn set_collider_desc_friction(
  desc: ColliderDesc,
  friction: Float,
) -> ColliderDesc

/// Set the restitution (bounciness) on a collider descriptor.
///
/// 0 = no bounce (clay), 1 = perfect bounce (super ball).
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescRestitution")
pub fn set_collider_desc_restitution(
  desc: ColliderDesc,
  restitution: Float,
) -> ColliderDesc

/// Set the density on a collider descriptor.
///
/// Density affects the mass of the rigid body. Higher density = heavier.
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescDensity")
pub fn set_collider_desc_density(
  desc: ColliderDesc,
  density: Float,
) -> ColliderDesc

/// Set whether a collider is a sensor.
///
/// Sensors detect overlaps but don't cause physical collisions.
/// Use for triggers, pickups, or detection zones.
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescSensor")
pub fn set_collider_desc_sensor(
  desc: ColliderDesc,
  is_sensor: Bool,
) -> ColliderDesc

/// Set the local translation offset for a collider.
///
/// This positions the collider relative to its parent rigid body.
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescTranslation")
pub fn set_collider_desc_translation(
  desc: ColliderDesc,
  x: Float,
  y: Float,
  z: Float,
) -> ColliderDesc

/// Set the local rotation for a collider (as quaternion).
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescRotation")
pub fn set_collider_desc_rotation(
  desc: ColliderDesc,
  x: Float,
  y: Float,
  z: Float,
  w: Float,
) -> ColliderDesc

/// Encode collision group membership and filter into a single integer.
///
/// Rapier uses a 32-bit integer where the upper 16 bits are the membership
/// groups and the lower 16 bits are the filter groups. Each bit represents
/// a group (0-15).
///
/// - `membership`: Which groups this collider belongs to (bitmask, 0-65535).
/// - `filter`: Which groups this collider can collide with (bitmask, 0-65535).
///
/// ## Example
///
/// ```gleam
/// // Group A (bit 0) collides only with group B (bit 1)
/// let groups_a = estoque.collision_groups(0b0001, 0b0010)
/// // Group B (bit 1) collides only with group A (bit 0)
/// let groups_b = estoque.collision_groups(0b0010, 0b0001)
/// ```
///
@external(javascript, "./estoque.ffi.mjs", "collisionGroups")
pub fn collision_groups(membership: Int, filter: Int) -> Int

/// Set collision groups on a collider descriptor.
///
/// Use `collision_groups` to encode membership and filter bitmasks.
///
@external(javascript, "./estoque.ffi.mjs", "setColliderDescCollisionGroups")
pub fn set_collider_desc_collision_groups(
  desc: ColliderDesc,
  groups: Int,
) -> ColliderDesc

// COLLIDER CREATION -----------------------------------------------------------

/// Create a collider and attach it to a rigid body.
///
/// Returns a handle to the collider.
///
@external(javascript, "./estoque.ffi.mjs", "createCollider")
pub fn create_collider(
  world: World,
  desc: ColliderDesc,
  parent: RigidBodyHandle,
) -> ColliderHandle

/// Remove a collider from the world.
///
@external(javascript, "./estoque.ffi.mjs", "removeCollider")
pub fn remove_collider(world: World, handle: ColliderHandle) -> Nil

/// Get the rigid body handle that a collider is attached to.
///
@external(javascript, "./estoque.ffi.mjs", "getColliderParent")
pub fn get_collider_parent(
  world: World,
  handle: ColliderHandle,
) -> Result(RigidBodyHandle, Nil)

// RAYCASTING ------------------------------------------------------------------

/// Cast a ray and return the first hit.
///
/// ## Parameters
///
/// - `world`: The physics world
/// - `origin_x/y/z`: Ray origin point
/// - `dir_x/y/z`: Ray direction (will be normalized)
/// - `max_toi`: Maximum time of impact (distance along the ray)
/// - `solid`: If true, hits the inside of shapes too
///
/// Returns None if nothing was hit.
///
@external(javascript, "./estoque.ffi.mjs", "castRay")
pub fn cast_ray(
  world: World,
  origin_x: Float,
  origin_y: Float,
  origin_z: Float,
  dir_x: Float,
  dir_y: Float,
  dir_z: Float,
  max_toi: Float,
  solid: Bool,
) -> Result(RaycastHit, Nil)

/// Get the world-space hit point from a raycast result.
///
@external(javascript, "./estoque.ffi.mjs", "getRaycastHitPoint")
pub fn get_hit_point(hit: RaycastHit) -> #(Float, Float, Float)

/// Get the surface normal at the hit point.
///
@external(javascript, "./estoque.ffi.mjs", "getRaycastHitNormal")
pub fn get_hit_normal(hit: RaycastHit) -> #(Float, Float, Float)

/// Get the collider handle that was hit.
///
@external(javascript, "./estoque.ffi.mjs", "getRaycastHitCollider")
pub fn get_hit_collider(hit: RaycastHit) -> ColliderHandle

/// Get the time of impact (distance along ray) from a raycast result.
///
@external(javascript, "./estoque.ffi.mjs", "getRaycastHitToi")
pub fn get_hit_toi(hit: RaycastHit) -> Float

// COLLISION EVENTS ------------------------------------------------------------

/// Drain all collision events that occurred since the last drain.
///
/// Call this after stepping the world to process collision events.
///
@external(javascript, "./estoque.ffi.mjs", "drainCollisionEvents")
pub fn drain_collision_events(world: World) -> List(CollisionEvent)

/// Get the type of collision event: "started" or "stopped".
///
@external(javascript, "./estoque.ffi.mjs", "getCollisionEventType")
pub fn get_collision_event_type(event: CollisionEvent) -> String

/// Get the two collider handles involved in the collision.
///
@external(javascript, "./estoque.ffi.mjs", "getCollisionEventColliders")
pub fn get_collision_event_colliders(
  event: CollisionEvent,
) -> #(ColliderHandle, ColliderHandle)

/// Check if a collision event involves a sensor.
///
@external(javascript, "./estoque.ffi.mjs", "isCollisionEventSensor")
pub fn is_collision_event_sensor(event: CollisionEvent) -> Bool

// CHARACTER CONTROLLER --------------------------------------------------------

/// A kinematic character controller for player movement.
pub type CharacterController

/// Create a character controller with the given offset.
///
/// The offset is the distance from the character's shape to the environment.
///
@external(javascript, "./estoque.ffi.mjs", "createCharacterController")
pub fn create_character_controller(offset: Float) -> CharacterController

/// Compute the corrected movement for a character controller.
///
/// This performs collision detection and returns a corrected movement vector.
///
@external(javascript, "./estoque.ffi.mjs", "computeCharacterMovement")
pub fn compute_character_movement(
  controller: CharacterController,
  world: World,
  collider: ColliderHandle,
  desired_translation_x: Float,
  desired_translation_y: Float,
  desired_translation_z: Float,
) -> #(Float, Float, Float)

/// Check if the character is grounded after the last movement computation.
///
@external(javascript, "./estoque.ffi.mjs", "isCharacterGrounded")
pub fn is_character_grounded(controller: CharacterController) -> Bool

/// Set whether the character controller should automatically step up stairs.
///
@external(javascript, "./estoque.ffi.mjs", "setCharacterAutostep")
pub fn set_character_autostep(
  controller: CharacterController,
  max_height: Float,
  min_width: Float,
  include_dynamic: Bool,
) -> Nil

/// Set the maximum slope angle the character can climb (in radians).
///
@external(javascript, "./estoque.ffi.mjs", "setCharacterMaxSlopeClimbAngle")
pub fn set_character_max_slope_climb_angle(
  controller: CharacterController,
  angle: Float,
) -> Nil

// UTILITIES -------------------------------------------------------------------

/// Get the handle's raw integer value.
///
/// Useful for using handles as keys in dictionaries.
///
@external(javascript, "./estoque.ffi.mjs", "handleToInt")
pub fn handle_to_int(handle: RigidBodyHandle) -> Int

/// Get the collider handle's raw integer value.
///
@external(javascript, "./estoque.ffi.mjs", "colliderHandleToInt")
pub fn collider_handle_to_int(handle: ColliderHandle) -> Int
