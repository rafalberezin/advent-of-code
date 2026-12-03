import lib/range

pub fn descending_test() {
  assert range.descending(3, -1) == [3, 2, 1, 0, -1]
  assert range.descending(3, 3) == [3]
  assert range.descending(1, 2) == []
}
