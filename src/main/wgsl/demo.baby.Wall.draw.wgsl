// 217106857170d562
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> stores: array<i32>;
@group(0) @binding(3) var<storage, read_write> rest: array<i32>;
@group(0) @binding(4) var<storage, read_write> view: array<f32>;
@group(0) @binding(5) var<storage, read_write> light: array<f32>;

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
fn Wall_draw(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var wide: i32;
  var high: i32;
  var py: i32;
  var px: i32;
  var scale: f32;
  var u: f32;
  var v: f32;
  var baseX: i32;
  var baseY: i32;
  var near: f32;
  var others: f32;
  var starX: i32;
  var starY: i32;
  var cx: i32;
  var cy: i32;
  var bx: i32;
  var by: i32;
  var x: f32;
  var y: f32;
  var ex: f32;
  var ey: f32;
  var edge: f32;
  var glass: f32;
  var value: f32;
  var i: i32;
  var j: i32;
  var baby: i32;
  var bit: i32;
  var max_: f32;
  var dy: f32;
  var dx: f32;
  var dx_1: f32;
  var size: f32;
  var bright: f32;
  var far: f32;
  var t: f32;
  var v234: f32;
  var bright_1: f32;
  var value_1: f32;
  var value_2: f32;
  var sum: f32;
  var v114: f32;
  var left: f32;
  var right: f32;
  var top: f32;
  var bottom: f32;
  var x1: i32;
  var x2: i32;
  var y2: i32;
  var cy_1: i32;
  var ones: f32;
  var all: f32;
  var by_1: i32;
  var v131: f32;
  var from_: f32;
  var to: f32;
  var by_off: i32;
  var last: i32;
  var j_1: i32;
  var v142: bool;
  var v143: f32;
  var cx_1: i32;
  var ones_1: f32;
  var all_1: f32;
  var bx_1: i32;
  var v148: f32;
  var a: f32;
  var b: f32;
  var baby_1: i32;
  var baby_off: i32;
  var i_1: i32;
  var v158: bool;
  var v160: i32;
  var v162: f32;
  var i_2: i32;
  var v163: bool;
  var v165: i32;
  var v167: f32;
  var j_2: i32;
  var mine: f32;
  var v169: f32;
  var part: f32;
  var line: i32;
  var c: i32;
  var c_1: i32;
  var v260: i32;
  var c_2: i32;
  var c_3: i32;
  var v243: f32;
  var c_4: i32;
  var c_5: i32;
  var v301: i32;
  var c_6: i32;
  var c_7: i32;
  var v282: f32;
  var stands: i32;
  var flash: f32;
  var seen: f32;
  var ones_2: f32;
  var all_2: f32;
  var ones_3: f32;
  var all_3: f32;
  var sum_1: f32;
  var stays: f32;
  var old: f32;
  var value_3: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:215
  wide = tc_f2i(view[5u]);  // Wall.java:216
  high = tc_f2i(view[6u]);  // Wall.java:217
  if (!(id >= (wide * high))) {
    py = id / wide;  // Wall.java:219
    px = id - (py * wide);  // Wall.java:220
    scale = view[4u];  // Wall.java:221
    u = view[2u] + (((f32(px) + 0.5f) - (f32(wide) * 0.5f)) * scale);  // Wall.java:222
    v = view[3u] + (((f32(py) + 0.5f) - (f32(high) * 0.5f)) * scale);  // Wall.java:223
    baseX = tc_f2i(view[0u]);  // Wall.java:224
    baseY = tc_f2i(view[1u]);  // Wall.java:225
    near = tc_fmax(0.0f, tc_fmin(1.0f, (0.75f - scale) / 0.4f));  // Wall.java:226
    others = view[11u];  // Wall.java:227
    starX = tc_f2i(view[12u]);  // Wall.java:228
    starY = tc_f2i(view[13u]);  // Wall.java:229
    if ((tc_isnan(near) || tc_isnan(0.0f)) || (near <= 0.0f)) {
      sum = 0.0f;
    } else {
      cx = tc_f2i(floor(u / 36.0f));  // Wall.java:232
      cy = tc_f2i(floor(v / 36.0f));  // Wall.java:233
      bx = baseX + cx;  // Wall.java:234
      by = baseY + cy;  // Wall.java:235
      if (bx < 0i) {
        sum = 0.0f;
      } else {
        if (bx >= 1024i) {
          sum = 0.0f;
        } else {
          if (by < 0i) {
            sum = 0.0f;
          } else {
            if (by >= 1024i) {
              sum = 0.0f;
            } else {
              x = (u - f32(cx * 36i)) - 2.0f;  // Wall.java:237
              y = (v - f32(cy * 36i)) - 2.0f;  // Wall.java:238
              ex = tc_fmax(0.0f, abs(x - 16.0f) - 14.8f);  // Wall.java:239
              ey = tc_fmax(0.0f, abs(y - 16.0f) - 14.8f);  // Wall.java:240
              edge = sqrt((ex * ex) + (ey * ey)) - 2.4f;  // Wall.java:241
              glass = tc_fmax(0.0f, tc_fmin(1.0f, 0.5f - (edge / tc_fmax(0.1f, scale))));  // Wall.java:242
              value = glass * 0.018f;  // Wall.java:243
              if ((tc_isnan(x) || tc_isnan(0.0f)) || (x < 0.0f)) {
                value_1 = value;
              } else {
                if ((tc_isnan(x) || tc_isnan(32.0f)) || (x >= 32.0f)) {
                  value_1 = value;
                } else {
                  if ((tc_isnan(y) || tc_isnan(0.0f)) || (y < 0.0f)) {
                    value_1 = value;
                  } else {
                    if ((tc_isnan(y) || tc_isnan(32.0f)) || (y >= 32.0f)) {
                      value_1 = value;
                    } else {
                      i = tc_f2i(x);  // Wall.java:245
                      j = tc_f2i(y);  // Wall.java:246
                      baby = (by * 1024i) + bx;  // Wall.java:247
                      bit = bitcast<i32>(bitcast<u32>(stores[u32(((baby * 32i) + j))]) >> (u32(i) & 31u)) & 1i;  // Wall.java:248
                      max_ = tc_fmax(0.06f, scale * 0.7f);  // Wall.java:249
                      dy = (y - f32(j)) - 0.5f;  // Wall.java:185
                      dx = (x - f32(i)) - 0.5f;  // Wall.java:186
                      if (bit != 1i) {
                        dx_1 = dx;
                        size = 0.1f;
                        bright = 0.42f;
                      } else {
                        dx_1 = tc_fmax(0.0f, abs(dx) - 0.24f);  // Wall.java:190
                        size = 0.19f;
                        bright = 1.0f;
                      }
                      far = sqrt((dx_1 * dx_1) + (dy * dy));  // Wall.java:194
                      t = tc_fmax(0.0f, tc_fmin(1.0f, ((size + max_) - far) / (2.0f * max_)));  // Wall.java:195
                      v234 = ((bright * t) * t) * (3.0f - (2.0f * t));  // Wall.java:196
                      if (j != (rest[u32(((baby * 8i) + 1i))] & 31i)) {
                        bright_1 = v234;
                      } else {
                        bright_1 = v234 * 1.5f;  // Wall.java:251
                      }
                      value_1 = value + bright_1;  // Wall.java:253
                    }
                  }
                }
              }
              switch (0i) {
              default: {
                if (!(bx != starX)) {
                  if (by == starY) {
                    value_2 = value_1;
                    break;
                  }
                }
                value_2 = value_1 * others;  // Wall.java:256
              }
              }
              sum = 0.0f + (near * value_2);  // Wall.java:258
            }
          }
        }
      }
    }
    if ((tc_isnan(near) || tc_isnan(1.0f)) || (near >= 1.0f)) {
      sum_1 = sum;
    } else {
      v114 = scale * 0.5f;  // Wall.java:262
      left = u - v114;  // Wall.java:262
      right = u + v114;  // Wall.java:263
      top = v - v114;  // Wall.java:264
      bottom = v + v114;  // Wall.java:265
      x1 = tc_f2i(floor(left / 36.0f));  // Wall.java:266
      x2 = tc_f2i(floor(right / 36.0f));  // Wall.java:267
      cy_1 = tc_f2i(floor(top / 36.0f));  // Wall.java:268
      y2 = tc_f2i(floor(bottom / 36.0f));  // Wall.java:269
      ones = 0.0f;
      all = 0.0f;
      loop {
        if (cy_1 > y2) {
          break;
        } else {
          by_1 = baseY + cy_1;  // Wall.java:273
          if (by_1 < 0i) {
            ones_3 = ones;
            all_3 = all;
          } else {
            if (by_1 >= 1024i) {
              ones_3 = ones;
              all_3 = all;
            } else {
              v131 = f32(cy_1 * 36i);  // Wall.java:275
              from_ = tc_fmax(0.0f, tc_fmin(32.0f, (top - v131) - 2.0f));  // Wall.java:275
              to = tc_fmax(0.0f, tc_fmin(32.0f, (bottom - v131) - 2.0f));  // Wall.java:276
              by_off = by_1 * 1024i;  // Wall.java:283
              last = min(31i, tc_f2i(to));  // Wall.java:285
              j_1 = tc_f2i(from_);  // Wall.java:286
              v142 = by_1 != starY;  // Wall.java:297
              v143 = to - from_;  // Wall.java:301
              cx_1 = x1;
              ones_1 = ones;
              all_1 = all;
              loop {
                if (cx_1 > x2) {
                  ones_3 = ones_1;
                  all_3 = all_1;
                  break;
                } else {
                  bx_1 = baseX + cx_1;  // Wall.java:278
                  if (bx_1 < 0i) {
                    ones_2 = ones_1;
                    all_2 = all_1;
                  } else {
                    if (bx_1 >= 1024i) {
                      ones_2 = ones_1;
                      all_2 = all_1;
                    } else {
                      v148 = f32(cx_1 * 36i);  // Wall.java:280
                      a = tc_fmax(0.0f, tc_fmin(32.0f, (left - v148) - 2.0f));  // Wall.java:280
                      b = tc_fmax(0.0f, tc_fmin(32.0f, (right - v148) - 2.0f));  // Wall.java:281
                      if ((tc_isnan(b) || tc_isnan(a)) || (b <= a)) {
                        ones_2 = ones_1;
                        all_2 = all_1;
                      } else {
                        baby_1 = by_off + bx_1;  // Wall.java:283
                        baby_off = baby_1 * 32i;  // Wall.java:288
                        i_1 = tc_f2i(b);  // Wall.java:207
                        v158 = i_1 <= 31i;  // Wall.java:208
                        v160 = (1i << (u32(i_1) & 31u)) - 1i;  // Wall.java:211
                        v162 = b - f32(i_1);  // Wall.java:211
                        i_2 = tc_f2i(a);  // Wall.java:207
                        v163 = i_2 <= 31i;  // Wall.java:208
                        v165 = (1i << (u32(i_2) & 31u)) - 1i;  // Wall.java:211
                        v167 = a - f32(i_2);  // Wall.java:211
                        j_2 = j_1;
                        mine = 0.0f;
                        loop {
                          if (j_2 > last) {
                            break;
                          } else {
                            v169 = f32(j_2);  // Wall.java:287
                            part = tc_fmin(to, v169 + 1.0f) - tc_fmax(from_, v169);  // Wall.java:287
                            line = stores[u32((baby_off + j_2))];  // Wall.java:288
                            if (v158) {
                              v260 = line & v160;  // Wall.java:211
                              c_2 = v260 - (bitcast<i32>(bitcast<u32>(v260) >> 1u) & 1431655765i);  // Wall.java:200
                              c_3 = (c_2 & 858993459i) + (bitcast<i32>(bitcast<u32>(c_2) >> 2u) & 858993459i);  // Wall.java:201
                              v243 = f32(bitcast<i32>(bitcast<u32>((((c_3 + bitcast<i32>(bitcast<u32>(c_3) >> 4u)) & 252645135i) * 16843009i)) >> 24u)) + (v162 * f32(bitcast<i32>(bitcast<u32>(line) >> (u32(i_1) & 31u)) & 1i));
                            } else {
                              c = line - (bitcast<i32>(bitcast<u32>(line) >> 1u) & 1431655765i);  // Wall.java:200
                              c_1 = (c & 858993459i) + (bitcast<i32>(bitcast<u32>(c) >> 2u) & 858993459i);  // Wall.java:201
                              v243 = f32(bitcast<i32>(bitcast<u32>((((c_1 + bitcast<i32>(bitcast<u32>(c_1) >> 4u)) & 252645135i) * 16843009i)) >> 24u));
                            }
                            if (v163) {
                              v301 = line & v165;  // Wall.java:211
                              c_6 = v301 - (bitcast<i32>(bitcast<u32>(v301) >> 1u) & 1431655765i);  // Wall.java:200
                              c_7 = (c_6 & 858993459i) + (bitcast<i32>(bitcast<u32>(c_6) >> 2u) & 858993459i);  // Wall.java:201
                              v282 = f32(bitcast<i32>(bitcast<u32>((((c_7 + bitcast<i32>(bitcast<u32>(c_7) >> 4u)) & 252645135i) * 16843009i)) >> 24u)) + (v167 * f32(bitcast<i32>(bitcast<u32>(line) >> (u32(i_2) & 31u)) & 1i));
                            } else {
                              c_4 = line - (bitcast<i32>(bitcast<u32>(line) >> 1u) & 1431655765i);  // Wall.java:200
                              c_5 = (c_4 & 858993459i) + (bitcast<i32>(bitcast<u32>(c_4) >> 2u) & 858993459i);  // Wall.java:201
                              v282 = f32(bitcast<i32>(bitcast<u32>((((c_5 + bitcast<i32>(bitcast<u32>(c_5) >> 4u)) & 252645135i) * 16843009i)) >> 24u));
                            }
                            mine = mine + (part * (v243 - v282));  // Wall.java:289
                            j_2 = j_2 + 1i;  // Wall.java:286
                          }
                        }
                        stands = rest[u32(((baby_1 * 8i) + 2i))];  // Wall.java:291
                        if (stands <= 0i) {
                          flash = 0.0f;
                        } else {
                          flash = 1.6f * tc_fmax(0.0f, 1.0f - (f32(stands) / 24.0f));  // Wall.java:294
                        }
                        if (bx_1 != starX) {
                          seen = others;
                        } else {
                          if (v142) {
                            seen = others;
                          } else {
                            seen = 1.0f;
                          }
                        }
                        ones_2 = ones_1 + ((seen * mine) * (1.0f + flash));  // Wall.java:300
                        all_2 = all_1 + ((seen * (b - a)) * v143);  // Wall.java:301
                      }
                    }
                  }
                  cx_1 = cx_1 + 1i;  // Wall.java:277
                  ones_1 = ones_2;
                  all_1 = all_2;
                }
              }
            }
          }
          cy_1 = cy_1 + 1i;  // Wall.java:272
          ones = ones_3;
          all = all_3;
        }
      }
      sum_1 = sum + (((1.0f - near) * ((all * 0.022f) + (ones * 0.235f))) / (scale * scale));  // Wall.java:307
    }
    stays = view[7u];  // Wall.java:309
    old = light[u32(id)];  // Wall.java:310
    value_3 = tc_fmax(0.0f, sum_1 - view[10u]) * view[8u];  // Wall.java:311
    light[u32(id)] = tc_fmax(value_3, (old * stays) + (value_3 * (1.0f - stays)));  // Wall.java:312
  }
}
