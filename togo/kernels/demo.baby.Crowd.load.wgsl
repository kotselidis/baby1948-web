// 540f1657460e4125
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> fresh: array<i32>;
@group(0) @binding(3) var<storage, read_write> orders: array<i32>;
@group(0) @binding(4) var<storage, read_write> stores: array<i32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Crowd_load(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var at: i32;
  var machine: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Crowd.java:155
  if (!(id >= orders[10u])) {
    at = id * 33i;  // Crowd.java:157
    machine = fresh[u32(at)];  // Crowd.java:158
    stores[u32((machine * 32i))] = fresh[u32((at + 1i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 1i))] = fresh[u32(((at + 1i) + 1i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 2i))] = fresh[u32(((at + 1i) + 2i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 3i))] = fresh[u32(((at + 1i) + 3i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 4i))] = fresh[u32(((at + 1i) + 4i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 5i))] = fresh[u32(((at + 1i) + 5i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 6i))] = fresh[u32(((at + 1i) + 6i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 7i))] = fresh[u32(((at + 1i) + 7i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 8i))] = fresh[u32(((at + 1i) + 8i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 9i))] = fresh[u32(((at + 1i) + 9i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 10i))] = fresh[u32(((at + 1i) + 10i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 11i))] = fresh[u32(((at + 1i) + 11i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 12i))] = fresh[u32(((at + 1i) + 12i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 13i))] = fresh[u32(((at + 1i) + 13i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 14i))] = fresh[u32(((at + 1i) + 14i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 15i))] = fresh[u32(((at + 1i) + 15i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 16i))] = fresh[u32(((at + 1i) + 16i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 17i))] = fresh[u32(((at + 1i) + 17i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 18i))] = fresh[u32(((at + 1i) + 18i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 19i))] = fresh[u32(((at + 1i) + 19i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 20i))] = fresh[u32(((at + 1i) + 20i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 21i))] = fresh[u32(((at + 1i) + 21i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 22i))] = fresh[u32(((at + 1i) + 22i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 23i))] = fresh[u32(((at + 1i) + 23i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 24i))] = fresh[u32(((at + 1i) + 24i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 25i))] = fresh[u32(((at + 1i) + 25i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 26i))] = fresh[u32(((at + 1i) + 26i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 27i))] = fresh[u32(((at + 1i) + 27i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 28i))] = fresh[u32(((at + 1i) + 28i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 29i))] = fresh[u32(((at + 1i) + 29i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 30i))] = fresh[u32(((at + 1i) + 30i))];  // Crowd.java:160
    stores[u32(((machine * 32i) + 31i))] = fresh[u32(((at + 1i) + 31i))];  // Crowd.java:160
  }
}
