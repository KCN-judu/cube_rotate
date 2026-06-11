fn sub_vec(a : @la.Vector[Double], b : @la.Vector[Double]) -> @la.Vector[Double] {
  vec3(a[0] - b[0], a[1] - b[1], a[2] - b[2])
}

fn cross_vec(a : @la.Vector[Double], b : @la.Vector[Double]) -> @la.Vector[Double] {
  vec3(
    a[1] * b[2] - a[2] * b[1],
    a[2] * b[0] - a[0] * b[2],
    a[0] * b[1] - a[1] * b[0],
  )
}

fn vec_length(v : @la.Vector[Double]) -> Double {
  v.dot(v).sqrt()
}

fn normalize_vec(v : @la.Vector[Double]) -> @la.Vector[Double] {
  let length = vec_length(v)
  if length <= DEPTH_EPSILON {
    vec3(0.0, 0.0, 0.0)
  } else {
    v.right_scale(1.0 / length)
  }
}

fn min3(a : Double, b : Double, c : Double) -> Double {
  let ab = if a < b { a } else { b }
  if ab < c { ab } else { c }
}

fn max3(a : Double, b : Double, c : Double) -> Double {
  let ab = if a > b { a } else { b }
  if ab > c { ab } else { c }
}

fn rotation_x(angle : Double) -> @la.Matrix[Double] {
  let s = @math.sin(angle)
  let c = @math.cos(angle)
  @la.Matrix::from_2d_array([
    [1.0, 0.0, 0.0],
    [0.0, c, -s],
    [0.0, s, c],
  ])
}

fn rotation_y(angle : Double) -> @la.Matrix[Double] {
  let s = @math.sin(angle)
  let c = @math.cos(angle)
  @la.Matrix::from_2d_array([
    [c, 0.0, s],
    [0.0, 1.0, 0.0],
    [-s, 0.0, c],
  ])
}

fn rotation_z(angle : Double) -> @la.Matrix[Double] {
  let s = @math.sin(angle)
  let c = @math.cos(angle)
  @la.Matrix::from_2d_array([
    [c, -s, 0.0],
    [s, c, 0.0],
    [0.0, 0.0, 1.0],
  ])
}

fn rotation_matrix(
  angle_x : Double,
  angle_y : Double,
  angle_z : Double,
) -> @la.Matrix[Double] {
  rotation_z(angle_z) * rotation_y(angle_y) * rotation_x(angle_x)
}

fn rotate_vertex(
  vertex : @la.Vector[Double],
  rotation : @la.Matrix[Double],
) -> @la.Vector[Double] {
  rotation.mul_vec(vertex)
}

fn rotate_vertices(
  angle_x : Double,
  angle_y : Double,
  angle_z : Double,
) -> Array[@la.Vector[Double]] {
  let rotation = rotation_matrix(angle_x, angle_y, angle_z)
  cube_vertices().map(fn(vertex) { rotate_vertex(vertex, rotation) })
}

fn project_vertex(
  vertex : @la.Vector[Double],
  width : Int,
  height : Int,
) -> ProjectedVertex {
  let depth = vertex[2] + CAMERA_DISTANCE
  let scale = PROJECTION_SCALE / depth
  let screen_x = vertex[0] * scale + width.to_double() / 2.0
  let screen_y = (-vertex[1]) * scale * TERMINAL_Y_SCALE + height.to_double() / 2.0
  { x: screen_x, y: screen_y, depth }
}

fn project_vertices(
  vertices : Array[@la.Vector[Double]],
  width : Int,
  height : Int,
) -> Array[ProjectedVertex] {
  vertices.map(fn(vertex) { project_vertex(vertex, width, height) })
}

fn face_center(vertices : Array[@la.Vector[Double]], face : Face) -> @la.Vector[Double] {
  let sum = vertices[face.a] + vertices[face.b] + vertices[face.c] + vertices[face.d]
  sum.right_scale(0.25)
}

fn face_normal(vertices : Array[@la.Vector[Double]], face : Face) -> @la.Vector[Double] {
  let ab = sub_vec(vertices[face.b], vertices[face.a])
  let ac = sub_vec(vertices[face.c], vertices[face.a])
  normalize_vec(cross_vec(ab, ac))
}

fn camera_position() -> @la.Vector[Double] {
  vec3(0.0, 0.0, -CAMERA_DISTANCE)
}

fn light_direction() -> @la.Vector[Double] {
  normalize_vec(vec3(0.6, 0.7, -1.0))
}

fn face_is_visible(vertices : Array[@la.Vector[Double]], face : Face) -> Bool {
  let normal = face_normal(vertices, face)
  let to_camera = sub_vec(camera_position(), face_center(vertices, face))
  normal.dot(to_camera) > 0.0
}

fn face_intensity(vertices : Array[@la.Vector[Double]], face : Face) -> Double {
  let lit = face_normal(vertices, face).dot(light_direction())
  if lit < 0.0 { 0.0 } else { lit }
}
