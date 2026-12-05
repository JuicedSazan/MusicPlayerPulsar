// Plasma — reacts strongly through iAudio (no spectrum texture needed).
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float t = iTime * (0.6 + iAudio.x * 1.8);
  float v = sin(p.x * 5.0 + t) + sin(p.y * 4.0 - t * 1.3)
          + sin((p.x + p.y) * 3.5 + t * 0.7)
          + sin(length(p) * (5.0 + iAudio.z * 8.0) - t * 2.0);
  v *= 0.25;
  vec3 col = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + v * 6.28 + iAudio.y * 3.0);
  col *= 0.45 + 0.95 * iAudio.w;
  fragColor = vec4(col, 1.0);
}