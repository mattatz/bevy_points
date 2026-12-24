import bevy_pbr::render::mesh_view_bindings::view;
import bevy_pbr::render::mesh_functions::{get_world_from_local, mesh_position_local_to_world};

struct PointMaterial {
    point_size: f32,
    opacity: f32,
    color: vec4<f32>,
};

@group(constants::MATERIAL_BIND_GROUP) @binding(0)
var<uniform> material: PointMaterial;

struct Vertex {
    @builtin(instance_index) instance_index: u32,
    @location(0) position: vec3<f32>,
    @location(1) uv: vec2<f32>,
    @if(VERTEX_COLORS)
    @location(2) color: vec4<f32>,
};

struct VertexOutput {
    @builtin(position) clip_position: vec4<f32>,
    @location(0) uv: vec2<f32>,
    @if(VERTEX_COLORS)
    @location(1) color: vec4<f32>,
};

@if(POINT_SIZE_PERSPECTIVE)
fn clip_position(world: vec4<f32>, delta: vec2<f32>) -> vec4<f32> {
    let view_position = view.view_from_world * world;
    return view.clip_from_view * vec4<f32>(view_position.xy - delta, view_position.zw);
}

@if(!POINT_SIZE_PERSPECTIVE)
fn clip_position(world: vec4<f32>, delta: vec2<f32>) -> vec4<f32> {
    let clip_position = view.clip_from_world * world;
    let r: f32 = view.viewport.z / view.viewport.w;
    let s: f32 = max(view.viewport.z, view.viewport.w);
    let w: f32 = clip_position.w / s;
    return vec4<f32>(clip_position.xy - delta * vec2(1.0, r) * w, clip_position.zw);
}

@vertex
fn vertex(vertex: Vertex) -> VertexOutput {
    var out: VertexOutput;
    let uv = vertex.uv;
    let delta: vec2<f32> = (uv - vec2<f32>(0.5, 0.5)) * material.point_size;
    let world = mesh_position_local_to_world(get_world_from_local(vertex.instance_index), vec4<f32>(vertex.position, 1.0));
    out.clip_position = clip_position(world, delta);
    out.uv = uv;
    @if(VERTEX_COLORS)
    out.color = vertex.color;
    return out;
}

struct FragmentInput {
    @location(0) uv: vec2<f32>,
    @if(VERTEX_COLORS)
    @location(1) color: vec4<f32>,
};

@fragment
fn fragment(input: FragmentInput) -> @location(0) vec4<f32> {
    @if(POINT_SHAPE_CIRCLE)
    if distance(input.uv, vec2<f32>(0.5, 0.5)) > 0.5 {
        discard;
    }
    @if(VERTEX_COLORS)
    return material.color * input.color * vec4(1.0, 1.0, 1.0, material.opacity);
    @else
    return material.color * vec4(1.0, 1.0, 1.0, material.opacity);
}
