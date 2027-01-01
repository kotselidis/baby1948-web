// e06ce3a52611018a
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> orders: array<i32>;
@group(0) @binding(3) var<storage, read_write> inputs: array<i32>;
@group(0) @binding(4) var<storage, read_write> stores: array<i32>;
@group(0) @binding(5) var<storage, read_write> rest: array<i32>;
@group(0) @binding(6) var<storage, read_write> wire: array<i32>;
@group(0) @binding(7) var<storage, read_write> results: array<i32>;
var<private> s: array<i32, 32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Crowd_work(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var level: i32 = bitcast<i32>(tc_args[3][0]);
  var id: i32;
  var machine: i32;
  var at: i32;
  var mine: i32;
  var from_: i32;
  var many: i32;
  var n: i32;
  var answer: i32;
  var n_1: i32;
  var runs: i32;
  var control: i32;
  var count: i32;
  var a: i32;
  var control_1: i32;
  var now: i32;
  var line: i32;
  var value: i32;
  var f: i32;
  var count_1: i32;
  var runs_1: i32;
  var control_2: i32;
  var count_2: i32;
  var a_1: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Crowd.java:191
  if (!(id >= orders[u32(((2i * level) + 1i))])) {
    machine = orders[u32((2i * level))] + id;  // Crowd.java:193
    at = machine * 32i;  // Crowd.java:194
    mine = machine * 8i;  // Crowd.java:195
    for (var tc_z = 0u; tc_z < 32u; tc_z++) { s[tc_z] = i32(); }  // Crowd.java:196
    s[0u] = stores[u32(at)];  // Crowd.java:198
    s[1u] = stores[u32((at + 1i))];  // Crowd.java:198
    s[2u] = stores[u32((at + 2i))];  // Crowd.java:198
    s[3u] = stores[u32((at + 3i))];  // Crowd.java:198
    s[4u] = stores[u32((at + 4i))];  // Crowd.java:198
    s[5u] = stores[u32((at + 5i))];  // Crowd.java:198
    s[6u] = stores[u32((at + 6i))];  // Crowd.java:198
    s[7u] = stores[u32((at + 7i))];  // Crowd.java:198
    s[8u] = stores[u32((at + 8i))];  // Crowd.java:198
    s[9u] = stores[u32((at + 9i))];  // Crowd.java:198
    s[10u] = stores[u32((at + 10i))];  // Crowd.java:198
    s[11u] = stores[u32((at + 11i))];  // Crowd.java:198
    s[12u] = stores[u32((at + 12i))];  // Crowd.java:198
    s[13u] = stores[u32((at + 13i))];  // Crowd.java:198
    s[14u] = stores[u32((at + 14i))];  // Crowd.java:198
    s[15u] = stores[u32((at + 15i))];  // Crowd.java:198
    s[16u] = stores[u32((at + 16i))];  // Crowd.java:198
    s[17u] = stores[u32((at + 17i))];  // Crowd.java:198
    s[18u] = stores[u32((at + 18i))];  // Crowd.java:198
    s[19u] = stores[u32((at + 19i))];  // Crowd.java:198
    s[20u] = stores[u32((at + 20i))];  // Crowd.java:198
    s[21u] = stores[u32((at + 21i))];  // Crowd.java:198
    s[22u] = stores[u32((at + 22i))];  // Crowd.java:198
    s[23u] = stores[u32((at + 23i))];  // Crowd.java:198
    s[24u] = stores[u32((at + 24i))];  // Crowd.java:198
    s[25u] = stores[u32((at + 25i))];  // Crowd.java:198
    s[26u] = stores[u32((at + 26i))];  // Crowd.java:198
    s[27u] = stores[u32((at + 27i))];  // Crowd.java:198
    s[28u] = stores[u32((at + 28i))];  // Crowd.java:198
    s[29u] = stores[u32((at + 29i))];  // Crowd.java:198
    s[30u] = stores[u32((at + 30i))];  // Crowd.java:198
    s[31u] = stores[u32((at + 31i))];  // Crowd.java:198
    from_ = wire[u32((machine * 2i))];  // Crowd.java:200
    many = wire[u32(((machine * 2i) + 1i))];  // Crowd.java:201
    if (many != 0i) {
      s[0u] = results[u32(from_)];  // Crowd.java:207
      n = 1i;
      loop {
        if (n >= many) {
          answer = 0i;
          break;
        } else {
          s[u32((17i + n))] = results[u32((from_ + n))];  // Crowd.java:209
          n = n + 1i;  // Crowd.java:208
        }
      }
    } else {
      s[0u] = inputs[u32(((-1i) - from_))];  // Crowd.java:204
      answer = 30i;
    }
    n_1 = 0i;
    runs = 1i;
    control = 0i;
    count = 0i;
    a = 0i;
    loop {
      if (n_1 >= 32i) {
        break;
      } else {
        switch (0i) {
        default: {
          if (runs != 1i) {
            runs_1 = runs;
            control_2 = control;
            count_2 = count;
            a_1 = a;
          } else {
            control_1 = control + 1i;  // Crowd.java:218
            now = s[u32((control_1 & 31i))];  // Crowd.java:219
            line = now & 31i;  // Crowd.java:220
            value = s[u32(line)];  // Crowd.java:221
            f = bitcast<i32>(bitcast<u32>(now) >> 13u) & 7i;  // Crowd.java:222
            count_1 = count + 1i;  // Crowd.java:223
            if (f != 2i) {
              if (f != 3i) {
                if (!(f == 4i)) {
                  if (f != 5i) {
                    if (f != 0i) {
                      if (f != 1i) {
                        if (f != 6i) {
                          runs_1 = 0i;
                          control_2 = control_1;
                          count_2 = count_1;
                          a_1 = a;
                          break;
                        } else {
                          control_2 = control_1 + bitcast<i32>(bitcast<u32>(a) >> 31u);  // Crowd.java:235
                          runs_1 = runs;
                          count_2 = count_1;
                          a_1 = a;
                          break;
                        }
                      } else {
                        control_2 = control_1 + value;  // Crowd.java:233
                        runs_1 = runs;
                        count_2 = count_1;
                        a_1 = a;
                        break;
                      }
                    } else {
                      runs_1 = runs;
                      control_2 = value;
                      count_2 = count_1;
                      a_1 = a;
                      break;
                    }
                  }
                }
                a_1 = a - value;  // Crowd.java:229
                runs_1 = runs;
                control_2 = control_1;
                count_2 = count_1;
              } else {
                s[u32(line)] = a;  // Crowd.java:227
                runs_1 = runs;
                control_2 = control_1;
                count_2 = count_1;
                a_1 = a;
              }
            } else {
              a_1 = 0i - value;  // Crowd.java:225
              runs_1 = runs;
              control_2 = control_1;
              count_2 = count_1;
            }
          }
        }
        }
        n_1 = n_1 + 1i;  // Crowd.java:216
        runs = runs_1;
        control = control_2;
        count = count_2;
        a = a_1;
      }
    }
    stores[u32(at)] = s[0u];  // Crowd.java:242
    stores[u32((at + 1i))] = s[1u];  // Crowd.java:242
    stores[u32((at + 2i))] = s[2u];  // Crowd.java:242
    stores[u32((at + 3i))] = s[3u];  // Crowd.java:242
    stores[u32((at + 4i))] = s[4u];  // Crowd.java:242
    stores[u32((at + 5i))] = s[5u];  // Crowd.java:242
    stores[u32((at + 6i))] = s[6u];  // Crowd.java:242
    stores[u32((at + 7i))] = s[7u];  // Crowd.java:242
    stores[u32((at + 8i))] = s[8u];  // Crowd.java:242
    stores[u32((at + 9i))] = s[9u];  // Crowd.java:242
    stores[u32((at + 10i))] = s[10u];  // Crowd.java:242
    stores[u32((at + 11i))] = s[11u];  // Crowd.java:242
    stores[u32((at + 12i))] = s[12u];  // Crowd.java:242
    stores[u32((at + 13i))] = s[13u];  // Crowd.java:242
    stores[u32((at + 14i))] = s[14u];  // Crowd.java:242
    stores[u32((at + 15i))] = s[15u];  // Crowd.java:242
    stores[u32((at + 16i))] = s[16u];  // Crowd.java:242
    stores[u32((at + 17i))] = s[17u];  // Crowd.java:242
    stores[u32((at + 18i))] = s[18u];  // Crowd.java:242
    stores[u32((at + 19i))] = s[19u];  // Crowd.java:242
    stores[u32((at + 20i))] = s[20u];  // Crowd.java:242
    stores[u32((at + 21i))] = s[21u];  // Crowd.java:242
    stores[u32((at + 22i))] = s[22u];  // Crowd.java:242
    stores[u32((at + 23i))] = s[23u];  // Crowd.java:242
    stores[u32((at + 24i))] = s[24u];  // Crowd.java:242
    stores[u32((at + 25i))] = s[25u];  // Crowd.java:242
    stores[u32((at + 26i))] = s[26u];  // Crowd.java:242
    stores[u32((at + 27i))] = s[27u];  // Crowd.java:242
    stores[u32((at + 28i))] = s[28u];  // Crowd.java:242
    stores[u32((at + 29i))] = s[29u];  // Crowd.java:242
    stores[u32((at + 30i))] = s[30u];  // Crowd.java:242
    stores[u32((at + 31i))] = s[31u];  // Crowd.java:242
    results[u32(machine)] = s[u32(answer)];  // Crowd.java:244
    rest[u32(mine)] = a;  // Crowd.java:245
    rest[u32((mine + 1i))] = control;  // Crowd.java:246
    rest[u32((mine + 2i))] = 1i;  // Crowd.java:247
    rest[u32((mine + 6i))] = (rest[u32((mine + 6i))] + count);  // Crowd.java:248
  }
}
