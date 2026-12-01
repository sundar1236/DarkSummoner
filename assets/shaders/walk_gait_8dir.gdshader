shader_type canvas_item;

uniform float u_hframes = 8.0;
uniform float u_walk_amount : hint_range(0.0, 1.0) = 0.0;
uniform float u_stride_phase = 0.0;
uniform float u_dir_mode = 1.0;
uniform float u_leg_split_x = 0.50;
uniform float u_leg_half_w = 0.145;
uniform float u_hip_y = 0.73;

vec2 compute_frame_uv(float frame_idx, float cell_w, float lx, float ly) {
	float u = (frame_idx + clamp(lx, 0.01, 0.99)) * cell_w;
	return vec2(u, clamp(ly, 0.002, 0.995));
}

bool in_frame_bounds(float lx, float ly) {
	return lx >= 0.02 && lx <= 0.98 && ly >= 0.005 && ly <= 0.992;
}

void fragment() {
	if (u_walk_amount <= 0.005) {
		COLOR = texture(TEXTURE, UV);
	} else {
		float cell_w = 1.0 / max(1.0, u_hframes);
		float frame_idx = floor(UV.x * u_hframes);
		float lx = fract(UV.x * u_hframes);
		float ly = UV.y;

		// Smoothly activate below the hip/belt line and stay strictly inside the leg column
		// so outer weapons (swords, staves, floating books) remain unwarped.
		float w_y = smoothstep(u_hip_y - 0.04, u_hip_y + 0.03, ly) * u_walk_amount;
		float w_x = 1.0 - smoothstep(u_leg_half_w * 0.78, u_leg_half_w * 1.12, abs(lx - u_leg_split_x));
		float w = w_y * w_x;

		// Subtle natural upper-body counter-sway anchored cleanly above the hips.
		float upper_w = (1.0 - smoothstep(u_hip_y - 0.08, u_hip_y + 0.02, ly)) * u_walk_amount;
		float upper_dx = sin(u_stride_phase) * 0.007 * upper_w;

		if (w <= 0.005) {
			float sx_u = lx - upper_dx;
			COLOR = in_frame_bounds(sx_u, ly) ? texture(TEXTURE, compute_frame_uv(frame_idx, cell_w, sx_u, ly)) : vec4(0.0);
		} else if (u_dir_mode < 0.25) {
			// Side-profile walk (East / West): sample two articulated boot layers
			// scissoring forward and backward with depth shading on the far leg.
			float s = sin(u_stride_phase);
			float c = cos(u_stride_phase);
			float stride_x = 0.062 * w;
			float step_lift_a = max(0.0, c) * 0.044 * w;
			float step_lift_b = max(0.0, -c) * 0.044 * w;

			float lax = lx - s * stride_x;
			float lay = ly + step_lift_a;
			vec4 leg_a = in_frame_bounds(lax, lay) ? texture(TEXTURE, compute_frame_uv(frame_idx, cell_w, lax, lay)) : vec4(0.0);

			float lbx = lx + s * stride_x;
			float lby = ly + step_lift_b;
			vec4 leg_b = in_frame_bounds(lbx, lby) ? texture(TEXTURE, compute_frame_uv(frame_idx, cell_w, lbx, lby)) : vec4(0.0);

			float a_front = smoothstep(-0.25, 0.25, c);
			vec4 back_leg = mix(leg_a, leg_b, a_front);
			vec4 front_leg = mix(leg_b, leg_a, a_front);
			back_leg.rgb *= mix(1.0, 0.72, w);

			vec4 combined = back_leg;
			combined.rgb = mix(combined.rgb, front_leg.rgb, front_leg.a);
			combined.a = max(back_leg.a, front_leg.a);
			float ox = lx - upper_dx;
			vec4 orig = in_frame_bounds(ox, ly) ? texture(TEXTURE, compute_frame_uv(frame_idx, cell_w, ox, ly)) : vec4(0.0);
			float dual_blend = smoothstep(u_hip_y, u_hip_y + 0.06, ly) * w_x * u_walk_amount;
			COLOR = mix(orig, combined, dual_blend);
		} else {
			// Front / Back / 3-4 views: left and right boots alternate lifting and striding.
			float is_right = smoothstep(u_leg_split_x - 0.022, u_leg_split_x + 0.022, lx);
			float s = sin(u_stride_phase);
			float c = cos(u_stride_phase);

			float left_lift = max(0.0, s) * 0.056 * w;
			float right_lift = max(0.0, -s) * 0.056 * w;
			float lift = mix(left_lift, right_lift, is_right);

			float diag_factor = 1.0 - clamp((u_dir_mode - 0.5) * 2.0, 0.0, 1.0);
			float left_stride = c * 0.026 * diag_factor * w;
			float right_stride = -c * 0.026 * diag_factor * w;
			float dx = mix(left_stride, right_stride, is_right);

			// Grounded stance keeps the back foot planted in subtle contact shadow while
			// the stepping forward boot lifts cleanly with slight highlight.
			float stride_shade = mix(0.86, 1.06, clamp(lift / max(0.001, 0.056 * w), 0.0, 1.0));
			float bx = lx - dx;
			float by = ly + lift;
			vec4 base_col = in_frame_bounds(bx, by) ? texture(TEXTURE, compute_frame_uv(frame_idx, cell_w, bx, by)) : vec4(0.0);
			base_col.rgb *= mix(1.0, stride_shade, w);
			COLOR = base_col;
		}
	}
}
