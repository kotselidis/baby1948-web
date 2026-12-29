// bedf98f89cdcb548
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> rest: array<i32>;
@group(0) @binding(3) var<storage, read_write> counts: array<i32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Wall_count(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var id_off: i32;
  var n: i32;
  var did: i32;
  var stand: i32;
  var done: i32;
  var mine: i32;
  var did_1: i32;
  var stand_1: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:163
  if (!(id >= 1024i)) {
    id_off = id * 1024i;  // Wall.java:169
    n = 0i;
    did = 0i;
    stand = 0i;
    done = 0i;
    loop {
      if (n >= 1024i) {
        break;
      } else {
        mine = (id_off + n) * 8i;  // Wall.java:169
        did_1 = did + rest[u32((mine + 5i))];  // Wall.java:170
        if (rest[u32((mine + 2i))] <= 0i) {
          stand_1 = stand;
        } else {
          stand_1 = stand + 1i;  // Wall.java:172
        }
        done = done + rest[u32((mine + 4i))];  // Wall.java:174
        n = n + 1i;  // Wall.java:168
        did = did_1;
        stand = stand_1;
      }
    }
    counts[u32((3i * id))] = did;  // Wall.java:176
    counts[u32(((3i * id) + 1i))] = stand;  // Wall.java:177
    counts[u32(((3i * id) + 2i))] = done;  // Wall.java:178
  }
}
