// 4e5ca48933ea8500
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> orders: array<i32>;
@group(0) @binding(3) var<storage, read_write> found: array<i32>;
var<private> s: array<i32, 32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Hunt_hunt(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var round_: i32;
  var wanted: i32;
  var id_off: i32;
  var round_off: i32;
  var k: i32;
  var first: i32;
  var n: i32;
  var v55: i32;
  var h: i32;
  var h_1: i32;
  var v63: i32;
  var v64: i32;
  var h_2: i32;
  var h_3: i32;
  var v70: i32;
  var bits: i32;
  var bits_1: i32;
  var bits_2: i32;
  var bits_3: i32;
  var bits_4: i32;
  var bits_5: i32;
  var step_: i32;
  var runs: i32;
  var control: i32;
  var a: i32;
  var control_1: i32;
  var now: i32;
  var line: i32;
  var value: i32;
  var f: i32;
  var runs_1: i32;
  var control_2: i32;
  var a_1: i32;
  var first_1: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Hunt.java:54
  if (!(id >= 65536i)) {
    round_ = orders[0u];  // Hunt.java:56
    wanted = orders[1u];  // Hunt.java:57
    for (var tc_z = 0u; tc_z < 32u; tc_z++) { s[tc_z] = i32(); }  // Hunt.java:58
    id_off = id * 64i;  // Hunt.java:61
    round_off = round_ * 1663821227i;  // Hunt.java:62
    k = 0i;
    first = -1i;
    loop {
      if (k >= 64i) {
        break;
      } else {
        n = id_off + k;  // Hunt.java:61
        v55 = (n * (-1640531527i)) + round_off;  // Hunt.java:62
        h = (v55 ^ bitcast<i32>(bitcast<u32>(v55) >> 16u)) * 2146121005i;  // Hunt.java:30
        h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 15u)) * (-2073254261i);  // Hunt.java:31
        v63 = h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u);  // Hunt.java:32
        v64 = v63 + n;  // Hunt.java:63
        h_2 = (v64 ^ bitcast<i32>(bitcast<u32>(v64) >> 16u)) * 2146121005i;  // Hunt.java:30
        h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 15u)) * (-2073254261i);  // Hunt.java:31
        v70 = h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u);  // Hunt.java:32
        s[0u] = 0i;  // Hunt.java:64
        s[1u] = ((v63 & 15i) | ((bitcast<i32>(bitcast<u32>(v63) >> 4u) & 7i) << 13u));  // Hunt.java:67
        s[5u] = ((v70 & 15i) | ((bitcast<i32>(bitcast<u32>(v70) >> 4u) & 7i) << 13u));  // Hunt.java:69
        bits = bitcast<i32>(bitcast<u32>(v63) >> 7u);  // Hunt.java:66
        s[2u] = ((bits & 15i) | ((bitcast<i32>(bitcast<u32>(bits) >> 4u) & 7i) << 13u));  // Hunt.java:67
        bits_1 = bitcast<i32>(bitcast<u32>(v70) >> 7u);  // Hunt.java:68
        s[6u] = ((bits_1 & 15i) | ((bitcast<i32>(bitcast<u32>(bits_1) >> 4u) & 7i) << 13u));  // Hunt.java:69
        bits_2 = bitcast<i32>(bitcast<u32>(v63) >> 14u);  // Hunt.java:66
        s[3u] = ((bits_2 & 15i) | ((bitcast<i32>(bitcast<u32>(bits_2) >> 4u) & 7i) << 13u));  // Hunt.java:67
        bits_3 = bitcast<i32>(bitcast<u32>(v70) >> 14u);  // Hunt.java:68
        s[7u] = ((bits_3 & 15i) | ((bitcast<i32>(bitcast<u32>(bits_3) >> 4u) & 7i) << 13u));  // Hunt.java:69
        bits_4 = bitcast<i32>(bitcast<u32>(v63) >> 21u);  // Hunt.java:66
        s[4u] = ((bits_4 & 15i) | ((bitcast<i32>(bitcast<u32>(bits_4) >> 4u) & 7i) << 13u));  // Hunt.java:67
        bits_5 = bitcast<i32>(bitcast<u32>(v70) >> 21u);  // Hunt.java:68
        s[8u] = ((bits_5 & 15i) | ((bitcast<i32>(bitcast<u32>(bits_5) >> 4u) & 7i) << 13u));  // Hunt.java:69
        s[9u] = 57344i;  // Hunt.java:71
        s[10u] = 1i;  // Hunt.java:72
        s[11u] = 0i;  // Hunt.java:74
        s[12u] = 0i;  // Hunt.java:74
        s[13u] = 0i;  // Hunt.java:74
        s[14u] = 0i;  // Hunt.java:74
        s[15u] = 0i;  // Hunt.java:74
        s[16u] = 0i;  // Hunt.java:74
        s[17u] = 0i;  // Hunt.java:74
        s[18u] = 0i;  // Hunt.java:74
        s[19u] = 0i;  // Hunt.java:74
        s[20u] = 0i;  // Hunt.java:74
        s[21u] = 0i;  // Hunt.java:74
        s[22u] = 0i;  // Hunt.java:74
        s[23u] = 0i;  // Hunt.java:74
        s[24u] = 0i;  // Hunt.java:74
        s[25u] = 0i;  // Hunt.java:74
        s[26u] = 0i;  // Hunt.java:74
        s[27u] = 0i;  // Hunt.java:74
        s[28u] = 0i;  // Hunt.java:74
        s[29u] = 0i;  // Hunt.java:74
        s[30u] = 0i;  // Hunt.java:74
        s[31u] = 0i;  // Hunt.java:74
        step_ = 0i;
        runs = 1i;
        control = 0i;
        a = 0i;
        loop {
          if (step_ >= 40i) {
            break;
          } else {
            switch (0i) {
            default: {
              if (runs != 1i) {
                runs_1 = runs;
                control_2 = control;
                a_1 = a;
              } else {
                control_1 = control + 1i;  // Hunt.java:81
                now = s[u32((control_1 & 31i))];  // Hunt.java:82
                line = now & 31i;  // Hunt.java:83
                value = s[u32(line)];  // Hunt.java:84
                f = bitcast<i32>(bitcast<u32>(now) >> 13u) & 7i;  // Hunt.java:85
                if (f != 2i) {
                  if (f != 3i) {
                    if (!(f == 4i)) {
                      if (f != 5i) {
                        if (f != 0i) {
                          if (f != 1i) {
                            if (f != 6i) {
                              runs_1 = 0i;
                              control_2 = control_1;
                              a_1 = a;
                              break;
                            } else {
                              control_2 = control_1 + bitcast<i32>(bitcast<u32>(a) >> 31u);  // Hunt.java:97
                              runs_1 = runs;
                              a_1 = a;
                              break;
                            }
                          } else {
                            control_2 = control_1 + value;  // Hunt.java:95
                            runs_1 = runs;
                            a_1 = a;
                            break;
                          }
                        } else {
                          runs_1 = runs;
                          control_2 = value;
                          a_1 = a;
                          break;
                        }
                      }
                    }
                    a_1 = a - value;  // Hunt.java:91
                    runs_1 = runs;
                    control_2 = control_1;
                  } else {
                    s[u32(line)] = a;  // Hunt.java:89
                    runs_1 = runs;
                    control_2 = control_1;
                    a_1 = a;
                  }
                } else {
                  a_1 = 0i - value;  // Hunt.java:87
                  runs_1 = runs;
                  control_2 = control_1;
                }
              }
            }
            }
            step_ = step_ + 1i;  // Hunt.java:79
            runs = runs_1;
            control = control_2;
            a = a_1;
          }
        }
        if (runs != 0i) {
          first_1 = first;
        } else {
          if (a != wanted) {
            first_1 = first;
          } else {
            if (first >= 0i) {
              first_1 = first;
            } else {
              first_1 = n;
            }
          }
        }
        k = k + 1i;  // Hunt.java:60
        first = first_1;
      }
    }
    found[u32(id)] = first;  // Hunt.java:107
  }
}
