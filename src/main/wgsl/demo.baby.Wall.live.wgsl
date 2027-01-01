// 78972f598e0a7212
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> stores: array<i32>;
@group(0) @binding(3) var<storage, read_write> rest: array<i32>;
@group(0) @binding(4) var<storage, read_write> orders: array<i32>;
@group(0) @binding(5) var<storage, read_write> program: array<i32>;
@group(0) @binding(6) var<storage, read_write> own: array<i32>;
@group(0) @binding(7) var<storage, read_write> one: array<i32>;
@group(0) @binding(8) var<storage, read_write> picture: array<i32>;
@group(0) @binding(9) var<storage, read_write> free: array<i32>;
var<private> s: array<i32, 32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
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

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Wall_live(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var at: i32;
  var mine: i32;
  var a: i32;
  var control: i32;
  var stands: i32;
  var again: i32;
  var number: i32;
  var round_: i32;
  var h: i32;
  var h_1: i32;
  var h_2: i32;
  var v161: i32;
  var number_1: i32;
  var stands_1: i32;
  var control_1: i32;
  var a_1: i32;
  var steps: i32;
  var runs: i32;
  var n: i32;
  var runs_1: i32;
  var control_2: i32;
  var did: i32;
  var a_2: i32;
  var control_3: i32;
  var now: i32;
  var line: i32;
  var value: i32;
  var f: i32;
  var did_1: i32;
  var runs_2: i32;
  var control_4: i32;
  var did_2: i32;
  var a_3: i32;
  var stands_2: i32;
  var shows: i32;
  var x: i32;
  var y: i32;
  var v319: i32;
  var one_val: i32;
  var v322: i32;
  var bit: i32;
  var v324: i32;
  var v330: i32;
  var dy: f32;
  var dx: f32;
  var dx_1: f32;
  var size: f32;
  var bright: f32;
  var far: f32;
  var t: f32;
  var light: i32;
  var across: i32;
  var mixed: i32;
  var order: i32;
  var round_1: i32;
  var level: i32;
  var level_1: i32;
  var may: i32;
  var may_1: i32;
  var may_2: i32;
  var may_3: i32;
  var may_4: i32;
  var may_5: i32;
  var may_6: i32;
  var may_7: i32;
  var may_8: i32;
  var may_9: i32;
  var may_10: i32;
  var may_11: i32;
  var may_12: i32;
  var may_13: i32;
  var may_14: i32;
  var may_15: i32;
  var may_16: i32;
  var may_17: i32;
  var may_18: i32;
  var may_19: i32;
  var may_20: i32;
  var may_21: i32;
  var may_22: i32;
  var may_23: i32;
  var may_24: i32;
  var may_25: i32;
  var may_26: i32;
  var may_27: i32;
  var may_28: i32;
  var may_29: i32;
  var may_30: i32;
  var may_31: i32;
  var jump: i32 = 0i;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:52
  if (!(id >= 1048576i)) {
    switch (0i) {
    default: {
      switch (0i) {
      default: {
        at = id * 32i;  // Wall.java:54
        mine = id * 8i;  // Wall.java:55
        for (var tc_z = 0u; tc_z < 32u; tc_z++) { s[tc_z] = i32(); }  // Wall.java:56
        s[0u] = stores[u32(at)];  // Wall.java:58
        s[1u] = stores[u32((at + 1i))];  // Wall.java:58
        s[2u] = stores[u32((at + 2i))];  // Wall.java:58
        s[3u] = stores[u32((at + 3i))];  // Wall.java:58
        s[4u] = stores[u32((at + 4i))];  // Wall.java:58
        s[5u] = stores[u32((at + 5i))];  // Wall.java:58
        s[6u] = stores[u32((at + 6i))];  // Wall.java:58
        s[7u] = stores[u32((at + 7i))];  // Wall.java:58
        s[8u] = stores[u32((at + 8i))];  // Wall.java:58
        s[9u] = stores[u32((at + 9i))];  // Wall.java:58
        s[10u] = stores[u32((at + 10i))];  // Wall.java:58
        s[11u] = stores[u32((at + 11i))];  // Wall.java:58
        s[12u] = stores[u32((at + 12i))];  // Wall.java:58
        s[13u] = stores[u32((at + 13i))];  // Wall.java:58
        s[14u] = stores[u32((at + 14i))];  // Wall.java:58
        s[15u] = stores[u32((at + 15i))];  // Wall.java:58
        s[16u] = stores[u32((at + 16i))];  // Wall.java:58
        s[17u] = stores[u32((at + 17i))];  // Wall.java:58
        s[18u] = stores[u32((at + 18i))];  // Wall.java:58
        s[19u] = stores[u32((at + 19i))];  // Wall.java:58
        s[20u] = stores[u32((at + 20i))];  // Wall.java:58
        s[21u] = stores[u32((at + 21i))];  // Wall.java:58
        s[22u] = stores[u32((at + 22i))];  // Wall.java:58
        s[23u] = stores[u32((at + 23i))];  // Wall.java:58
        s[24u] = stores[u32((at + 24i))];  // Wall.java:58
        s[25u] = stores[u32((at + 25i))];  // Wall.java:58
        s[26u] = stores[u32((at + 26i))];  // Wall.java:58
        s[27u] = stores[u32((at + 27i))];  // Wall.java:58
        s[28u] = stores[u32((at + 28i))];  // Wall.java:58
        s[29u] = stores[u32((at + 29i))];  // Wall.java:58
        s[30u] = stores[u32((at + 30i))];  // Wall.java:58
        s[31u] = stores[u32((at + 31i))];  // Wall.java:58
        a = rest[u32(mine)];  // Wall.java:60
        control = rest[u32((mine + 1i))];  // Wall.java:61
        stands = rest[u32((mine + 2i))];  // Wall.java:62
        again = orders[2u];  // Wall.java:63
        if (!(stands <= orders[1u])) {
          if (id != orders[4u]) {
            break;
          }
        }
        if (again != id) {
          stands_1 = stands;
          control_1 = control;
          a_1 = a;
          jump = 1i; break;
        }
      }
      }
      if (jump == 1i) {
        jump = 0i;
        break;
      }
      number = orders[3u];  // Wall.java:65
      if (again == id) {
        number_1 = number;
      } else {
        round_ = rest[u32((mine + 4i))] + 1i;  // Wall.java:67
        rest[u32((mine + 4i))] = round_;  // Wall.java:68
        h = ((id * 374761393i) + (round_ * 668265263i)) + 1274126177i;  // Wall.java:44
        h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Wall.java:45
        h_2 = h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u);  // Wall.java:46
        v161 = (h_2 & 2147483647i) % 20000i;  // Wall.java:47
        number_1 = v161 + 2i;
      }
      s[0u] = program[0u];  // Wall.java:72
      s[1u] = program[1u];  // Wall.java:72
      s[2u] = program[2u];  // Wall.java:72
      s[3u] = program[3u];  // Wall.java:72
      s[4u] = program[4u];  // Wall.java:72
      s[5u] = program[5u];  // Wall.java:72
      s[6u] = program[6u];  // Wall.java:72
      s[7u] = program[7u];  // Wall.java:72
      s[8u] = program[8u];  // Wall.java:72
      s[9u] = program[9u];  // Wall.java:72
      s[10u] = program[10u];  // Wall.java:72
      s[11u] = program[11u];  // Wall.java:72
      s[12u] = program[12u];  // Wall.java:72
      s[13u] = program[13u];  // Wall.java:72
      s[14u] = program[14u];  // Wall.java:72
      s[15u] = program[15u];  // Wall.java:72
      s[16u] = program[16u];  // Wall.java:72
      s[17u] = program[17u];  // Wall.java:72
      s[18u] = program[18u];  // Wall.java:72
      s[19u] = program[19u];  // Wall.java:72
      s[20u] = program[20u];  // Wall.java:72
      s[21u] = program[21u];  // Wall.java:72
      s[22u] = program[22u];  // Wall.java:72
      s[23u] = program[23u];  // Wall.java:72
      s[24u] = program[24u];  // Wall.java:72
      s[25u] = program[25u];  // Wall.java:72
      s[26u] = program[26u];  // Wall.java:72
      s[27u] = program[27u];  // Wall.java:72
      s[28u] = program[28u];  // Wall.java:72
      s[29u] = program[29u];  // Wall.java:72
      s[30u] = program[30u];  // Wall.java:72
      s[31u] = program[31u];  // Wall.java:72
      if (number_1 <= 0i) {
        s[0u] = own[0u];  // Wall.java:80
        s[1u] = own[1u];  // Wall.java:80
        s[2u] = own[2u];  // Wall.java:80
        s[3u] = own[3u];  // Wall.java:80
        s[4u] = own[4u];  // Wall.java:80
        s[5u] = own[5u];  // Wall.java:80
        s[6u] = own[6u];  // Wall.java:80
        s[7u] = own[7u];  // Wall.java:80
        s[8u] = own[8u];  // Wall.java:80
        s[9u] = own[9u];  // Wall.java:80
        s[10u] = own[10u];  // Wall.java:80
        s[11u] = own[11u];  // Wall.java:80
        s[12u] = own[12u];  // Wall.java:80
        s[13u] = own[13u];  // Wall.java:80
        s[14u] = own[14u];  // Wall.java:80
        s[15u] = own[15u];  // Wall.java:80
        s[16u] = own[16u];  // Wall.java:80
        s[17u] = own[17u];  // Wall.java:80
        s[18u] = own[18u];  // Wall.java:80
        s[19u] = own[19u];  // Wall.java:80
        s[20u] = own[20u];  // Wall.java:80
        s[21u] = own[21u];  // Wall.java:80
        s[22u] = own[22u];  // Wall.java:80
        s[23u] = own[23u];  // Wall.java:80
        s[24u] = own[24u];  // Wall.java:80
        s[25u] = own[25u];  // Wall.java:80
        s[26u] = own[26u];  // Wall.java:80
        s[27u] = own[27u];  // Wall.java:80
        s[28u] = own[28u];  // Wall.java:80
        s[29u] = own[29u];  // Wall.java:80
        s[30u] = own[30u];  // Wall.java:80
        s[31u] = own[31u];  // Wall.java:80
      } else {
        s[19u] = (0i - number_1);  // Wall.java:75
        s[20u] = (number_1 - 1i);  // Wall.java:76
        s[22u] = (1i - number_1);  // Wall.java:77
      }
      rest[u32((mine + 3i))] = number_1;  // Wall.java:83
      stands_1 = 0i;
      control_1 = 0i;
      a_1 = 0i;
    }
    }
    steps = orders[0u];  // Wall.java:89
    if (stands_1 <= 0i) {
      runs = 1i;
    } else {
      runs = 0i;
    }
    n = 0i;
    runs_1 = runs;
    control_2 = control_1;
    did = 0i;
    a_2 = a_1;
    loop {
      if (n >= steps) {
        break;
      } else {
        switch (0i) {
        default: {
          if (runs_1 != 1i) {
            runs_2 = runs_1;
            control_4 = control_2;
            did_2 = did;
            a_3 = a_2;
          } else {
            control_3 = control_2 + 1i;  // Wall.java:97
            now = s[u32((control_3 & 31i))];  // Wall.java:98
            line = now & 31i;  // Wall.java:99
            value = s[u32(line)];  // Wall.java:100
            f = bitcast<i32>(bitcast<u32>(now) >> 13u) & 7i;  // Wall.java:101
            did_1 = did + 1i;  // Wall.java:102
            if (f != 2i) {
              if (f != 3i) {
                if (!(f == 4i)) {
                  if (f != 5i) {
                    if (f != 0i) {
                      if (f != 1i) {
                        if (f != 6i) {
                          runs_2 = 0i;
                          control_4 = control_3;
                          did_2 = did_1;
                          a_3 = a_2;
                          break;
                        } else {
                          control_4 = control_3 + bitcast<i32>(bitcast<u32>(a_2) >> 31u);  // Wall.java:114
                          runs_2 = runs_1;
                          did_2 = did_1;
                          a_3 = a_2;
                          break;
                        }
                      } else {
                        control_4 = control_3 + value;  // Wall.java:112
                        runs_2 = runs_1;
                        did_2 = did_1;
                        a_3 = a_2;
                        break;
                      }
                    } else {
                      runs_2 = runs_1;
                      control_4 = value;
                      did_2 = did_1;
                      a_3 = a_2;
                      break;
                    }
                  }
                }
                a_3 = a_2 - value;  // Wall.java:108
                runs_2 = runs_1;
                control_4 = control_3;
                did_2 = did_1;
              } else {
                s[u32(line)] = a_2;  // Wall.java:106
                runs_2 = runs_1;
                control_4 = control_3;
                did_2 = did_1;
                a_3 = a_2;
              }
            } else {
              a_3 = 0i - value;  // Wall.java:104
              runs_2 = runs_1;
              control_4 = control_3;
              did_2 = did_1;
            }
          }
        }
        }
        n = n + 1i;  // Wall.java:95
        runs_1 = runs_2;
        control_2 = control_4;
        did = did_2;
        a_2 = a_3;
      }
    }
    if (runs_1 != 0i) {
      stands_2 = stands_1;
    } else {
      stands_2 = stands_1 + 1i;  // Wall.java:121
    }
    shows = orders[5u];  // Wall.java:124
    if (!(shows <= 0i)) {
      if (!(rest[u32((mine + 3i))] <= 0i)) {
        x = id % 1024i;  // Wall.java:126
        y = id / 1024i;  // Wall.java:127
        if (shows != 1i) {
          light = bitcast<i32>(bitcast<u32>(picture[u32((id >> 2u))]) >> (u32(((id & 3i) * 8i)) & 31u)) & 255i;  // Wall.java:133
        } else {
          v319 = y / 32i;  // Wall.java:130
          one_val = one[u32(v319)];  // Wall.java:130
          v322 = x / 32i;  // Wall.java:130
          bit = bitcast<i32>(bitcast<u32>(one_val) >> (u32(v322) & 31u)) & 1i;  // Wall.java:130
          v324 = x % 32i;  // Wall.java:131
          v330 = y % 32i;  // Wall.java:131
          dy = ((f32(v330) + 0.5f) * 0.03125f) - 0.5f;  // Wall.java:185
          dx = ((f32(v324) + 0.5f) * 0.03125f) - 0.5f;  // Wall.java:186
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
          t = tc_fmax(0.0f, tc_fmin(1.0f, ((size + 0.05f) - far) / 0.1f));  // Wall.java:195
          light = tc_f2i((((bright * t) * t) * (3.0f - (2.0f * t))) * 255.0f);  // Wall.java:131
        }
        if (shows != 2i) {
          round_1 = 32640i;
        } else {
          across = x & 3i;  // Wall.java:137
          mixed = across ^ (y & 3i);  // Wall.java:138
          order = ((((mixed & 1i) << 3u) | ((across & 1i) << 2u)) | (mixed & 2i)) | (across >> 1u);  // Wall.java:139
          round_1 = 2040i + (4080i * order);  // Wall.java:140
        }
        level = (((light * orders[6u]) * 32i) + round_1) / 65280i;  // Wall.java:142
        if (id != orders[4u]) {
          level_1 = level;
        } else {
          level_1 = 0i;
        }
        may = free[0u];  // Wall.java:147
        s[0u] = ((s[0u] & (may ^ (-1i))) | free[u32(((level_1 + 1i) * 32i))]);  // Wall.java:148
        may_1 = free[1u];  // Wall.java:147
        s[1u] = ((s[1u] & (may_1 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 1i))]);  // Wall.java:148
        may_2 = free[2u];  // Wall.java:147
        s[2u] = ((s[2u] & (may_2 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 2i))]);  // Wall.java:148
        may_3 = free[3u];  // Wall.java:147
        s[3u] = ((s[3u] & (may_3 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 3i))]);  // Wall.java:148
        may_4 = free[4u];  // Wall.java:147
        s[4u] = ((s[4u] & (may_4 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 4i))]);  // Wall.java:148
        may_5 = free[5u];  // Wall.java:147
        s[5u] = ((s[5u] & (may_5 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 5i))]);  // Wall.java:148
        may_6 = free[6u];  // Wall.java:147
        s[6u] = ((s[6u] & (may_6 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 6i))]);  // Wall.java:148
        may_7 = free[7u];  // Wall.java:147
        s[7u] = ((s[7u] & (may_7 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 7i))]);  // Wall.java:148
        may_8 = free[8u];  // Wall.java:147
        s[8u] = ((s[8u] & (may_8 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 8i))]);  // Wall.java:148
        may_9 = free[9u];  // Wall.java:147
        s[9u] = ((s[9u] & (may_9 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 9i))]);  // Wall.java:148
        may_10 = free[10u];  // Wall.java:147
        s[10u] = ((s[10u] & (may_10 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 10i))]);  // Wall.java:148
        may_11 = free[11u];  // Wall.java:147
        s[11u] = ((s[11u] & (may_11 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 11i))]);  // Wall.java:148
        may_12 = free[12u];  // Wall.java:147
        s[12u] = ((s[12u] & (may_12 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 12i))]);  // Wall.java:148
        may_13 = free[13u];  // Wall.java:147
        s[13u] = ((s[13u] & (may_13 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 13i))]);  // Wall.java:148
        may_14 = free[14u];  // Wall.java:147
        s[14u] = ((s[14u] & (may_14 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 14i))]);  // Wall.java:148
        may_15 = free[15u];  // Wall.java:147
        s[15u] = ((s[15u] & (may_15 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 15i))]);  // Wall.java:148
        may_16 = free[16u];  // Wall.java:147
        s[16u] = ((s[16u] & (may_16 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 16i))]);  // Wall.java:148
        may_17 = free[17u];  // Wall.java:147
        s[17u] = ((s[17u] & (may_17 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 17i))]);  // Wall.java:148
        may_18 = free[18u];  // Wall.java:147
        s[18u] = ((s[18u] & (may_18 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 18i))]);  // Wall.java:148
        may_19 = free[19u];  // Wall.java:147
        s[19u] = ((s[19u] & (may_19 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 19i))]);  // Wall.java:148
        may_20 = free[20u];  // Wall.java:147
        s[20u] = ((s[20u] & (may_20 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 20i))]);  // Wall.java:148
        may_21 = free[21u];  // Wall.java:147
        s[21u] = ((s[21u] & (may_21 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 21i))]);  // Wall.java:148
        may_22 = free[22u];  // Wall.java:147
        s[22u] = ((s[22u] & (may_22 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 22i))]);  // Wall.java:148
        may_23 = free[23u];  // Wall.java:147
        s[23u] = ((s[23u] & (may_23 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 23i))]);  // Wall.java:148
        may_24 = free[24u];  // Wall.java:147
        s[24u] = ((s[24u] & (may_24 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 24i))]);  // Wall.java:148
        may_25 = free[25u];  // Wall.java:147
        s[25u] = ((s[25u] & (may_25 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 25i))]);  // Wall.java:148
        may_26 = free[26u];  // Wall.java:147
        s[26u] = ((s[26u] & (may_26 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 26i))]);  // Wall.java:148
        may_27 = free[27u];  // Wall.java:147
        s[27u] = ((s[27u] & (may_27 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 27i))]);  // Wall.java:148
        may_28 = free[28u];  // Wall.java:147
        s[28u] = ((s[28u] & (may_28 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 28i))]);  // Wall.java:148
        may_29 = free[29u];  // Wall.java:147
        s[29u] = ((s[29u] & (may_29 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 29i))]);  // Wall.java:148
        may_30 = free[30u];  // Wall.java:147
        s[30u] = ((s[30u] & (may_30 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 30i))]);  // Wall.java:148
        may_31 = free[31u];  // Wall.java:147
        s[31u] = ((s[31u] & (may_31 ^ (-1i))) | free[u32((((level_1 + 1i) * 32i) + 31i))]);  // Wall.java:148
      }
    }
    stores[u32(at)] = s[0u];  // Wall.java:152
    stores[u32((at + 1i))] = s[1u];  // Wall.java:152
    stores[u32((at + 2i))] = s[2u];  // Wall.java:152
    stores[u32((at + 3i))] = s[3u];  // Wall.java:152
    stores[u32((at + 4i))] = s[4u];  // Wall.java:152
    stores[u32((at + 5i))] = s[5u];  // Wall.java:152
    stores[u32((at + 6i))] = s[6u];  // Wall.java:152
    stores[u32((at + 7i))] = s[7u];  // Wall.java:152
    stores[u32((at + 8i))] = s[8u];  // Wall.java:152
    stores[u32((at + 9i))] = s[9u];  // Wall.java:152
    stores[u32((at + 10i))] = s[10u];  // Wall.java:152
    stores[u32((at + 11i))] = s[11u];  // Wall.java:152
    stores[u32((at + 12i))] = s[12u];  // Wall.java:152
    stores[u32((at + 13i))] = s[13u];  // Wall.java:152
    stores[u32((at + 14i))] = s[14u];  // Wall.java:152
    stores[u32((at + 15i))] = s[15u];  // Wall.java:152
    stores[u32((at + 16i))] = s[16u];  // Wall.java:152
    stores[u32((at + 17i))] = s[17u];  // Wall.java:152
    stores[u32((at + 18i))] = s[18u];  // Wall.java:152
    stores[u32((at + 19i))] = s[19u];  // Wall.java:152
    stores[u32((at + 20i))] = s[20u];  // Wall.java:152
    stores[u32((at + 21i))] = s[21u];  // Wall.java:152
    stores[u32((at + 22i))] = s[22u];  // Wall.java:152
    stores[u32((at + 23i))] = s[23u];  // Wall.java:152
    stores[u32((at + 24i))] = s[24u];  // Wall.java:152
    stores[u32((at + 25i))] = s[25u];  // Wall.java:152
    stores[u32((at + 26i))] = s[26u];  // Wall.java:152
    stores[u32((at + 27i))] = s[27u];  // Wall.java:152
    stores[u32((at + 28i))] = s[28u];  // Wall.java:152
    stores[u32((at + 29i))] = s[29u];  // Wall.java:152
    stores[u32((at + 30i))] = s[30u];  // Wall.java:152
    stores[u32((at + 31i))] = s[31u];  // Wall.java:152
    rest[u32(mine)] = a_2;  // Wall.java:154
    rest[u32((mine + 1i))] = control_2;  // Wall.java:155
    rest[u32((mine + 2i))] = stands_2;  // Wall.java:156
    rest[u32((mine + 5i))] = (did + rest[u32((mine + 6i))]);  // Wall.java:157
    rest[u32((mine + 6i))] = 0i;  // Wall.java:158
  }
}
