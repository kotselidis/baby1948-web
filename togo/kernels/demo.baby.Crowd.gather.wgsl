// 6dc827aea0b3067a
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> orders: array<i32>;
@group(0) @binding(3) var<storage, read_write> results: array<i32>;
@group(0) @binding(4) var<storage, read_write> outputs: array<i32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Crowd_gather(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Crowd.java:253
  if (!(id >= orders[9u])) {
    outputs[u32(id)] = results[u32((orders[8u] + id))];  // Crowd.java:255
  }
}
