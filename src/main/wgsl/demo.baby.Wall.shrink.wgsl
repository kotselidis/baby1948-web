// ba2eb9f8a224af37
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> light: array<f32>;
@group(0) @binding(3) var<storage, read_write> view: array<f32>;
@group(0) @binding(4) var<storage, read_write> small: array<f32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Wall_shrink(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var wide: i32;
  var high: i32;
  var y: i32;
  var x: i32;
  var y_off: i32;
  var x_off: i32;
  var sum: f32;
  var sum_1: f32;
  var sum_2: f32;
  var sum_3: f32;
  var sum_4: f32;
  var sum_5: f32;
  var sum_6: f32;
  var sum_7: f32;
  var sum_8: f32;
  var sum_9: f32;
  var sum_10: f32;
  var sum_11: f32;
  var sum_12: f32;
  var sum_13: f32;
  var sum_14: f32;
  var sum_15: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:317
  wide = tc_f2i(view[5u]) / 4i;  // Wall.java:318
  high = tc_f2i(view[6u]) / 4i;  // Wall.java:319
  if (!(id >= (wide * high))) {
    y = id / wide;  // Wall.java:321
    x = id - (y * wide);  // Wall.java:322
    y_off = y * 4i;  // Wall.java:325
    x_off = x * 4i;  // Wall.java:325
    sum = 0.0f + light[u32((((y_off * wide) * 4i) + x_off))];  // Wall.java:325
    sum_1 = sum + light[u32(((((y_off * wide) * 4i) + x_off) + 1i))];  // Wall.java:325
    sum_2 = sum_1 + light[u32(((((y_off * wide) * 4i) + x_off) + 2i))];  // Wall.java:325
    sum_3 = sum_2 + light[u32(((((y_off * wide) * 4i) + x_off) + 3i))];  // Wall.java:325
    sum_4 = sum_3 + light[u32(((((y_off + 1i) * wide) * 4i) + x_off))];  // Wall.java:325
    sum_5 = sum_4 + light[u32((((((y_off + 1i) * wide) * 4i) + x_off) + 1i))];  // Wall.java:325
    sum_6 = sum_5 + light[u32((((((y_off + 1i) * wide) * 4i) + x_off) + 2i))];  // Wall.java:325
    sum_7 = sum_6 + light[u32((((((y_off + 1i) * wide) * 4i) + x_off) + 3i))];  // Wall.java:325
    sum_8 = sum_7 + light[u32(((((y_off + 2i) * wide) * 4i) + x_off))];  // Wall.java:325
    sum_9 = sum_8 + light[u32((((((y_off + 2i) * wide) * 4i) + x_off) + 1i))];  // Wall.java:325
    sum_10 = sum_9 + light[u32((((((y_off + 2i) * wide) * 4i) + x_off) + 2i))];  // Wall.java:325
    sum_11 = sum_10 + light[u32((((((y_off + 2i) * wide) * 4i) + x_off) + 3i))];  // Wall.java:325
    sum_12 = sum_11 + light[u32(((((y_off + 3i) * wide) * 4i) + x_off))];  // Wall.java:325
    sum_13 = sum_12 + light[u32((((((y_off + 3i) * wide) * 4i) + x_off) + 1i))];  // Wall.java:325
    sum_14 = sum_13 + light[u32((((((y_off + 3i) * wide) * 4i) + x_off) + 2i))];  // Wall.java:325
    sum_15 = sum_14 + light[u32((((((y_off + 3i) * wide) * 4i) + x_off) + 3i))];  // Wall.java:325
    small[u32(id)] = (sum_15 * 0.0625f);  // Wall.java:327
  }
}
