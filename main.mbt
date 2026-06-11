fn render_once(angle_x : Double, angle_y : Double, angle_z : Double) -> Unit {
  let frame = render_frame(angle_x, angle_y, angle_z, SCREEN_WIDTH, SCREEN_HEIGHT)
  println("\u{1b}[2J\u{1b}[H\{frame}")
}

fn run_animation(frame_limit : Int?) -> Unit {
  let mut angle_x = 0.0
  let mut angle_y = 0.0
  let mut angle_z = 0.0
  let mut last_tick = @env.now()
  let mut rendered = 0
  while true {
    let now = @env.now()
    if now - last_tick < FRAME_INTERVAL_MS {
      continue
    }
    last_tick = now
    render_once(angle_x, angle_y, angle_z)
    angle_x += ANGLE_STEP_X
    angle_y += ANGLE_STEP_Y
    angle_z += ANGLE_STEP_Z
    rendered += 1
    match frame_limit {
      Some(limit) if rendered >= limit => break
      _ => ()
    }
  }
}

fn main {
  ignore(@env.args())
  run_animation(None)
}
