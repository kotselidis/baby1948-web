// e85da622dfc79ed5
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> stores: array<i32>;
@group(0) @binding(3) var<storage, read_write> rest: array<i32>;
@group(0) @binding(4) var<storage, read_write> orders: array<i32>;
@group(0) @binding(5) var<storage, read_write> one: array<i32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Wall_copy(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var chosen: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Wall.java:31
  if (!(id >= 40i)) {
    chosen = orders[4u];  // Wall.java:33
    if (id >= 32i) {
      one[u32(id)] = rest[u32((((chosen * 8i) + id) - 32i))];  // Wall.java:37
    } else {
      one[u32(id)] = stores[u32(((chosen * 32i) + id))];  // Wall.java:35
    }
  }
}
