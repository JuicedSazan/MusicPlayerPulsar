// Warped fractal — detail count grows with the level.
float field(vec2 p, float t){
  vec2 q = p * (2.0 + iAudio.y * 2.5);
  for (int i = 0; i < 4; i++){
    q = vec2(sin(q.y + t), cos(q.x - t)) + p;
  }
  return 0.5 + 0.5 * sin(q.x + q.y);
}
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float f = field(p, iTime * (0.3 + iAudio.x));
  vec3 col = mix(vec3(0.03, 0.05, 0.12), vec3(0.3, 0.95, 0.9), f);
  col = mix(col, vec3(1.0, 0.35, 0.75), pow(f, 3.0) * iAudio.x);
  col *= 0.45 + 1.0 * iAudio.w;
  fragColor = vec4(col, 1.0);
}