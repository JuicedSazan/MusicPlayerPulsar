// Tunnel — depth and speed driven by bass and treble.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float r = max(length(p), 0.02);
  float a = atan(p.y, p.x);
  float depth = (0.35 / r) - iTime * (1.0 + iAudio.x * 4.0);
  float v = fract(depth);
  float rings = smoothstep(0.0, 0.4, abs(sin(v * 12.0 + iAudio.y * 8.0)));
  float spokes = smoothstep(0.7, 1.0, abs(sin(a * (8.0 + iAudio.z * 12.0))));
  vec3 col = mix(vec3(0.05, 0.08, 0.25), vec3(1.0, 0.7, 0.2), rings);
  col += vec3(0.2, 0.9, 1.0) * spokes * (0.3 + iAudio.w);
  col *= 0.55 + 0.9 * (1.0 - r) * (0.3 + iAudio.w);
  fragColor = vec4(col, 1.0);
}