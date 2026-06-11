fn blank_char() -> Char {
  ' '
}

fn shade_char(intensity : Double) -> Char {
  let clamped = if intensity < 0.0 {
    0.0
  } else if intensity > 1.0 {
    1.0
  } else {
    intensity
  }
  let last_index = SHADE_RAMP.length() - 1
  let index = (clamped * last_index.to_double()).round().to_int()
  SHADE_RAMP[index].unsafe_to_char()
}

fn background_char() -> Char {
  '.'
}

fn FrameBuffer::new(width : Int, height : Int) -> FrameBuffer {
  let buffer = {
    width,
    height,
    cells: Array::make(width * height, blank_char()),
    depths: Array::make(width * height, FAR_DEPTH),
  }
  for y in 0..<height {
    for x in 0..<width {
      let index = buffer.index(x, y)
      buffer.cells[index] = background_char()
    }
  }
  buffer
}

fn FrameBuffer::index(self : FrameBuffer, x : Int, y : Int) -> Int {
  y * self.width + x
}

fn FrameBuffer::set_pixel_if_closer(
  self : FrameBuffer,
  x : Int,
  y : Int,
  depth : Double,
  pixel : Char,
) -> Unit {
  if x < 0 || x >= self.width || y < 0 || y >= self.height {
    return
  }
  let index = self.index(x, y)
  if depth + DEPTH_EPSILON < self.depths[index] {
    self.depths[index] = depth
    self.cells[index] = pixel
  }
}

fn edge_function(
  ax : Double,
  ay : Double,
  bx : Double,
  by : Double,
  px : Double,
  py : Double,
) -> Double {
  (px - ax) * (by - ay) - (py - ay) * (bx - ax)
}

fn draw_triangle_z(
  buffer : FrameBuffer,
  p0 : ProjectedVertex,
  p1 : ProjectedVertex,
  p2 : ProjectedVertex,
  intensity : Double,
) -> Unit {
  let area = edge_function(p0.x, p0.y, p1.x, p1.y, p2.x, p2.y)
  if area.abs() <= DEPTH_EPSILON {
    return
  }
  let min_x = min3(p0.x, p1.x, p2.x).floor().to_int()
  let max_x = max3(p0.x, p1.x, p2.x).ceil().to_int()
  let min_y = min3(p0.y, p1.y, p2.y).floor().to_int()
  let max_y = max3(p0.y, p1.y, p2.y).ceil().to_int()
  let pixel = shade_char(intensity)
  let x_end = max_x + 1
  let y_end = max_y + 1

  for y in min_y..<y_end {
    for x in min_x..<x_end {
      let sample_x = x.to_double() + 0.5
      let sample_y = y.to_double() + 0.5
      let w0 = edge_function(p1.x, p1.y, p2.x, p2.y, sample_x, sample_y)
      let w1 = edge_function(p2.x, p2.y, p0.x, p0.y, sample_x, sample_y)
      let w2 = edge_function(p0.x, p0.y, p1.x, p1.y, sample_x, sample_y)
      let inside = if area > 0.0 {
        w0 >= 0.0 && w1 >= 0.0 && w2 >= 0.0
      } else {
        w0 <= 0.0 && w1 <= 0.0 && w2 <= 0.0
      }
      if inside {
        let inv_area = 1.0 / area
        let depth =
          (w0 * inv_area) * p0.depth +
          (w1 * inv_area) * p1.depth +
          (w2 * inv_area) * p2.depth
        buffer.set_pixel_if_closer(x, y, depth, pixel)
      }
    }
  }
}

fn FrameBuffer::to_string(self : FrameBuffer) -> String {
  let builder = StringBuilder::new()
  for y in 0..<self.height {
    for x in 0..<self.width {
      builder.write_char(self.cells[self.index(x, y)])
    }
    builder.write_char('\n')
  }
  builder.to_string()
}

fn render_buffer(
  angle_x : Double,
  angle_y : Double,
  angle_z : Double,
  width : Int,
  height : Int,
) -> FrameBuffer {
  let rotated = rotate_vertices(angle_x, angle_y, angle_z)
  let points = project_vertices(rotated, width, height)
  let buffer = FrameBuffer::new(width, height)
  for face in cube_faces() {
    if face_is_visible(rotated, face) {
      let intensity = face_intensity(rotated, face)
      draw_triangle_z(
        buffer,
        points[face.a],
        points[face.b],
        points[face.c],
        intensity,
      )
      draw_triangle_z(
        buffer,
        points[face.a],
        points[face.c],
        points[face.d],
        intensity,
      )
    }
  }
  buffer
}

fn render_frame(
  angle_x : Double,
  angle_y : Double,
  angle_z : Double,
  width : Int,
  height : Int,
) -> String {
  render_buffer(angle_x, angle_y, angle_z, width, height).to_string()
}
