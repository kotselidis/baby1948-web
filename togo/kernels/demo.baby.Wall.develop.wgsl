// b462b038e32c6d48
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> light: array<f32>;
@group(0) @binding(3) var<storage, read_write> small: array<f32>;
@group(0) @binding(4) var<storage, read_write> view: array<f32>;
@group(0) @binding(5) var<storage, read_write> picture: array<i32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Wall_develop(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var wide: i32;
  var high: i32;
  var v8: i32;
  var w: i32;
  var h: i32;
  var id_off: i32;
  var py: i32;
  var px: i32;
  var v15: f32;
  var x: f32;
  var v24: f32;
  var y: f32;
  var i: i32;
  var j: i32;
  var a: f32;
  var b: f32;
  var small_val: f32;
  var v37: f32;
  var small_val_1: f32;
  var small_val_2: f32;
  var small_val_3: f32;
  var glow: f32;
  var light_val: f32;
  var view_val: f32;
  var value: f32;
  var value_1: f32;
  var pixel: i32;
  var py_1: i32;
  var px_1: i32;
  var x_1: f32;
  var y_1: f32;
  var i_1: i32;
  var j_1: i32;
  var a_1: f32;
  var b_1: f32;
  var small_val_4: f32;
  var v91: f32;
  var small_val_5: f32;
  var small_val_6: f32;
  var small_val_7: f32;
  var glow_1: f32;
  var light_val_1: f32;
  var view_val_1: f32;
  var value_2: f32;
  var value_3: f32;
  var four: i32;
  var pixel_1: i32;
  var py_2: i32;
  var px_2: i32;
  var x_2: f32;
  var y_2: f32;
  var i_2: i32;
  var j_2: i32;
  var a_2: f32;
  var b_2: f32;
  var small_val_8: f32;
  var v140: f32;
  var small_val_9: f32;
  var small_val_10: f32;
  var small_val_11: f32;
  var glow_2: f32;
  var light_val_2: f32;
  var view_val_2: f32;
  var value_4: f32;
  var value_5: f32;
  var four_1: i32;
  var pixel_2: i32;
  var py_3: i32;
  var px_3: i32;
  var x_3: f32;
  var y_3: f32;
  var i_3: i32;
  var j_3: i32;
  var a_3: f32;
  var b_3: f32;
  var v190: f32;
  var glow_3: f32;
  var value_6: f32;
  var value_7: f32;
  var four_2: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:354
  wide = tc_f2i(view[5u]);  // Wall.java:355
  high = tc_f2i(view[6u]);  // Wall.java:356
  v8 = (wide * high) / 4i;  // Wall.java:357
  if (!(id >= v8)) {
    w = wide / 4i;  // Wall.java:358
    h = high / 4i;  // Wall.java:359
    id_off = id * 4i;  // Wall.java:362
    py = id_off / wide;  // Wall.java:363
    px = id_off - (py * wide);  // Wall.java:364
    v15 = f32(w) - 1.01f;  // Wall.java:365
    x = tc_fmax(0.0f, tc_fmin(v15, ((f32(px) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:365
    v24 = f32(h) - 1.01f;  // Wall.java:366
    y = tc_fmax(0.0f, tc_fmin(v24, ((f32(py) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:366
    i = tc_f2i(x);  // Wall.java:367
    j = tc_f2i(y);  // Wall.java:368
    a = x - f32(i);  // Wall.java:369
    b = y - f32(j);  // Wall.java:370
    small_val = small[u32(((j * w) + i))];  // Wall.java:371
    v37 = 1.0f - a;  // Wall.java:371
    small_val_1 = small[u32((((j * w) + i) + 1i))];  // Wall.java:371
    small_val_2 = small[u32((((j + 1i) * w) + i))];  // Wall.java:371
    small_val_3 = small[u32(((((j + 1i) * w) + i) + 1i))];  // Wall.java:371
    glow = (((small_val * v37) + (small_val_1 * a)) * (1.0f - b)) + (((small_val_2 * v37) + (small_val_3 * a)) * b);  // Wall.java:371
    light_val = light[u32(id_off)];  // Wall.java:372
    view_val = view[9u];  // Wall.java:372
    value = light_val + (glow * view_val);  // Wall.java:372
    value_1 = 1.0f - exp((-value) * 1.5f);  // Wall.java:373
    pixel = id_off + 1i;  // Wall.java:362
    py_1 = pixel / wide;  // Wall.java:363
    px_1 = pixel - (py_1 * wide);  // Wall.java:364
    x_1 = tc_fmax(0.0f, tc_fmin(v15, ((f32(px_1) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:365
    y_1 = tc_fmax(0.0f, tc_fmin(v24, ((f32(py_1) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:366
    i_1 = tc_f2i(x_1);  // Wall.java:367
    j_1 = tc_f2i(y_1);  // Wall.java:368
    a_1 = x_1 - f32(i_1);  // Wall.java:369
    b_1 = y_1 - f32(j_1);  // Wall.java:370
    small_val_4 = small[u32(((j_1 * w) + i_1))];  // Wall.java:371
    v91 = 1.0f - a_1;  // Wall.java:371
    small_val_5 = small[u32((((j_1 * w) + i_1) + 1i))];  // Wall.java:371
    small_val_6 = small[u32((((j_1 + 1i) * w) + i_1))];  // Wall.java:371
    small_val_7 = small[u32(((((j_1 + 1i) * w) + i_1) + 1i))];  // Wall.java:371
    glow_1 = (((small_val_4 * v91) + (small_val_5 * a_1)) * (1.0f - b_1)) + (((small_val_6 * v91) + (small_val_7 * a_1)) * b_1);  // Wall.java:371
    light_val_1 = light[u32(pixel)];  // Wall.java:372
    view_val_1 = view[9u];  // Wall.java:372
    value_2 = light_val_1 + (glow_1 * view_val_1);  // Wall.java:372
    value_3 = 1.0f - exp((-value_2) * 1.5f);  // Wall.java:373
    four = tc_f2i(tc_fmin(1.0f, value_1) * 255.0f) | (tc_f2i(tc_fmin(1.0f, value_3) * 255.0f) << 8u);  // Wall.java:374
    pixel_1 = id_off + 2i;  // Wall.java:362
    py_2 = pixel_1 / wide;  // Wall.java:363
    px_2 = pixel_1 - (py_2 * wide);  // Wall.java:364
    x_2 = tc_fmax(0.0f, tc_fmin(v15, ((f32(px_2) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:365
    y_2 = tc_fmax(0.0f, tc_fmin(v24, ((f32(py_2) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:366
    i_2 = tc_f2i(x_2);  // Wall.java:367
    j_2 = tc_f2i(y_2);  // Wall.java:368
    a_2 = x_2 - f32(i_2);  // Wall.java:369
    b_2 = y_2 - f32(j_2);  // Wall.java:370
    small_val_8 = small[u32(((j_2 * w) + i_2))];  // Wall.java:371
    v140 = 1.0f - a_2;  // Wall.java:371
    small_val_9 = small[u32((((j_2 * w) + i_2) + 1i))];  // Wall.java:371
    small_val_10 = small[u32((((j_2 + 1i) * w) + i_2))];  // Wall.java:371
    small_val_11 = small[u32(((((j_2 + 1i) * w) + i_2) + 1i))];  // Wall.java:371
    glow_2 = (((small_val_8 * v140) + (small_val_9 * a_2)) * (1.0f - b_2)) + (((small_val_10 * v140) + (small_val_11 * a_2)) * b_2);  // Wall.java:371
    light_val_2 = light[u32(pixel_1)];  // Wall.java:372
    view_val_2 = view[9u];  // Wall.java:372
    value_4 = light_val_2 + (glow_2 * view_val_2);  // Wall.java:372
    value_5 = 1.0f - exp((-value_4) * 1.5f);  // Wall.java:373
    four_1 = four | (tc_f2i(tc_fmin(1.0f, value_5) * 255.0f) << 16u);  // Wall.java:374
    pixel_2 = id_off + 3i;  // Wall.java:362
    py_3 = pixel_2 / wide;  // Wall.java:363
    px_3 = pixel_2 - (py_3 * wide);  // Wall.java:364
    x_3 = tc_fmax(0.0f, tc_fmin(v15, ((f32(px_3) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:365
    y_3 = tc_fmax(0.0f, tc_fmin(v24, ((f32(py_3) + 0.5f) * 0.25f) - 0.5f));  // Wall.java:366
    i_3 = tc_f2i(x_3);  // Wall.java:367
    j_3 = tc_f2i(y_3);  // Wall.java:368
    a_3 = x_3 - f32(i_3);  // Wall.java:369
    b_3 = y_3 - f32(j_3);  // Wall.java:370
    v190 = 1.0f - a_3;  // Wall.java:371
    glow_3 = (((small[u32(((j_3 * w) + i_3))] * v190) + (small[u32((((j_3 * w) + i_3) + 1i))] * a_3)) * (1.0f - b_3)) + (((small[u32((((j_3 + 1i) * w) + i_3))] * v190) + (small[u32(((((j_3 + 1i) * w) + i_3) + 1i))] * a_3)) * b_3);  // Wall.java:371
    value_6 = light[u32(pixel_2)] + (glow_3 * view[9u]);  // Wall.java:372
    value_7 = 1.0f - exp((-value_6) * 1.5f);  // Wall.java:373
    four_2 = four_1 | (tc_f2i(tc_fmin(1.0f, value_7) * 255.0f) << 24u);  // Wall.java:374
    picture[u32(id)] = four_2;  // Wall.java:376
  }
}
