// Vertical aurora curtains whose heights follow bass and mid.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float x = uv.x;
  float band = texture2D(iChannel0, vec2(x, 0.5)).r;
  float h = 0.35 + band * 0.45 + sin(x * 12.0 + iTime * 0.7) * 0.05;
  float curtain = smoothstep(h + 0.02, h, uv.y) * smoothstep(0.0, 0.25, uv.y);
  float glow = smoothstep(h + 0.15, h, uv.y) * 0.4;
  vec3 col = vec3(0.0, 0.05, 0.1);
  col += vec3(0.2, 1.0, 0.6) * curtain * (0.5 + iAudio.x);
  col += vec3(0.4, 0.3, 1.0) * glow;
  col += vec3(0.9) * pow(max(0.0, 1.0 - abs(uv.y - h) * 30.0), 2.0);
  fragColor = vec4(col, 1.0);
}
