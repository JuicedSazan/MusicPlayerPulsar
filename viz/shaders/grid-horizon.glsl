// Retro horizon — grid scroll speed and glow pulse come from iAudio.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float horizon = 0.5;
  vec3 col = vec3(0.02, 0.02, 0.06);
  if (uv.y > horizon) {
    float z = 0.35 / (uv.y - horizon + 0.02 + iAudio.x * 0.08);
    float lines = abs(fract(z - iTime * (0.5 + iAudio.x * 2.5)) - 0.5);
    float vertical = abs(fract((uv.x - 0.5) * (6.0 + z)) - 0.5);
    float grid = smoothstep(0.03, 0.0, lines) + smoothstep(0.03, 0.0, vertical);
    col += vec3(0.0, 0.95, 0.8) * grid * (0.4 + iAudio.w * 1.2);
  }
  col += vec3(1.0, 0.2, 0.6) * pow(max(0.0, 1.0 - abs(uv.y - horizon) * 18.0), 2.0) * (0.3 + iAudio.x);
  fragColor = vec4(col, 1.0);
}