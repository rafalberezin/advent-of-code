pub type Vec2 =
  #(Int, Int)

pub fn add(a: Vec2, b: Vec2) -> Vec2 {
  #(a.0 + b.0, a.1 + b.1)
}

pub fn sub(a: Vec2, b: Vec2) -> Vec2 {
  #(a.0 - b.0, a.1 - b.1)
}

pub fn mul(a: Vec2, b: Vec2) -> Vec2 {
  #(a.0 * b.0, a.1 * b.1)
}

pub fn div(a: Vec2, b: Vec2) -> Vec2 {
  #(a.0 / b.0, a.1 / b.1)
}

pub fn det(a: Vec2, b: Vec2) -> Int {
  a.0 * b.1 - a.1 * b.0
}

pub fn add_scalar(a: Vec2, s: Int) -> Vec2 {
  #(a.0 + s, a.1 + s)
}

pub fn sub_scalar(a: Vec2, s: Int) -> Vec2 {
  #(a.0 - s, a.1 - s)
}

pub fn mul_scalar(a: Vec2, s: Int) -> Vec2 {
  #(a.0 * s, a.1 * s)
}

pub fn div_scalar(a: Vec2, s: Int) -> Vec2 {
  #(a.0 / s, a.1 / s)
}
