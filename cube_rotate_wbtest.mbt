test "rotation_matrix preserves vertex at zero angles" {
  let vertex = vec3(1.0, -2.0, 3.0)
  let rotated = rotate_vertex(vertex, rotation_matrix(0.0, 0.0, 0.0))
  assert_eq(rotated[0], 1.0)
  assert_eq(rotated[1], -2.0)
  assert_eq(rotated[2], 3.0)
}

test "projected cube emits eight points" {
  let points = project_vertices(
    rotate_vertices(0.2, 0.3, 0.1),
    SCREEN_WIDTH,
    SCREEN_HEIGHT,
  )
  assert_eq(points.length(), 8)
}

test "projection applies terminal y scale" {
  let vertex = vec3(0.0, 1.0, 0.0)
  let projected = project_vertex(vertex, SCREEN_WIDTH, SCREEN_HEIGHT)
  let expected_y =
    SCREEN_HEIGHT.to_double() / 2.0 -
    (PROJECTION_SCALE / CAMERA_DISTANCE) * TERMINAL_Y_SCALE
  assert_true((projected.y - expected_y).abs() < DEPTH_EPSILON)
}

test "frame buffer starts with dotted background" {
  let buffer = FrameBuffer::new(8, 8)
  let dotted = buffer.cells.iter().filter(fn(ch) { ch == '.' }).count()
  let untouched_depths = buffer.depths.iter().filter(fn(depth) { depth == FAR_DEPTH }).count()
  assert_eq(dotted, buffer.cells.length())
  assert_eq(untouched_depths, buffer.depths.length())
}

test "z buffer prefers nearer triangle" {
  let buffer = FrameBuffer::new(8, 8)
  let far_a = { x: 1.0, y: 1.0, depth: 5.0 }
  let far_b = { x: 6.0, y: 1.0, depth: 5.0 }
  let far_c = { x: 3.0, y: 6.0, depth: 5.0 }
  let near_a = { x: 1.0, y: 1.0, depth: 2.0 }
  let near_b = { x: 6.0, y: 1.0, depth: 2.0 }
  let near_c = { x: 3.0, y: 6.0, depth: 2.0 }

  draw_triangle_z(buffer, far_a, far_b, far_c, 0.2)
  let target_x = 3
  let target_y = 3
  let index = buffer.index(target_x, target_y)
  let far_pixel = buffer.cells[index]

  draw_triangle_z(buffer, near_a, near_b, near_c, 0.9)

  assert_true(buffer.cells[index] != far_pixel)
  assert_true(buffer.depths[index] < 5.0)
}

test "render_buffer fills visible pixels" {
  let buffer = render_buffer(0.0, 0.0, 0.0, 40, 20)
  let foreground = buffer.depths.iter().filter(fn(depth) { depth < FAR_DEPTH }).count()
  assert_true(foreground > 0)
}
