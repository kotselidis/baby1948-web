// f0cb7813e7e3d235
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> which: array<i32>;
@group(0) @binding(3) var<storage, read_write> scripts: array<i32>;
@group(0) @binding(4) var<storage, read_write> program: array<i32>;
@group(0) @binding(5) var<storage, read_write> stores: array<i32>;
@group(0) @binding(6) var<storage, read_write> rest: array<i32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Crowd_dress(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var at: i32;
  var mine: i32;
  var n: i32;
  var line: i32;
  var number: i32;
  var h: i32;
  var h_1: i32;
  var h_2: i32;
  var v37: i32;
  var v38: i32;
  var number_1: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Crowd.java:237
  if (!(id >= 1048576i)) {
    at = id * 32i;  // Crowd.java:239
    mine = id * 8i;  // Crowd.java:240
    if (which[0u] != 1i) {
      number = rest[u32((mine + 3i))];  // Crowd.java:253
      if (number >= 2i) {
        number_1 = number;
      } else {
        h = (id * 374761393i) + 1274126177i;  // Wall.java:44
        h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Wall.java:45
        h_2 = h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u);  // Wall.java:46
        v37 = (h_2 & 2147483647i) % 20000i;  // Wall.java:47
        v38 = v37 + 2i;  // Wall.java:47
        rest[u32((mine + 3i))] = v38;  // Crowd.java:256
        number_1 = v38;
      }
      stores[u32(at)] = program[0u];  // Crowd.java:259
      stores[u32((at + 1i))] = program[1u];  // Crowd.java:259
      stores[u32((at + 2i))] = program[2u];  // Crowd.java:259
      stores[u32((at + 3i))] = program[3u];  // Crowd.java:259
      stores[u32((at + 4i))] = program[4u];  // Crowd.java:259
      stores[u32((at + 5i))] = program[5u];  // Crowd.java:259
      stores[u32((at + 6i))] = program[6u];  // Crowd.java:259
      stores[u32((at + 7i))] = program[7u];  // Crowd.java:259
      stores[u32((at + 8i))] = program[8u];  // Crowd.java:259
      stores[u32((at + 9i))] = program[9u];  // Crowd.java:259
      stores[u32((at + 10i))] = program[10u];  // Crowd.java:259
      stores[u32((at + 11i))] = program[11u];  // Crowd.java:259
      stores[u32((at + 12i))] = program[12u];  // Crowd.java:259
      stores[u32((at + 13i))] = program[13u];  // Crowd.java:259
      stores[u32((at + 14i))] = program[14u];  // Crowd.java:259
      stores[u32((at + 15i))] = program[15u];  // Crowd.java:259
      stores[u32((at + 16i))] = program[16u];  // Crowd.java:259
      stores[u32((at + 17i))] = program[17u];  // Crowd.java:259
      stores[u32((at + 18i))] = program[18u];  // Crowd.java:259
      stores[u32((at + 19i))] = program[19u];  // Crowd.java:259
      stores[u32((at + 20i))] = program[20u];  // Crowd.java:259
      stores[u32((at + 21i))] = program[21u];  // Crowd.java:259
      stores[u32((at + 22i))] = program[22u];  // Crowd.java:259
      stores[u32((at + 23i))] = program[23u];  // Crowd.java:259
      stores[u32((at + 24i))] = program[24u];  // Crowd.java:259
      stores[u32((at + 25i))] = program[25u];  // Crowd.java:259
      stores[u32((at + 26i))] = program[26u];  // Crowd.java:259
      stores[u32((at + 27i))] = program[27u];  // Crowd.java:259
      stores[u32((at + 28i))] = program[28u];  // Crowd.java:259
      stores[u32((at + 29i))] = program[29u];  // Crowd.java:259
      stores[u32((at + 30i))] = program[30u];  // Crowd.java:259
      stores[u32((at + 31i))] = program[31u];  // Crowd.java:259
      stores[u32((at + 19i))] = (0i - number_1);  // Crowd.java:261
      stores[u32((at + 20i))] = (number_1 - 1i);  // Crowd.java:262
      stores[u32((at + 22i))] = (1i - number_1);  // Crowd.java:263
      rest[u32((mine + 2i))] = 0i;  // Crowd.java:264
    } else {
      n = 0i;
      loop {
        if (n >= 32i) {
          break;
        } else {
          if (id >= which[1u]) {
            if (n != 1i) {
              line = 0i;
            } else {
              line = 57344i;
            }
          } else {
            line = scripts[u32((at + n))];  // Crowd.java:245
          }
          stores[u32((at + n))] = line;  // Crowd.java:249
          n = n + 1i;  // Crowd.java:242
        }
      }
      rest[u32((mine + 2i))] = 1000i;  // Crowd.java:251
    }
    rest[u32(mine)] = 0i;  // Crowd.java:266
    rest[u32((mine + 1i))] = 0i;  // Crowd.java:267
    rest[u32((mine + 5i))] = 0i;  // Crowd.java:268
    rest[u32((mine + 6i))] = 0i;  // Crowd.java:269
  }
}
