const SCREEN_WIDTH : Int = 80
const SCREEN_HEIGHT : Int = 32
const CUBE_SIZE : Double = 1.0
const CAMERA_DISTANCE : Double = 4.5
const PROJECTION_SCALE : Double = 24.0
const TERMINAL_Y_SCALE : Double = 0.5
const FRAME_INTERVAL_MS : UInt64 = 33UL
const ANGLE_STEP_X : Double = 0.05
const ANGLE_STEP_Y : Double = 0.035
const ANGLE_STEP_Z : Double = 0.02
const SHADE_RAMP : String = " .:-=+*#%@"
const FAR_DEPTH : Double = 1.0e30
const DEPTH_EPSILON : Double = 1.0e-9

struct Face {
  a : Int
  b : Int
  c : Int
  d : Int
}

struct ProjectedVertex {
  x : Double
  y : Double
  depth : Double
}

struct FrameBuffer {
  width : Int
  height : Int
  cells : Array[Char]
  depths : Array[Double]
}

fn cube_vertices() -> Array[@la.Vector[Double]] {
  let s = CUBE_SIZE
  [
    vec3(-s, -s, -s),
    vec3(s, -s, -s),
    vec3(s, s, -s),
    vec3(-s, s, -s),
    vec3(-s, -s, s),
    vec3(s, -s, s),
    vec3(s, s, s),
    vec3(-s, s, s),
  ]
}

fn cube_faces() -> Array[Face] {
  [
    { a: 0, b: 3, c: 2, d: 1 },
    { a: 4, b: 5, c: 6, d: 7 },
    { a: 0, b: 4, c: 7, d: 3 },
    { a: 1, b: 2, c: 6, d: 5 },
    { a: 0, b: 1, c: 5, d: 4 },
    { a: 3, b: 7, c: 6, d: 2 },
  ]
}

fn vec3(x : Double, y : Double, z : Double) -> @la.Vector[Double] {
  @la.Vector::from_array([x, y, z])
}
