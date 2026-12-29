// f74fabf67fddf6d1
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> from_: array<f32>;
@group(0) @binding(3) var<storage, read_write> view: array<f32>;
@group(0) @binding(4) var<storage, read_write> to: array<f32>;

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
fn Wall_soften(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var right: i32 = bitcast<i32>(tc_args[3][0]);
  var down: i32 = bitcast<i32>(tc_args[3][1]);
  var id: i32;
  var wide: i32;
  var high: i32;
  var y: i32;
  var x: i32;
  var v13: i32;
  var v14: i32;
  var i: i32;
  var j: i32;
  var weight: f32;
  var sum: f32;
  var all: f32;
  var i_1: i32;
  var j_1: i32;
  var weight_1: f32;
  var sum_1: f32;
  var all_1: f32;
  var i_2: i32;
  var j_2: i32;
  var weight_2: f32;
  var sum_2: f32;
  var all_2: f32;
  var i_3: i32;
  var j_3: i32;
  var weight_3: f32;
  var sum_3: f32;
  var all_3: f32;
  var i_4: i32;
  var j_4: i32;
  var weight_4: f32;
  var sum_4: f32;
  var all_4: f32;
  var i_5: i32;
  var j_5: i32;
  var weight_5: f32;
  var sum_5: f32;
  var all_5: f32;
  var i_6: i32;
  var j_6: i32;
  var weight_6: f32;
  var sum_6: f32;
  var all_6: f32;
  var i_7: i32;
  var j_7: i32;
  var weight_7: f32;
  var sum_7: f32;
  var all_7: f32;
  var i_8: i32;
  var j_8: i32;
  var weight_8: f32;
  var sum_8: f32;
  var all_8: f32;
  var i_9: i32;
  var j_9: i32;
  var weight_9: f32;
  var sum_9: f32;
  var all_9: f32;
  var i_10: i32;
  var j_10: i32;
  var weight_10: f32;
  var sum_10: f32;
  var all_10: f32;
  var i_11: i32;
  var j_11: i32;
  var weight_11: f32;
  var sum_11: f32;
  var all_11: f32;
  var i_12: i32;
  var j_12: i32;
  var weight_12: f32;
  var sum_12: f32;
  var all_12: f32;
  var i_13: i32;
  var j_13: i32;
  var weight_13: f32;
  var sum_13: f32;
  var all_13: f32;
  var i_14: i32;
  var j_14: i32;
  var exp_: f32;
  var weight_14: f32;
  var sum_14: f32;
  var all_14: f32;
  var i_15: i32;
  var j_15: i32;
  var sum_15: f32;
  var all_15: f32;
  var i_16: i32;
  var j_16: i32;
  var sum_16: f32;
  var all_16: f32;
  var i_17: i32;
  var j_17: i32;
  var sum_17: f32;
  var all_17: f32;
  var i_18: i32;
  var j_18: i32;
  var sum_18: f32;
  var all_18: f32;
  var i_19: i32;
  var j_19: i32;
  var sum_19: f32;
  var all_19: f32;
  var i_20: i32;
  var j_20: i32;
  var sum_20: f32;
  var all_20: f32;
  var i_21: i32;
  var j_21: i32;
  var sum_21: f32;
  var all_21: f32;
  var i_22: i32;
  var j_22: i32;
  var sum_22: f32;
  var all_22: f32;
  var i_23: i32;
  var j_23: i32;
  var sum_23: f32;
  var all_23: f32;
  var i_24: i32;
  var j_24: i32;
  var sum_24: f32;
  var all_24: f32;
  var i_25: i32;
  var j_25: i32;
  var sum_25: f32;
  var all_25: f32;
  var i_26: i32;
  var j_26: i32;
  var sum_26: f32;
  var all_26: f32;
  var i_27: i32;
  var j_27: i32;
  var sum_27: f32;
  var all_27: f32;
  var i_28: i32;
  var j_28: i32;
  var sum_28: f32;
  var all_28: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:333
  wide = tc_f2i(view[5u]) / 4i;  // Wall.java:334
  high = tc_f2i(view[6u]) / 4i;  // Wall.java:335
  if (!(id >= (wide * high))) {
    y = id / wide;  // Wall.java:337
    x = id - (y * wide);  // Wall.java:338
    v13 = wide - 1i;  // Wall.java:342
    v14 = high - 1i;  // Wall.java:343
    i = max(0i, min(v13, x + ((-14i) * right)));  // Wall.java:342
    j = max(0i, min(v14, y + ((-14i) * down)));  // Wall.java:343
    weight = exp(-19.6f) + (0.12f * exp(-2.7440002f));  // Wall.java:344
    sum = 0.0f + (weight * from_[u32(((j * wide) + i))]);  // Wall.java:345
    all = 0.0f + weight;  // Wall.java:346
    i_1 = max(0i, min(v13, x + ((-13i) * right)));  // Wall.java:342
    j_1 = max(0i, min(v14, y + ((-13i) * down)));  // Wall.java:343
    weight_1 = exp(-16.9f) + (0.12f * exp(-2.3660002f));  // Wall.java:344
    sum_1 = sum + (weight_1 * from_[u32(((j_1 * wide) + i_1))]);  // Wall.java:345
    all_1 = all + weight_1;  // Wall.java:346
    i_2 = max(0i, min(v13, x + ((-12i) * right)));  // Wall.java:342
    j_2 = max(0i, min(v14, y + ((-12i) * down)));  // Wall.java:343
    weight_2 = exp(-14.400001f) + (0.12f * exp(-2.016f));  // Wall.java:344
    sum_2 = sum_1 + (weight_2 * from_[u32(((j_2 * wide) + i_2))]);  // Wall.java:345
    all_2 = all_1 + weight_2;  // Wall.java:346
    i_3 = max(0i, min(v13, x + ((-11i) * right)));  // Wall.java:342
    j_3 = max(0i, min(v14, y + ((-11i) * down)));  // Wall.java:343
    weight_3 = exp(-12.1f) + (0.12f * exp(-1.694f));  // Wall.java:344
    sum_3 = sum_2 + (weight_3 * from_[u32(((j_3 * wide) + i_3))]);  // Wall.java:345
    all_3 = all_2 + weight_3;  // Wall.java:346
    i_4 = max(0i, min(v13, x + ((-10i) * right)));  // Wall.java:342
    j_4 = max(0i, min(v14, y + ((-10i) * down)));  // Wall.java:343
    weight_4 = exp(-10.0f) + (0.12f * exp(-1.4000001f));  // Wall.java:344
    sum_4 = sum_3 + (weight_4 * from_[u32(((j_4 * wide) + i_4))]);  // Wall.java:345
    all_4 = all_3 + weight_4;  // Wall.java:346
    i_5 = max(0i, min(v13, x + ((-9i) * right)));  // Wall.java:342
    j_5 = max(0i, min(v14, y + ((-9i) * down)));  // Wall.java:343
    weight_5 = exp(-8.1f) + (0.12f * exp(-1.1340001f));  // Wall.java:344
    sum_5 = sum_4 + (weight_5 * from_[u32(((j_5 * wide) + i_5))]);  // Wall.java:345
    all_5 = all_4 + weight_5;  // Wall.java:346
    i_6 = max(0i, min(v13, x + ((-8i) * right)));  // Wall.java:342
    j_6 = max(0i, min(v14, y + ((-8i) * down)));  // Wall.java:343
    weight_6 = exp(-6.4f) + (0.12f * exp(-0.896f));  // Wall.java:344
    sum_6 = sum_5 + (weight_6 * from_[u32(((j_6 * wide) + i_6))]);  // Wall.java:345
    all_6 = all_5 + weight_6;  // Wall.java:346
    i_7 = max(0i, min(v13, x + ((-7i) * right)));  // Wall.java:342
    j_7 = max(0i, min(v14, y + ((-7i) * down)));  // Wall.java:343
    weight_7 = exp(-4.9f) + (0.12f * exp(-0.68600005f));  // Wall.java:344
    sum_7 = sum_6 + (weight_7 * from_[u32(((j_7 * wide) + i_7))]);  // Wall.java:345
    all_7 = all_6 + weight_7;  // Wall.java:346
    i_8 = max(0i, min(v13, x + ((-6i) * right)));  // Wall.java:342
    j_8 = max(0i, min(v14, y + ((-6i) * down)));  // Wall.java:343
    weight_8 = exp(-3.6000001f) + (0.12f * exp(-0.504f));  // Wall.java:344
    sum_8 = sum_7 + (weight_8 * from_[u32(((j_8 * wide) + i_8))]);  // Wall.java:345
    all_8 = all_7 + weight_8;  // Wall.java:346
    i_9 = max(0i, min(v13, x + ((-5i) * right)));  // Wall.java:342
    j_9 = max(0i, min(v14, y + ((-5i) * down)));  // Wall.java:343
    weight_9 = exp(-2.5f) + (0.12f * exp(-0.35000002f));  // Wall.java:344
    sum_9 = sum_8 + (weight_9 * from_[u32(((j_9 * wide) + i_9))]);  // Wall.java:345
    all_9 = all_8 + weight_9;  // Wall.java:346
    i_10 = max(0i, min(v13, x + ((-4i) * right)));  // Wall.java:342
    j_10 = max(0i, min(v14, y + ((-4i) * down)));  // Wall.java:343
    weight_10 = exp(-1.6f) + (0.12f * exp(-0.224f));  // Wall.java:344
    sum_10 = sum_9 + (weight_10 * from_[u32(((j_10 * wide) + i_10))]);  // Wall.java:345
    all_10 = all_9 + weight_10;  // Wall.java:346
    i_11 = max(0i, min(v13, x + ((-3i) * right)));  // Wall.java:342
    j_11 = max(0i, min(v14, y + ((-3i) * down)));  // Wall.java:343
    weight_11 = exp(-0.90000004f) + (0.12f * exp(-0.126f));  // Wall.java:344
    sum_11 = sum_10 + (weight_11 * from_[u32(((j_11 * wide) + i_11))]);  // Wall.java:345
    all_11 = all_10 + weight_11;  // Wall.java:346
    i_12 = max(0i, min(v13, x + ((-2i) * right)));  // Wall.java:342
    j_12 = max(0i, min(v14, y + ((-2i) * down)));  // Wall.java:343
    weight_12 = exp(-0.4f) + (0.12f * exp(-0.056f));  // Wall.java:344
    sum_12 = sum_11 + (weight_12 * from_[u32(((j_12 * wide) + i_12))]);  // Wall.java:345
    all_12 = all_11 + weight_12;  // Wall.java:346
    i_13 = max(0i, min(v13, x + ((-1i) * right)));  // Wall.java:342
    j_13 = max(0i, min(v14, y + ((-1i) * down)));  // Wall.java:343
    weight_13 = exp(-0.1f) + (0.12f * exp(-0.014f));  // Wall.java:344
    sum_13 = sum_12 + (weight_13 * from_[u32(((j_13 * wide) + i_13))]);  // Wall.java:345
    all_13 = all_12 + weight_13;  // Wall.java:346
    i_14 = max(0i, min(v13, x + (0i * right)));  // Wall.java:342
    j_14 = max(0i, min(v14, y + (0i * down)));  // Wall.java:343
    exp_ = exp(0.0f);  // Wall.java:344
    weight_14 = exp_ + (0.12f * exp_);  // Wall.java:344
    sum_14 = sum_13 + (weight_14 * from_[u32(((j_14 * wide) + i_14))]);  // Wall.java:345
    all_14 = all_13 + weight_14;  // Wall.java:346
    i_15 = max(0i, min(v13, x + right));  // Wall.java:342
    j_15 = max(0i, min(v14, y + down));  // Wall.java:343
    sum_15 = sum_14 + (weight_13 * from_[u32(((j_15 * wide) + i_15))]);  // Wall.java:345
    all_15 = all_14 + weight_13;  // Wall.java:346
    i_16 = max(0i, min(v13, x + (2i * right)));  // Wall.java:342
    j_16 = max(0i, min(v14, y + (2i * down)));  // Wall.java:343
    sum_16 = sum_15 + (weight_12 * from_[u32(((j_16 * wide) + i_16))]);  // Wall.java:345
    all_16 = all_15 + weight_12;  // Wall.java:346
    i_17 = max(0i, min(v13, x + (3i * right)));  // Wall.java:342
    j_17 = max(0i, min(v14, y + (3i * down)));  // Wall.java:343
    sum_17 = sum_16 + (weight_11 * from_[u32(((j_17 * wide) + i_17))]);  // Wall.java:345
    all_17 = all_16 + weight_11;  // Wall.java:346
    i_18 = max(0i, min(v13, x + (4i * right)));  // Wall.java:342
    j_18 = max(0i, min(v14, y + (4i * down)));  // Wall.java:343
    sum_18 = sum_17 + (weight_10 * from_[u32(((j_18 * wide) + i_18))]);  // Wall.java:345
    all_18 = all_17 + weight_10;  // Wall.java:346
    i_19 = max(0i, min(v13, x + (5i * right)));  // Wall.java:342
    j_19 = max(0i, min(v14, y + (5i * down)));  // Wall.java:343
    sum_19 = sum_18 + (weight_9 * from_[u32(((j_19 * wide) + i_19))]);  // Wall.java:345
    all_19 = all_18 + weight_9;  // Wall.java:346
    i_20 = max(0i, min(v13, x + (6i * right)));  // Wall.java:342
    j_20 = max(0i, min(v14, y + (6i * down)));  // Wall.java:343
    sum_20 = sum_19 + (weight_8 * from_[u32(((j_20 * wide) + i_20))]);  // Wall.java:345
    all_20 = all_19 + weight_8;  // Wall.java:346
    i_21 = max(0i, min(v13, x + (7i * right)));  // Wall.java:342
    j_21 = max(0i, min(v14, y + (7i * down)));  // Wall.java:343
    sum_21 = sum_20 + (weight_7 * from_[u32(((j_21 * wide) + i_21))]);  // Wall.java:345
    all_21 = all_20 + weight_7;  // Wall.java:346
    i_22 = max(0i, min(v13, x + (8i * right)));  // Wall.java:342
    j_22 = max(0i, min(v14, y + (8i * down)));  // Wall.java:343
    sum_22 = sum_21 + (weight_6 * from_[u32(((j_22 * wide) + i_22))]);  // Wall.java:345
    all_22 = all_21 + weight_6;  // Wall.java:346
    i_23 = max(0i, min(v13, x + (9i * right)));  // Wall.java:342
    j_23 = max(0i, min(v14, y + (9i * down)));  // Wall.java:343
    sum_23 = sum_22 + (weight_5 * from_[u32(((j_23 * wide) + i_23))]);  // Wall.java:345
    all_23 = all_22 + weight_5;  // Wall.java:346
    i_24 = max(0i, min(v13, x + (10i * right)));  // Wall.java:342
    j_24 = max(0i, min(v14, y + (10i * down)));  // Wall.java:343
    sum_24 = sum_23 + (weight_4 * from_[u32(((j_24 * wide) + i_24))]);  // Wall.java:345
    all_24 = all_23 + weight_4;  // Wall.java:346
    i_25 = max(0i, min(v13, x + (11i * right)));  // Wall.java:342
    j_25 = max(0i, min(v14, y + (11i * down)));  // Wall.java:343
    sum_25 = sum_24 + (weight_3 * from_[u32(((j_25 * wide) + i_25))]);  // Wall.java:345
    all_25 = all_24 + weight_3;  // Wall.java:346
    i_26 = max(0i, min(v13, x + (12i * right)));  // Wall.java:342
    j_26 = max(0i, min(v14, y + (12i * down)));  // Wall.java:343
    sum_26 = sum_25 + (weight_2 * from_[u32(((j_26 * wide) + i_26))]);  // Wall.java:345
    all_26 = all_25 + weight_2;  // Wall.java:346
    i_27 = max(0i, min(v13, x + (13i * right)));  // Wall.java:342
    j_27 = max(0i, min(v14, y + (13i * down)));  // Wall.java:343
    sum_27 = sum_26 + (weight_1 * from_[u32(((j_27 * wide) + i_27))]);  // Wall.java:345
    all_27 = all_26 + weight_1;  // Wall.java:346
    i_28 = max(0i, min(v13, x + (14i * right)));  // Wall.java:342
    j_28 = max(0i, min(v14, y + (14i * down)));  // Wall.java:343
    sum_28 = sum_27 + (weight * from_[u32(((j_28 * wide) + i_28))]);  // Wall.java:345
    all_28 = all_27 + weight;  // Wall.java:346
    to[u32(id)] = (sum_28 / all_28);  // Wall.java:348
  }
}
